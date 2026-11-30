# Código

## Propósito

Todo el código que produce los resultados del artículo, en el orden en que
lo corre `MASTER.R`.

## Contenido

- `cleaning/`: descarga y limpieza de cada fuente.
- `analysis/`: cálculos, tablas y figuras.
- `functions/`: código compartido por más de un script.
- `setup/`: herramientas fuera del pipeline.

## Convención de nombres

`NN_verbo_descripcion.R`, con el número de orden de ejecución. Los scripts
conservan el código original del autor; solo se ajustaron las rutas y lo
indispensable para que corran (ver `documentation/ficha.md`).

## Dependencias

Ver los paquetes en `documentation/ficha.md`.
