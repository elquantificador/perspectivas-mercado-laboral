# Analysis

## Propósito

Cálculos, tablas y figuras del artículo.

## Contenido

- `01_plot_salarios_empleo.R`: calcula empleo y medianas de sueldo y guarda las cuatro figuras en `outputs/graphs/`.
- `02_tabulate_empleo_ciiu.R`: tablas de empleo por industria y por mes en `outputs/tables/`.
- `03_export_observable_json.R`: repite los cálculos de los cuatro
  gráficos del artículo y los escribe en `outputs/observable/` en JSON para
  la versión interactiva (Observable Plot) del artículo en el sitio de El
  Quantificador.

## Convención de nombres

`NN_verbo_descripcion.R`.

## Dependencias

Leen `data/intermediate/ress_raw.rds` y `code/functions/load_packages.R`.
