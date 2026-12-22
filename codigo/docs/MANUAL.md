# Manual del código

Este manual explica cómo está organizado el código, qué decisiones toma, cómo se configura y cómo se aplica a otra formación o a datos de un año nuevo. El resumen de uso está en el [`README.md`](../README.md).

# Primera ejecución:

Se recomienda realizar inicialmente una ejecución con la configuración entregada para el diplomado, utilizando las bases institucionales originales. Antes de comenzar, verificar los nombres de los archivos, las hojas de Excel, los años disponibles y las carpetas de salida. Una vez finalizada la ejecución, revisar las auditorías de importación, los conteos de docentes tratados y los archivos de estimación antes de interpretar los resultados. Para evaluar otra formación o incorporar un año adicional, crear una copia del archivo de configuración utilizado y conservarla junto con las salidas generadas. De esta manera, cada análisis puede asociarse a una versión específica de los datos, parámetros y código.

## 1. Estructura de la carpeta

| Ruta | Contenido |
|---|---|
| `main.R` | Corre todo. Primero la preparación común y después una corrida por formación y regla. |
| `config/config.yml` | Todo lo que cambia entre corridas: bases, formaciones, reglas, período, inferencia. |
| `R/01_preparacion/` | 00 utilidades, 01 importación y depuración, 02 panel, 08 tratamiento y cohortes. |
| `R/02_estimacion/` | 06 DiD escalonado de Callaway y Sant'Anna, 07 emparejamiento por cohorte con DiD. |
| `R/03_diagnosticos/` | 09 soporte, 10 robustez temporal, 11 comparación de modelos, 12 tendencias previas, 13 resultados relativos y ambas reglas, 14 equivalencias de asignaturas (opcional). |
| `R/04_replicacion_informe/` | 15 réplica de las estrategias de Angrist y Lavy (2001), escala, poder y figuras, 16 complementos (emparejamiento apilado, 2WFE, descriptivos). Opcionales. |
| `datos/originales/` | Aquí se copian las bases de la UVM. No se incluyen con el código. |
| `datos/procesados/` | Bases intermedias con identificadores anonimizados. Uso interno. |
| `salidas/` | Resultados agregados: `comun/` y una carpeta por formación y regla. |
| `validacion/` | Datos simulados, su generador y una configuración para probar el código. |
| `scripts/instalar_dependencias.R` | Instala los paquetes de R. |

Los módulos conservan la numeración del trabajo final (por eso el 08 corre antes que el 06). Los módulos se ejecutan en la misma sesión de R y comparten objetos: no se pueden correr sueltos, siempre desde `main.R`.

## 2. Bases de entrada

| Clave en `archivos` | Base | Columnas que usa el código |
|---|---|---|
| `rendimiento` | Base de rendimiento, una hoja por año (`2021`, `2022`, ...) | PERIODO, RUT, NRC, MATERIA, CURSO, NOTA, NOTA_CONV, APRO_REPRO, COD_PROGRAMA |
| `carga` | Carga docente (hoja de `hojas$carga`) | PERIODO, NRC, RUT SIN DV, DV, TP_HORARIO, CALIFICABLE, STATUS o ESTATUS, MATERIA, CURSO, PORC_RESPON, METODO_EDUC, TP_PERSONAL |
| `perfeccionamiento` | Formaciones aprobadas (hoja de `hojas$perfeccionamiento`) | RUT_SIN_DIG, DV, NOMBRE CURSO, TRAYECTORIA, AÑO, MES, HORAS |
| `formaciones$<f>$postulantes$archivo` | Postulantes al diplomado | RUT SIN DV, FECHA (texto como "23 de octubre al 31 de mayo del 2024" o "AUN NO INICIA") |
| `info_docente` (opcional) | Información del Docente | Se lee y se audita su cobertura. Ningún análisis vigente la usa. |
| `equivalencias` (opcional) | Equivalencias de asignaturas 2026 | MATERIA_CURSO_2026, MATERIA_CURSO_2025, CRITICA_2026. Solo la usa el 14. |

Si falta una columna obligatoria, el código se detiene y dice cuál.

## 3. Decisiones del análisis

Estas decisiones se tomaron con el equipo de la UVM entre el 17 y el 24 de noviembre de 2026. Están en el código y no en la configuración, salvo que se indique.

**Depuración (01).**
- Se usan solo componentes activos (STATUS = A) y con nota (CALIFICABLE = Y) de la carga.
- Se excluyen los períodos 30, 35 y 90 de la carga, porque son anuales y no tienen notas (`analisis$periodos_excluidos`). El 01 (asignaturas anuales de Odontología) se mantiene.
- Si un período aparece en la hoja de otro año (202520 y 202525 en la hoja 2026), se usa la copia de la hoja de su propio año (`analisis$preferir_hoja_del_anio`).
- Se excluyen las matrículas con NRC vacío o con letras (SG), las de estado PENDIENTE, las notas fuera de 1 a 7 y las de programas de posgrado (jornada 3 o régimen P o E). Las secciones con NRC vacío o SG no tienen docente en la carga y son casi todas de formación general (Liderazgo, Inglés), con 100 % de aprobación.
- La llave del docente es el RUT anonimizado sin dígito verificador. Se corrige el caso en que el guion del RUT quedó desplazado un carácter en perfeccionamiento.

**Panel (02).** Las notas se agregan por sección y después a un panel docente y año, ponderando por número de estudiantes. Solo entran secciones con 5 o más estudiantes (`analisis$minimo_estudiantes_seccion`) y la misma asignatura en carga y rendimiento.

**Reglas de atribución (`ejecucion$reglas`).**
- `unico`: solo secciones con un docente. Es la regla principal del trabajo final, porque cuando hay varios docentes no se sabe quién pone la nota. Repartir una sección compartida diluye el efecto del docente tratado y contamina a los controles que comparten sección con tratados, y ambos sesgos empujan la estimación hacia cero.
- `todos`: cada sección compartida se reparte por igual entre sus docentes, como indicó la institución el 23 de noviembre. Usa más docentes, pero con esta regla la prueba de tendencias previas rechaza con más fuerza.
- El módulo 13 calcula siempre las dos reglas lado a lado (`13_resultados_absolutos_relativos.csv`).

**Tratamiento (08).** El tratamiento es iniciar la formación, no certificarse, porque terminar depende de la motivación y del tiempo del docente. La cohorte de un docente es el año en que inicia.
- Con `fuente_inicio: postulantes` (el diplomado), el inicio es la primera postulación a una versión que efectivamente comenzó. Reincorporarse no reinicia el tratamiento. Postular a una versión que "aún no inicia" no es tratamiento. Los certificados de una versión sin postulantes reciben la fecha de su versión (`versiones_sin_postulacion`). Un certificado sin fecha de inicio se excluye del análisis.
- Con `fuente_inicio: aprobacion`, el inicio es el año de la primera aprobación registrada. Ver la sección 5.

**Resultados.** Nota final promedio (escala 1 a 7) y tasa de aprobación. También en versión relativa al programa (13): a cada estudiante se le resta el promedio de los demás estudiantes de su programa y período, sin contar su sección. La versión relativa corrige la composición de programas (los trimestrales ponen notas más altas), pero no mide aprendizaje: el docente pone la nota y la formación puede cambiar cómo evalúa.

**Estimación.**
- DiD escalonado de Callaway y Sant'Anna (2021), paquete `did`, con controles todavía no tratados y nunca iniciados, sin anticipación, sin covariables, panel desbalanceado. Errores por bootstrap multiplicador agrupado por docente (`did$bootstrap_iter` réplicas, `did$semilla`). Todos los módulos usan las mismas funciones (`did_estimar` y `did_agregar` del 00), así que el mismo ATT tiene el mismo error estándar en todos.
- Significancia de 7 % (`inferencia$alpha`), pedida por la institución: intervalos de 93 %.
- Emparejamiento por cohorte (07): cada tratado con 3 docentes nunca iniciados (`emparejamiento$ratio`), distancia de Mahalanobis sin reemplazo, con nota, aprobación, tamaño y proporción en línea del año previo al inicio. Después, DiD con efectos fijos de docente y año.

## 4. Qué produce cada módulo

En `salidas/comun/`: auditorías de importación (`auditoria_*.csv`), `auditoria_catalogo_formaciones.csv` (todas las formaciones con sus nombres normalizados, para escribir filtros), `02_panel_analisis_resumen.csv` y `descripcion_anual.csv`.

En `salidas/<formacion>/<regla>/`:

| Módulo | Archivos principales | Qué responde |
|---|---|---|
| 08 | `08_registros_formacion.csv`, `08_tratamiento_unificado_resumen.csv`, `08_factibilidad_cohortes_inicio.csv`, `08_excluidos_otra_formacion.csv` | Quiénes son tratados, de qué cohorte, cuántos tienen datos antes y después |
| 06 | `06_did_inicio_resultados.csv`, `06_did_inicio_eventos.csv` | ATT con tres grupos de control y estudio de eventos |
| 07 | `07_matching_inicio_resultados.csv`, `07_matching_inicio_balance.csv` | DiD con controles emparejados, por cohorte, y balance |
| 09 | `09_resumen_soporte_eventos.csv`, `09_auditoria_evento_mas3.csv` | Cuántos docentes sostienen cada año del estudio de eventos |
| 10 | `10_robustez_resultados.csv` | Panel completo frente al cortado, efecto desde el año siguiente al inicio |
| 11 | `11_tabla_comparativa_modelos.csv` | Todas las estimaciones en una tabla (prueba de trade-off) |
| 12 | `12_prueba_pretrends.csv`, `12_eventos_bandas.csv`, `12_sensibilidad_sin_cohorte.csv` | Tendencias previas, bandas simultáneas, sensibilidad sin una cohorte |
| 13 | `13_resultados_absolutos_relativos.csv`, `13_pretrends_por_cohorte.csv` | Resultados brutos y relativos con ambas reglas, tendencias previas por cohorte |
| 14 | `14_auditoria_equivalencias.csv`, `14_continuidad_asignaturas.csv` | Si los docentes dictan las mismas asignaturas antes y después |
| 15 | `15_replica_tabla1_angrist_lavy.csv`, `15_poder_grupos_control.csv`, `15_asignacion_cursos.csv`, `figuras/F2` a `F4` | Réplica de Angrist y Lavy, efecto mínimo detectable, cambios en los cursos asignados |
| 16 | `16_matching_apilado.csv`, `16_twfe_*.csv`, `16_diferencia_estimadores.csv`, `16_descriptivos_pre.csv`, `16_trayectorias_agrupadas.csv`, `16_controles_trayectorias.csv`, `figuras/F1` | Emparejamiento apilado, 2WFE con intervalos, si la diferencia entre 2WFE y Callaway y Sant'Anna es mayor que el ruido, descriptivos del año previo, trayectorias |

Dos salidas del 16 necesitan explicación:

- **Trayectorias (figura F1).** Compara los promedios de los tratados, por años desde el inicio, con los de los nunca iniciados en los mismos años calendario. Para cada cohorte solo entran los nunca iniciados con datos en todos los años de su ventana (`trayectorias$eventos`, de -3 a 3, dentro del período observado), para que la línea de comparación no cambie por docentes que llegan o se van. No hay fecha de contratación: estar presente un año es tener secciones en el panel ese año. `16_trayectorias_agrupadas.csv` guarda también la versión con todos los nunca iniciados, y `16_controles_trayectorias.csv` cuántos docentes quedan en cada versión.
- **Diferencia entre estimadores.** Callaway y Sant'Anna y el 2WFE usan los mismos datos, así que sus intervalos no se pueden comparar por separado. `16_diferencia_estimadores.csv` estima la diferencia con un bootstrap por docente (`did$bootstrap_diferencia` réplicas) y dice si su intervalo de 93 % excluye el cero.

Cada archivo `*_estado.csv` dice si una estimación falló y por qué. En los resultados, la aprobación está en proporción (multiplicar por 100 para puntos porcentuales) y la nota en puntos de la escala de 1 a 7.

## 5. Cómo evaluar otra formación

1. Buscar en `salidas/comun/auditoria_catalogo_formaciones.csv` los nombres con que aparece la formación. Si cambió de nombre entre años, aparece en varias filas.
2. Agregar un bloque en `formaciones` de `config.yml`, siguiendo el ejemplo `taller_ejemplo`:
   - `filtro`: `columna: nombre_curso` y la lista de todos sus nombres (o `columna: trayectoria` si la trayectoria completa es la formación).
   - `fuente_inicio: aprobacion`, salvo que exista una base de postulantes con el mismo formato que la del diplomado.
   - `excluir_participantes_de`: formaciones cuyos participantes se sacan del análisis. Si la formación evaluada también se cursa dentro del diplomado (por ejemplo, los talleres de metodologías activas del módulo 2), conviene poner `["diplomado"]`, para no atribuirle al taller el efecto del diplomado.
   - `cohortes_pretrends` y `cohorte_sensibilidad`: se pueden dejar vacíos.
3. Agregar el nombre del bloque en `ejecucion$formaciones` y correr `main.R`.

Cuidados al interpretar:
- **Solo hay aprobados.** La base de perfeccionamiento registra a quienes aprobaron. Con `fuente_inicio: aprobacion`, quien inició y no aprobó queda como control, y el efecto estimado es el de aprobar. Es razonable en talleres cortos, donde casi todos los que inician aprueban. No lo es en formaciones largas.
- **Cohortes sin años posteriores.** Una cohorte del último año (por ejemplo, 2026) no tiene años después de su inicio y casi no aporta al efecto.
- **Formaciones simultáneas.** Los controles pueden haber hecho otras formaciones. El efecto se mide frente a docentes que no hicieron esta formación, no frente a docentes sin ninguna formación.

## 6. Cómo agregar datos de un año nuevo

1. Copiar las bases nuevas en `datos/originales/` y actualizar sus nombres en `archivos`.
2. Cambiar `analisis$anio_fin` (y `anio_inicio` si se quiere mover la ventana). La base de rendimiento debe tener una hoja por año de la ventana.
3. Actualizar `hojas$carga` si la hoja cambió de nombre.
4. Fijar `analisis$ultimo_anio_parcial` según si el último año está completo, y `did$anio_corte_robustez` (normalmente el año anterior a `anio_fin`).
5. Si hay una versión nueva del diplomado sin postulantes registrados, agregarla en `versiones_sin_postulacion`.
6. Revisar `cohortes_pretrends` y `cohorte_sensibilidad` del diplomado.
7. El módulo 14 está escrito para la tabla de equivalencias de 2026. Con una modernización curricular nueva habría que adaptarlo, o desactivarlo con `ejecucion$equivalencias: false`.

## 7. Validación con datos simulados

`validacion/simular_datos.R` genera cuatro bases simuladas con la misma estructura que las reales (ya generadas en `validacion/datos/`). `validacion/config_validacion.yml` corre el análisis con ellas para el diplomado simulado y un taller simulado, con las dos reglas:

```
Rscript main.R validacion/config_validacion.yml
```

Resultados esperados en `validacion/salidas/diplomado/unico/13_resultados_absolutos_relativos.csv`, fila `hasta_2026`, nota: ATT 0,196 con intervalo de 93 % entre 0,082 y 0,310 (el efecto verdadero es 0,25 desde el año siguiente al inicio y el ATT promedia el año de inicio, de exposición parcial). Con la regla `todos`: 0,160 (0,084 a 0,236).

Las formaciones simuladas distintas del diplomado se asignan al azar y no tienen efecto. Sus estimaciones con la regla de un docente, excluyendo a los participantes del diplomado, van de -0,14 a 0,09 puntos de nota según la formación, todas dentro de su intervalo. Que el taller de la validación dé -0,138 es variación muestral, no un error.

Si después de modificar el código estos números cambian (más allá de diferencias mínimas por versiones de paquetes), la modificación cambió algo del método.

## 8. Problemas frecuentes

| Mensaje | Qué hacer |
|---|---|
| `Falta base de entrada` | Revisar que el archivo esté en `datos/originales/` con el nombre exacto del config, incluidas las tildes. |
| `carece de columnas` | La base no tiene una columna obligatoria (sección 2). Revisar el nombre en el Excel. |
| `El filtro de la formación ... no encuentra registros` | Los valores de `filtro` no coinciden con `auditoria_catalogo_formaciones.csv`. |
| `La base de rendimiento no tiene hojas para los años` | Ajustar `anio_inicio` y `anio_fin` o los nombres de las hojas. |
| Avisos de `did` sobre "very few observations" o "No units in group" | Son esperables en cohortes pequeñas o del último año. No son errores. |
| Errores estándar levemente distintos en otro computador | El bootstrap depende de la versión del paquete `did`. Diferencias de 5 a 10 % son normales. |
