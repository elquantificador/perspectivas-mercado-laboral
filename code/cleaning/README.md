# Cleaning

## Propósito

Descarga y unión de las bases mensuales del REESS.

## Contenido

- `00_download_reess.R`: descarga los 15 CSV mensuales (enero de 2022 a marzo de 2023) a `data/raw/`, los une y guarda `data/intermediate/ress_raw.rds`.

## Convención de nombres

`NN_download_<fuente>.R`.

## Dependencias

`readr`.
