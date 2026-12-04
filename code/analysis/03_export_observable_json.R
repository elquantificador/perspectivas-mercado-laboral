# ============================================================
# Datos de los gráficos interactivos del artículo
# Author: Daniel Sánchez Pazmiño
# Purpose: Repetir los cálculos de 01_plot_salarios_empleo.R sobre el
#   Registro Estadístico de Empleo en la Seguridad Social (REESS, INEC) y
#   escribir los cuatro gráficos del artículo en JSON para Observable Plot
#   en el sitio de El Quantificador: empleos registrados por mes, mediana
#   del sueldo privado por mes y mediana del sueldo por provincia y por
#   industria en marzo de 2023. Las medianas son sin ponderar, sobre los
#   registros con sueldo positivo, como en las figuras de R.
# Inputs:  data/intermediate/ress_raw.rds
# Outputs: outputs/observable/grafico1.json a grafico4.json
# ============================================================

# 0. Setup ----

library(dplyr)
library(forcats)
library(jsonlite)
library(purrr)
library(stringr)

source_script <- "code/analysis/03_export_observable_json.R"
output_dir <- "outputs/observable"

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

inec_source <- paste(
  "Fuente: Instituto Nacional de Estadística y Censos (INEC),",
  "www.ecuadorencifras.gob.ec"
)

province_names <- c(
  "Azuay", "Bolívar", "Cañar", "Carchi", "Cotopaxi", "Chimborazo",
  "El Oro", "Esmeraldas", "Guayas", "Imbabura", "Loja", "Los Ríos",
  "Manabí", "Morona Santiago", "Napo", "Pastaza", "Pichincha",
  "Tungurahua", "Z.Chinchipe", "Galápagos", "Sucumbíos", "Orellana",
  "Santo Domingo de los Tsáchilas", "Santa Elena"
)

chart_provinces <- c(
  "Azuay", "Pichincha", "Guayas", "El Oro", "Manabí",
  "Morona Santiago", "Napo", "Orellana", "Sucumbíos", "Z.Chinchipe"
)

# Etiqueta de las barras: hasta dos decimales, como round(x, 2) en R, con
# la coma decimal del sitio.

format_label <- \(value) {
  map_chr(
    round(value, 2),
    \(rounded) format(rounded, decimal.mark = ",", big.mark = ".")
  )
}

# 1. Read inputs ----

ress_raw <- readRDS("data/intermediate/ress_raw.rds")

# 2. Prepare data ----

# Mismo universo que 01_plot_salarios_empleo.R: provincias 1 a 24, sueldo
# positivo y empleo privado (1) o público (2).

ress <-
  ress_raw |>
  select(ano, mes, provincia, sueldo, empleo_total, ciiu4_1) |>
  filter(provincia %in% 1:24, sueldo > 0, empleo_total %in% c(1, 2)) |>
  mutate(
    sector = factor(empleo_total, levels = 1:2, labels = c("Privado", "Público")),
    province = factor(provincia, levels = 1:24, labels = province_names),
    month = as.Date(paste(ano, mes, 1, sep = "-"))
  )

# 3. Calculate estimates ----

jobs_by_month <-
  ress |>
  summarise(jobs = n(), .by = month) |>
  arrange(month)

private_median_by_month <-
  ress |>
  filter(sector == "Privado") |>
  summarise(median_wage = median(sueldo, na.rm = TRUE), .by = month) |>
  arrange(month)

march_2023 <-
  ress |>
  filter(ano == 2023, mes == 3)

# En el empate de Napo y Morona Santiago, Napo va primero, como en la
# figura publicada.

median_by_province <-
  march_2023 |>
  filter(province %in% chart_provinces) |>
  summarise(median_wage = median(sueldo, na.rm = TRUE), .by = province) |>
  arrange(desc(median_wage), desc(province))

# Las secciones CIIU se agrupan como en el gráfico publicado; "Otro" (sin
# clasificar) no se muestra.

median_by_industry <-
  march_2023 |>
  mutate(
    industry = fct_collapse(
      as.factor(ciiu4_1),
      "Agropecuaria y pesca" = "A",
      "Industria minero-energética" = c("B", "D"),
      "Industrias manufactureras" = "C",
      "Servicios publicos/defensa/saneamiento" = c("E", "O"),
      "Sector inmobiliario y construcción" = c("F", "L"),
      "Comercio; reparación de vehículos motorizados" = "G",
      "Transporte y almacenamiento" = "H",
      "Hospitalidad y de servicio de comidas" = "I",
      "Información y comunicación" = "J",
      "Actividades financieras y de seguros" = "K",
      "Servicios profesionales y técnicos" = "M",
      "Servicios administrativos y otros" = c("N", "S"),
      "Enseñanza" = "P",
      "Salud y asistencia" = "Q",
      "Artes, entretenimiento y recreación" = "R",
      "Organizaciones internacionales" = "U",
      "Otro" = "Z0_Nocla_CIIU"
    )
  ) |>
  summarise(median_wage = median(sueldo, na.rm = TRUE), .by = industry) |>
  filter(industry != "Otro") |>
  arrange(desc(median_wage))

# 4. Write outputs ----

chart_1 <- list(
  id = "mercado-laboral-2023-grafico1",
  kind = "line",
  config = list(
    x = "month", y = "jobs", series = "series",
    palette = list("Empleos registrados" = "#647A8F"),
    show_points = TRUE,
    y_domain = c(2680000, 2820000), y_ticks = seq(2680000, 2820000, 20000),
    heading = list(
      title = paste(
        "Evolución del número de empleos registrados en la seguridad",
        "social 2022-2023"
      )
    ),
    source_note = paste("Nota:", inec_source)
  ),
  source_script = source_script,
  data = jobs_by_month |>
    mutate(month = format(month), series = "Empleos registrados")
)

chart_2 <- list(
  id = "mercado-laboral-2023-grafico2",
  kind = "line",
  config = list(
    x = "month", y = "median_wage", series = "series",
    palette = list("Mediana del sueldo" = "#647A8F"),
    show_points = TRUE,
    value_format = "currency_cents", y_format = "number",
    y_domain = c(460, 505), y_ticks = seq(460, 500, 10),
    heading = list(
      title = "Mediana del sueldo en el sector privado-formal Ecuador 2022-2023"
    ),
    source_note = str_squish(paste(
      "Nota: se usó la mediana del salario para la realización de este",
      "gráfico, al ser un mejor indicador que el salario promedio para",
      "observar los cambios en los salarios, a causa de que la mediana se ve",
      "menos afectada por valores atípicos o valores extremos que sí pueden",
      "distorsionar en mayor medida al promedio. La mediana del sueldo",
      "indica cual es el valor del salario que se encuentra en el medio de",
      "todo el conjunto de datos, de modo que la mitad de los trabajadores",
      "del sector formal ganan más que la mediana del sueldo, mientras que",
      "la otra mitad gana menos.", inec_source
    ))
  ),
  source_script = source_script,
  data = private_median_by_month |>
    mutate(month = format(month), series = "Mediana del sueldo")
)

chart_3 <- list(
  id = "mercado-laboral-2023-grafico3",
  kind = "horizontal-bar",
  config = list(
    category = "province", value = "median_wage", series = "series",
    label = "label", label_offset = 8,
    palette = list("Mediana del sueldo" = "#FFAC8E"),
    hide_legend = TRUE,
    category_order = as.character(median_by_province$province),
    margin_left = 140,
    x_label = "Mediana del sueldo", x_domain = c(0, 800),
    tip_fields = list(
      list(field = "province", label = "Provincia"),
      list(field = "label", label = "Mediana del sueldo")
    ),
    heading = list(
      title = "Mediana del sueldo en el sector formal por provincia marzo 2023"
    ),
    source_note = str_squish(paste(
      "Nota: En la realización de este grafico se tomó en cuenta las cinco",
      "provincias mas grandes del Ecuador y otras cinco provincias",
      "amazónicas para el análisis de las diferencias entre salarios",
      "medianos.", inec_source
    ))
  ),
  source_script = source_script,
  data = median_by_province |>
    mutate(
      province = as.character(province),
      series = "Mediana del sueldo",
      label = format_label(median_wage)
    )
)

# Nombres cortos en pantallas angostas para las industrias más largas.

industry_mobile_labels <- list(
  "Comercio; reparación de vehículos motorizados" = "Comercio y reparación",
  "Servicios publicos/defensa/saneamiento" = "Serv. públ., defensa, saneam.",
  "Hospitalidad y de servicio de comidas" = "Hospitalidad y comidas",
  "Artes, entretenimiento y recreación" = "Artes y recreación",
  "Actividades financieras y de seguros" = "Finanzas y seguros",
  "Sector inmobiliario y construcción" = "Inmobiliario y construcción",
  "Servicios profesionales y técnicos" = "Serv. profesionales y técnicos",
  "Servicios administrativos y otros" = "Serv. administrativos y otros"
)

chart_4 <- list(
  id = "mercado-laboral-2023-grafico4",
  kind = "horizontal-bar",
  config = list(
    category = "industry", value = "median_wage", series = "series",
    label = "label", label_offset = 12,
    palette = list("Mediana del sueldo" = "#647A8F"),
    hide_legend = TRUE,
    category_order = as.character(median_by_industry$industry),
    category_mobile_labels = industry_mobile_labels,
    margin_left = 300,
    height = 600,
    x_label = "Mediana del sueldo", x_domain = c(0, 1400), x_ticks_compact = 4,
    tip_fields = list(
      list(field = "industry", label = "Industria"),
      list(field = "label", label = "Mediana del sueldo")
    ),
    heading = list(
      title = "Mediana del sueldo en el sector formal por industria"
    ),
    source_note = str_squish(paste(
      "Nota: Para la división de industrias vistas en este gráfico, se tomó",
      "en cuenta la Clasificación Industrial Internacional Uniforme (CIIU),",
      "que agrupa una serie de actividades económicas, agrupándolas en",
      "categorías y asinando un código alfanumérico.", inec_source
    ))
  ),
  source_script = source_script,
  data = median_by_industry |>
    mutate(
      industry = as.character(industry),
      series = "Mediana del sueldo",
      label = format_label(median_wage)
    )
)

list(chart_1, chart_2, chart_3, chart_4) |>
  walk2(1:4, \(chart, number) {
    write_json(
      chart,
      paste0(output_dir, "/grafico", number, ".json"),
      auto_unbox = TRUE,
      pretty = TRUE,
      digits = NA
    )
  })
