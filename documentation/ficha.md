# Ficha del artículo

Completa esta ficha al crear el repositorio y mantenla al día. Es el único
lugar con datos propios del artículo; el README es igual en todos los
repositorios.

## Identificación

- **Título:** Perspectivas sobre el mercado laboral: ¿dónde están los mejores
  sueldos del país?
- **Autoría:** Sebastián Morales
- **Fecha de publicación:** 2023-09-07
- **Artículo publicado:** https://elquantificador.org/post/economia/2023-09-07-perspectivas-sobre-el-mercado-laboral/
- **Categoría:** Economía
- **Edición:** Septiembre 2023 - Marzo 2024

## Estado

Publicado el 2023-09-07. El texto publicado está en `article/index.md` y su PDF
en `pdf/articulos/2023-09-07-mercado-laboral.pdf`. En 2026 el repositorio se
adaptó a la estructura de la plantilla y `Rscript MASTER.R` corre de punta a
punta: descarga unos 5,5 GB, por lo que la corrida completa tarda cerca de una
hora y necesita unos 6 GB de espacio libre.

El README anterior de este repositorio estaba copiado del artículo de protestas
(repositorio `protestas-2022-07-16`) y no describe este artículo; se conserva
al final solo como registro.

Cambios al adaptar el repositorio, sin tocar los cálculos:

- La carpeta `data/` se borró de la rama `main` de
  `laboratoriolide/datos-reess` (commit 77b0d24, "Delete data directory"), así
  que `00_download_reess.R` descarga del último commit que la contiene
  (648e223). Sin ese cambio la descarga devuelve 404.
- `00_download_reess.R` lee solo las nueve columnas que usa el análisis
  (`col_select`), porque las 15 bases completas (unos 45 millones de filas y
  28 columnas) no caben en memoria, y sube el tiempo de espera de la descarga
  a una hora. También guarda la base unida en `data/intermediate/ress_raw.rds`,
  que antes guardaba el script de gráficos.
- Las figuras van a `outputs/graphs/` y los Excel a `outputs/tables/`.

## Pregunta y alcance

El artículo analiza la evolución del mercado laboral formal de Ecuador entre
2022 y 2023, con foco en provincias e industrias: qué provincias e industrias
aportan más empleos y tienen mejores salarios, y si hubo una mejora sustancial
en salarios y puestos de trabajo. La cobertura es nacional (24 provincias), el
periodo va de enero de 2022 a marzo de 2023 y la unidad de análisis es el
registro de empleo en la seguridad social, es decir, solo empleo formal con
sueldo positivo. Los salarios se resumen con la mediana. El análisis es
descriptivo y no cubre el empleo informal.

## Requisitos

- R 4.5.2 (versión con la que se verificó la corrida en 2026).
- Paquetes de R: openxlsx, patchwork, png, purrr, readxl, scales, tidyverse
  (incluye dplyr, forcats, ggplot2, lubridate, readr y stringr) y webp.
- `code/functions/load_packages.R` es el `code/setup.R` original del autor:
  instala con `install.packages()` los paquetes que falten y luego los carga.
  Con los paquetes ya instalados solo los carga.
- Las etiquetas de mes de los gráficos (`%b-%y`) salen en el idioma de la
  sesión de R; las figuras publicadas están en inglés (`Jan-22`).
- Sin pasos manuales.

## Fuentes de datos

| Fuente | Institución | Periodo | Acceso | Script |
|---|---|---|---|---|
| Registro Estadístico de Empleo en la Seguridad Social (REESS), bases mensuales | Instituto Nacional de Estadística y Censos (INEC) | 2022-01 a 2023-03 | Descarga automática de la copia de LIDE en GitHub (`laboratoriolide/datos-reess`, commit 648e223, Git LFS) | `code/cleaning/00_download_reess.R` |

Fuente oficial: https://www.ecuadorencifras.gob.ec/registro-empleo-seguridad-social/.
El script no descarga del portal del INEC sino de la copia de LIDE; guarda cada
mes en `data/raw/REESS_AAAA_M.csv`. Si esa copia deja de estar disponible, baja
las bases mensuales del portal del INEC y colócalas en `data/raw/` con esos
nombres; el script de descarga lee todos los CSV de la carpeta.

## Salidas

- `outputs/graphs/grafico_empleo_tot.png`: evolución del número de empleos
  registrados en la seguridad social, 2022-2023.
- `outputs/graphs/grafico_median.png`: mediana del sueldo en el sector privado
  formal, 2022-2023.
- `outputs/graphs/grafico_median_p.png`: mediana del sueldo formal en diez
  provincias, marzo de 2023.
- `outputs/graphs/grafico_ciiu.png`: mediana del sueldo formal por industria
  (CIIU), marzo de 2023.
- `outputs/tables/df_ciiu.xlsx`, `df_empleo_1.xlsx`, `df_ciiugr.xlsx`,
  `df_empleo_ciiu.xlsx` y `archivo_combinado.xlsx`: empleo por industria y por
  mes; el combinado reúne las cuatro tablas.
- `data/intermediate/ress_raw.rds`: base unida de los 15 meses.
- `outputs/tables/session_info.txt`: registro de la corrida.

Las cuatro figuras tienen los mismos nombres que las de `article/images/`.
`MASTER.R` no las copia a `article/`.

## Archivo

`documentation/archive/report/` guarda el texto original en R Markdown
(`articulo_1.Rmd`, con su HTML, bibliografía y estilo de citas). Sus rutas
apuntan a la antigua carpeta `figures/` y no se actualizaron.

## README anterior

Texto del README de este repositorio antes de adoptar el README estándar,
conservado sin cambios de contenido para no perder información.

### Una perspectiva cuantitativa sobre las protestas en Ecuador

Este repositorio contiene el código y los archivos necesarios para analizar la participación en protestas en Ecuador utilizando los datos de LAPOP.

#### Requisitos
- R (se recomienda usar RStudio).
- Paquetes de R que se instalarán automáticamente al ejecutar los scripts.
- Opcionalmente LaTeX para compilar el artículo en PDF.

#### Cómo reproducir el análisis
1. Clona o descarga este repositorio.
2. Ejecuta `code/protestas_download.R` para descargar la base de datos desde Google Drive.
3. Corre `code/protestas_data_manipulation.R` para procesar y guardar las bases de datos.
4. Finalmente ejecuta `code/protestas_analysis.R` para generar las figuras y el artículo.

Para más información, revisa el perfil de GitHub del [autor](https://github.com/sebastian2627). El [repositorio original](https://github.com/sebastian2627/repositorio_mercadolab) contiene una versión preliminar del proyecto.
