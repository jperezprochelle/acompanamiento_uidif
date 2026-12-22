# Efecto de una formación docente sobre los cursos de quienes la inician

Código para la Unidad de la UVM. Estima el efecto de iniciar una formación docente (por ahora, el Diplomado en Docencia para la Educación Superior) sobre la nota promedio y la tasa de aprobación de los cursos que dictan los docentes que la inician. Fue desarrollado por Gabriela Repetto y Josefina Pérez en el trabajo final de ICS3564 Econometría Avanzada (PUC, segundo semestre de 2026) y adaptado para que la unidad pueda volver a correrlo con datos nuevos y con otras formaciones.

El detalle de cada paso, de las decisiones y de cada archivo de salida está en [`docs/MANUAL.md`](docs/MANUAL.md).

## Cómo correrlo

1. Instalar R (4.2 o superior) y, una sola vez, los paquetes:
   ```
   Rscript scripts/instalar_dependencias.R
   ```
2. Copiar las bases de la UVM en `datos/originales/` con los nombres que indica `config/config.yml` (ver `datos/originales/LEEME.md`).
3. Desde la carpeta raíz:
   ```
   Rscript main.R
   ```
   En RStudio: abrir la carpeta como proyecto y ejecutar `source("main.R", encoding = "UTF-8")`. Con las bases reales, cada combinación de formación y regla tarda alrededor de un minuto en un computador reciente (la réplica de Angrist y Lavy, módulo 15, es la parte más lenta).
4. Los resultados quedan en `salidas/<formacion>/<regla>/` (por ejemplo `salidas/diplomado/unico/`) y lo que no depende de la formación en `salidas/comun/`.

## Qué se configura sin tocar el código

Todo está en `config/config.yml`:

- **Qué formación se evalúa.** Cada formación se define con un bloque en `formaciones` (cómo se identifica en la base de perfeccionamiento y desde cuándo se cuenta el tratamiento). Para evaluar otra, se agrega su bloque y se nombra en `ejecucion$formaciones`.
- **Reglas de atribución de las secciones con varios docentes.** `unico` (solo secciones con un docente) y `todos` (secciones compartidas repartidas por igual entre sus docentes). Por omisión se corren las dos.
- **Período, nivel de significancia (7 %), réplicas bootstrap, semillas y corte de robustez.**

## Comprobar que el código funciona

Después de modificar el código, conviene correrlo con los datos simulados de `validacion/`:

```
Rscript main.R validacion/config_validacion.yml
```

El diplomado simulado tiene un efecto verdadero de 0,25 puntos de nota. Si el código está bien, el ATT con la regla de un docente da 0,196, con un intervalo de 93 % entre 0,08 y 0,31. El taller simulado no tiene efecto, así que su estimación debería ser compatible con cero. Los resultados de la validación quedan en `validacion/salidas/` y no describen a la UVM.

## Confidencialidad

Las salidas de `salidas/` son agregadas. Las bases intermedias con identificadores anonimizados quedan en `datos/procesados/` y no deben compartirse fuera de la unidad. Al presentar resultados por cohorte, no mostrar celdas con menos de 5 docentes.
