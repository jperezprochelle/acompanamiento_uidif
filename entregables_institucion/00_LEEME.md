# Entregables para la institución: mapa y estado (actualizado el 17 dic 2026)

Esta subcarpeta es el espacio de trabajo para lo que se entrega a la UVM. Contiene:

- `codigo/`: el código para la institución (entregable 2). Ver su `README.md` y `docs/MANUAL.md`.
- `resultados_verificacion_17dic/`: resultados agregados del código nuevo con las bases reales, diplomado con las dos reglas. Ver su `LEEME.md`.
Todo lo nuevo se guarda aquí. No se modifican la carpeta principal ni `entrega_final/`
(son la versión del trabajo final ya entregado al ramo).

## Mapa de la carpeta principal (`Copia de trabajofinal_econometria/`)

| Ruta | Qué es |
|---|---|
| `entrega_final/` | **Versión entregada al ramo (26 y 27 nov).** Código ordenado en cuatro fases (`R/01_preparacion` a `R/04_replicacion_informe`), datos simulados en `datos/originales/`, salidas de la corrida simulada en `salidas/`, instalador de dependencias y el informe con knitr en `trabajofinal_econometria/` (`main.Rnw`, con los CSV reales agregados en `resultados/`). Es la base del código para la institución. |
| `Infome Final PUC.pdf` | Informe final entregado al curso (27 nov). Es idéntico a `entrega_final/trabajofinal_econometria/main.pdf`. |
| `presentacion_tfinal_econometria.pdf` | Presentación final al profesor (30 nov). |
| `presentacion/presentacion_19nov.*`, `presentacion_23nov.*` | Presentaciones a la institución (encuadre y resultados preliminares). |
| `Referencia_Diplomado_y_Bases_v4.docx` | Documento de alineación (última versión, 24 nov). NO incluye las transcripciones del 19 y 23 nov. Tiene control de cambios y comentarios. La sección 13 termina en una frase cortada. |
| `Referencia_Diplomado_y_Bases_v3.docx` | Versión anterior. No usar. |
| `main.R`, `config/`, `R/`, `salidas/` | Carpeta de trabajo del ramo con las bases reales. Los 13 scripts que usa `entrega_final` tienen aquí la misma lógica (solo cambian comentarios). `salidas/` tiene la corrida real: sus CSV son idénticos a `entrega_final/trabajofinal_econometria/resultados/`. Además están los módulos que `entrega_final` sacó (03, 04, 05, `06_did_anual`, `07_emparejamiento` y 14). |
| `datos/originales/` | Bases reales de la institución. |
| `datos/procesados/` | Bases intermedias con identificadores (restringido). |
| `CAMBIOS_19nov.md`, `PROMPT_INFORME_FINAL.md`, `README/` | Registro de cambios al código, prompt de redacción del informe y documentación de módulos. |
| `paquete_informe/` | Copia usada para redactar el informe. Incluye `docs/` con los papers, la rúbrica y el folleto del diplomado. |
| `paquete_replicacion.zip` | **Obsoleto.** Versión del 25 nov, reemplazada por `entrega_final/`. No usar. |

## Entregables (por confirmar plazo y destinatario con las transcripciones)

1. **Un solo informe para la UVM**, primero como documento editable compartible y después, si se decide, en Word o LaTeX. No se anonimiza: es para la UVM sobre sus propios datos. Contenido:
   - resultados con las dos reglas de atribución lado a lado (solo secciones con un docente, y reparto por igual entre docentes), significancia al 7 %;
   - encuadre en el marco de la unidad (pasos P3 a P7), prueba de trade-off (hecha) y prueba de sensibilidad con otra formación (pendiente);
   - recomendaciones de datos.
2. **Código documentado** para que la unidad lo vuelva a correr con sus bases, aplicable a otra formación y a la trayectoria 2027. Se construye desde `entrega_final/` en `entregables_institucion/codigo/`. No incluye datos: la UVM pone sus propias bases. El generador de datos simulados se conserva solo como herramienta opcional de validación (`validacion/`), para comprobar que el código recupera un efecto conocido después de modificarlo.

## Decisiones tomadas (17 dic)

- **Marco de la unidad.** Se puede describir en el informe a la UVM. La restricción de Eduardo era solo para el informe del ramo.
- **Carta del custodio y acuerdo de confidencialidad (paso P4).** Listos.
- **Datos simulados y solo agregados.** Era una regla del informe del ramo. Para la UVM se mantiene igual no mostrar celdas con menos de 5 docentes, porque la institución conoce a quienes hicieron el diplomado.
- **NRC con letras (SG) y vacíos.** Se excluyen (9.363 filas). Se documentan como exclusión, no como recomendación. En la base real son 100 % aprobados, sin reprobados, y se concentran en Liderazgo (FGSO1037), Inglés 1 a 4 y otros cursos de formación general. Gabriela entiende que eran secciones evaluadas con conceptos traducidos a nota. Confirmar con las transcripciones.
- **Resultado que el docente no controla.** La encuesta de evaluación docente, con la salvedad de que mide percepción y no aprendizaje (Carrell y West, 2010).
- **Recomendación de datos sobre el diplomado.** Un registro con una fila por docente y versión: fecha de postulación, admisión, inicio efectivo, módulos aprobados con fecha, fecha y módulo de abandono, motivo en una lista cerrada, fecha de reingreso y si conservó lo aprobado, y fecha de certificación. En las demás formaciones, registrar inscritos y no solo aprobados.
- **Código.** Se parte de `entrega_final/`. Se agrega el módulo 14 como opcional. Los módulos 03, 04, 05, `06_did_anual` y `07_emparejamiento` no se incluyen (diseño por certificación, ya reemplazado).

## Pendientes

- Transcripciones de las reuniones del 19 y 23 nov (solicitadas, aún sin acceso). De ellas dependen:
  - qué formación usar en la prueba de sensibilidad;
  - si a la UVM le interesa el efecto de iniciar o el de certificarse (pregunta 2 de la presentación del 23 nov);
  - desde qué año es obligatoria la encuesta docente (el informe dice 2026, el v4, 1.1, dice "desde el año pasado", o sea 2025);
  - qué son exactamente los NRC SG y vacíos;
  - plazo, formato y destinatario de los entregables.
- Prueba de sensibilidad: no hecha. Datos para elegir la formación (cálculo aproximado, año de aprobación como cohorte y regla de un docente): Gamificación 118 docentes, unos 74 con datos antes y después, 49 también iniciaron el diplomado. ABP 112, unos 69, 51 en el diplomado. Syllabus 191, unos 71, 32 en el diplomado. DUA 134, unos 48, 22 en el diplomado. Los talleres de metodologías activas podrían ser parte del módulo 2 del diplomado (inferido).

## Estado del código (17 dic)

Construido desde `entrega_final/` en `codigo/`. Cambios respecto del código del ramo:

- La formación evaluada se define en `config.yml` (`formaciones`): filtro en perfeccionamiento, fuente del inicio (`postulantes` para el diplomado, `aprobacion` para formaciones sin base de postulantes) y formaciones cuyos participantes se excluyen.
- Las dos reglas de atribución se corren en la misma ejecución, cada una en `salidas/<formacion>/<regla>/`.
- Años, hojas, períodos excluidos, corte de robustez, cohorte de sensibilidad y cohortes de tendencias previas salen del config (antes estaban escritos en los módulos 01 y 09 a 15).
- Se agregó el módulo 14 como opcional. Se sacó `cobalt` de las dependencias (no lo usaba ningún módulo vigente).
- `auditoria_actividad_repetida.csv` ahora es agregado. En el código del ramo exportaba códigos de docente y sección a `salidas/` (en la carpeta principal, ese archivo de la corrida real tiene códigos anonimizados).
- Validación: con los datos simulados, el diplomado con la regla de un docente da exactamente lo mismo que `entrega_final` (todas las salidas de estimación idénticas). Con las bases reales, los ATT, conteos y pruebas de tendencias previas son idénticos a los del ramo; los errores estándar difieren entre -10 % y +14 % por versión de paquetes (detalle en `resultados_verificacion_17dic/LEEME.md`).
- `taller_ejemplo` en el config es un ejemplo (Gamificación) para la prueba de sensibilidad. Se probó que corre con las bases reales, pero no es la formación elegida y sus resultados no se guardaron.

## Correcciones del profesor incorporadas (20 dic)

Observaciones de la presentación final (30 nov):

1. **Figura de trayectorias (F1).** Los nunca iniciados de la comparación son ahora solo los que tienen datos en todos los años calendario de la ventana de cada cohorte (de -3 a 3 años desde el inicio, dentro de 2021 a 2026). Prueba con las bases reales (17 y 20 dic): quedan 141 docentes para las cohortes 2023 y 2024, 172 para la 2025 y 225 para la 2026, frente a 1.091 a 1.351 sin la restricción. La versión anterior queda en el mismo CSV (`16_trayectorias_agrupadas.csv`, columna `controles`).
2. **Análisis del signo del 2WFE.** `16_twfe_periodo_base.csv` y `16_twfe_eventos.csv` traen ahora intervalos de 93 %. Nuevo `16_diferencia_estimadores.csv`: bootstrap por docente de la diferencia entre el 2WFE y Callaway y Sant'Anna.
3. **Efecto negativo como "desinflar" notas.** No requiere código: entra en la discusión del informe, junto con lo que dicen la nota relativa y la asignación de cursos.

## Corrida final en el Mac (pendiente)

Desde `entregables_institucion/codigo/`:

```
Rscript scripts/instalar_dependencias.R
Rscript main.R ../config_corrida_mac.yml
```

Los resultados quedan en `entregables_institucion/corrida_mac/salidas/` (diplomado con las dos reglas). Esa corrida reemplaza a `resultados_verificacion_17dic/` como fuente de las cifras del informe.
