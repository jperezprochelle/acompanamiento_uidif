# Entrega técnica a la Universidad Viña del Mar (UVM)

**Proyecto:** Evaluación de formaciones de perfeccionamiento docente mediante registros administrativos  
**Responsables de elaboración:** Gabriela Repetto y Josefina Pérez  

> **Lectura obligatoria:** este documento explica el alcance, los archivos y la ejecución del proyecto, pero no reemplaza el informe técnico ni el manual detallado en `codigo/docs/MANUAL.md`. Los datos institucionales, incluidos identificadores seudonimizados, deben mantenerse bajo los permisos y canales de custodia definidos por la UVM. No se deben distribuir públicamente.

## 1. Propósito, preguntas y alcance

Este proyecto proporciona a la UVM un procedimiento reproducible en **R** para examinar la relación entre la participación en formaciones docentes y dos resultados administrativos de los cursos impartidos por quienes participan:

- **Nota final promedio** de sus estudiantes, en la escala institucional de 1 a 7.
- **Tasa de aprobación**, calculada sobre las matrículas válidas de las secciones atribuidas al docente.

También se construyen versiones **relativas al programa y período académico**: para cada matrícula se compara su resultado con el promedio de otros estudiantes del mismo programa y período, excluyendo su propia sección. Estas medidas buscan reducir la influencia de cambios en la composición de los programas, pero **no constituyen una medida directa de aprendizaje**.

La aplicación principal evalúa **iniciar el Diplomado en Docencia para la Educación Superior**, no certificarse. La cohorte se define como el año de la primera postulación a una versión que efectivamente comenzó; se incorporan fechas institucionalmente documentadas para versiones ausentes de la base de postulantes. Abandonar el diplomado no elimina la condición de tratado.

El análisis utiliza registros de **2021 a 2026**, con **2026 incompleto** en la base utilizada. Por tanto, las interpretaciones, especialmente en horizontes posteriores lejanos, están condicionadas a la cobertura temporal y a los supuestos econométricos del informe.

La estimación central se basa en **diferencias en diferencias con tratamiento escalonado**, siguiendo Callaway y Sant'Anna (2021). Se incluyen verificaciones mediante emparejamiento por cohorte, tendencias previas, robustez temporal, resultados relativos y comparaciones con efectos fijos de dos vías (2WFE). La aplicación metodológica de Angrist y Lavy (2001) se conserva como módulo complementario.

**Importante:** no encontrar significancia estadística no demuestra que el efecto sea exactamente cero; tampoco garantiza causalidad. La interpretación causal depende, entre otros aspectos, de tendencias paralelas, ausencia de anticipación y estabilidad razonable de la composición observada.

## 2. Inventario y finalidad de las carpetas

Las rutas siguientes se interpretan **desde la carpeta raíz de la entrega**. Si se cambia la estructura, deberán ajustarse los paths de configuración.

| Ruta | Contenido / finalidad | Observación |
|---|---|---|
| `00_LEEME.md` | Esta guía de entrega, alcance y operación | Documento de acceso inicial. |
| `Informe Diplomado UVM overleaf/` | Proyecto fuente editable del informe (`main.tex`, `secciones/`, `figuras/`) | El PDF final se genera en Overleaf y se adjunta al cerrar su versión. |
| `codigo/` | Código R, configuraciones, manual, datos de entrada y validación | Carpeta desde la que se ejecuta `main.R`. |
| `codigo/main.R` | Orquestador del pipeline | Ejecuta las fases en el orden requerido. |
| `codigo/config/config.yml` | Configuración portátil para ejecutar desde `codigo/` | Verificar rutas antes de correr. |
| `codigo/docs/MANUAL.md` | Manual técnico: parámetros, módulos, salidas, actualización y fallas | Consulta principal para operadores. |
| `codigo/validacion/` | Generador y bases **simuladas** para pruebas técnicas | Nunca confundir con los datos institucionales. |
| `corrida_mac/salidas/` | Salidas de la corrida institucional desde el Mac, con carpetas por formación y regla | Candidata a corrida de referencia; verificar contra la última versión del informe. |
| `corrida_mac/procesados/` | Datos intermedios de la corrida, algunos con identificadores seudonimizados | **Acceso restringido**; no distribuir como salidas públicas. |
| `config_corrida_mac.yml` | Configuración utilizada para la corrida institucional en Mac | Usa rutas externas específicas: puede requerir adaptación. |
| `resultados_verificacion_17dic/` | Corrida anterior de verificación y su documentación | Respaldo histórico, no mezclar con la corrida definitiva. |

La estructura exacta del paquete puede variar al cerrar la entrega. Si se cambian nombres o se eliminan carpetas históricas, debe actualizarse este inventario. El código **no** contiene necesariamente las bases administrativas originales: la institución debe colocarlas en la ruta configurada.

### 2.1 Archivos de entrada necesarios

Por defecto, `codigo/config/config.yml` espera los siguientes archivos:

| Campo de configuración | Nombre esperado | Obligatorio |
|---|---|---|
| `archivos$carga` | `Carga Docente 2021-2026 1.xlsx` | Sí |
| `archivos$rendimiento` | `Base Rendimiento 2021-2026 1.xlsx` | Sí |
| `archivos$perfeccionamiento` | `Perfeccionamiento pedagógico docente consolidado 2026 2.xlsx` | Sí |
| `formaciones$diplomado$postulantes$archivo` | `Postulantes Diplomado.xlsx` | Sí para el diplomado |
| `archivos$info_docente` | `Información del Docente.xlsx` | Opcional |
| `archivos$equivalencias` | `Equivalencias 2026.xlsx` | Opcional: módulo 14 |

Los nombres, hojas, columnas y carpetas se revisan en `config/config.yml`. Por defecto, la carga se lee de la hoja `PA_2021-2026`, el perfeccionamiento de la hoja `Perfeccionamiento` y el rendimiento de hojas anuales `2021` a `2026`. Con bases renovadas deben verificarse nuevamente estos supuestos.

**Nunca renombrar o sustituir silenciosamente una base:** conservar su fecha de corte y una copia del archivo usado para generar cada resultado.

## 3. Requisitos y primera ejecución

### 3.1 Preparación

1. Instalar R y contar con acceso a una terminal o RStudio. Instalar las dependencias desde `codigo/scripts/instalar_dependencias.R`.
2. Copiar las bases autorizadas a `codigo/datos/originales/`, o adaptar las rutas del YAML a su ubicación real.
3. Situarse en `codigo/`. Los paths de las configuraciones están definidos **relativos al directorio de trabajo**, no a la ubicación del propio YAML.
4. Verificar en el YAML: `archivos`, `hojas`, `analisis$anio_inicio`, `analisis$anio_fin`, `ultimo_anio_parcial`, `ejecucion$formaciones`, `ejecucion$reglas` y las carpetas de salida.
5. Mantener la configuración y los resultados de una corrida juntos; si se cambia un parámetro, guardar una copia del YAML con la nueva corrida.

### 3.2 Comandos

Desde terminal, ubicándose previamente en `codigo/`:

```bash
Rscript scripts/instalar_dependencias.R
Rscript main.R
```

El segundo comando usa `config/config.yml`. Para utilizar otra configuración:

```bash
Rscript main.R ruta/a/otra_configuracion.yml
```

La configuración histórica específica del Mac de elaboración se ejecutaba desde `codigo/` como:

```bash
Rscript main.R ../config_corrida_mac.yml
```

**Esta última ruta no debe asumirse portátil:** ese archivo apunta a bases situadas fuera de `codigo/` (`../../datos/originales/`) y escribe en `../corrida_mac/`. Antes de reproducirla en otra computadora, actualizar los paths del archivo.

En RStudio, abrir la carpeta `codigo/` como directorio de trabajo y ejecutar:

```r
source("main.R", encoding = "UTF-8")
```

### 3.3 Qué significa una ejecución terminada

El programa debe mostrar al final un mensaje similar a `Ejecución terminada...`. Una ejecución parcial puede crear resultados para el diplomado y fallar después en otra formación: **la existencia de carpetas no equivale a éxito de todas las corridas**.

Después de finalizar, verificar:

- `salidas/comun/` y sus auditorías de importación y catálogo de formaciones.
- Para cada formación y regla solicitadas, `salidas/<formacion>/<regla>/` con los CSV de estimación y diagnósticos.
- Los archivos `*_estado.csv`: pueden registrar estimaciones no realizadas o fallidas **sin que el proceso global haya mostrado un error fatal**.
- Los conteos de tratados, controles, cohortes y observaciones; contrastarlos con el informe de la corrida correspondiente.

Los avisos `You have an unbalanced panel. Proceeding as such.` informan que el panel docente-año es desbalanceado; **no son, por sí solos, errores de ejecución**.

## 4. Tratamiento, atribución docente e identificación

### 4.1 Dos reglas de atribución

El pipeline puede estimar ambos criterios en una misma ejecución (`ejecucion$reglas`):

- **`unico`:** analiza secciones elegibles con un solo docente atribuido. Reduce la ambigüedad sobre quién interviene en la evaluación, pero descarta secciones compartidas.
- **`todos`:** reparte por igual una sección compartida entre los docentes asignados. Aumenta cobertura, pero no permite observar la responsabilidad real de cada uno; además, las verificaciones de tendencias previas pueden deteriorarse.

Los resultados de ambas reglas son **especificaciones distintas** y deben mostrarse con sus muestras y supuestos, no solo contrastarse por significancia.

### 4.2 Población y depuración

Se conservan secciones activas y calificables, con al menos cinco estudiantes, según los parámetros del YAML. Se vinculan bases mediante identificadores de docente y la llave período–NRC. El rendimiento se agrega primero a sección y luego a docente-año, ponderado por el número de estudiantes según el diseño documentado.

El pipeline audita duplicados, matrículas sin NRC utilizable, registros de estado no válido y cortes temporales. No deben cambiarse reglas de depuración sin documentar su justificación e impacto en las muestras.

### 4.3 Grupos de control

- **Principal:** docentes no tratados todavía en el período pertinente, incluidas personas que nunca iniciaron y futuros iniciadores antes de comenzar.
- **Verificación `nevertreated`:** solo quienes nunca iniciaron la formación dentro de la ventana registrada.
- **Verificación con futuros iniciadores:** personas que iniciarán más adelante y aún no lo hacen. Su número puede ser insuficiente para estimaciones precisas.
- **Matching por cohorte:** selecciona, dentro de quienes nunca iniciaron, tres controles por tratado (configurable), usando distancia de Mahalanobis sin reemplazo **dentro de cada cohorte**, sobre nota previa, aprobación previa, tamaño de matrícula y proporción de enseñanza en línea del año anterior al inicio.

El emparejamiento mejora la similitud **observable**; no corrige automáticamente diferencias no observadas ni prueba tendencias paralelas.

### 4.4 Supuestos e inferencia

El diseño principal usa Callaway–Sant'Anna (`did`), agrupando la inferencia por docente y trabajando con un panel desbalanceado. El YAML fija **α = 0,07** (intervalos de confianza del **93 %**), bootstrap de **999** réplicas en la configuración de referencia y una semilla reproducible. Las pruebas conjuntas de efectos pretratamiento son diagnósticos: no rechazar efectos previos nulos **no confirma** el supuesto de tendencias paralelas. La exposición en el año de inicio puede ser parcial y el año 2026 es incompleto.

El método no distingue directamente un cambio en aprendizaje de un cambio en criterios de calificación; tampoco identifica por sí solo el efecto de completar o certificarse en el diplomado.

## 5. Qué ejecuta cada módulo y qué produce

Los módulos comunes se ejecutan una sola vez; después se recorren las combinaciones **formación × regla** solicitadas. Se conserva la numeración original de los módulos para mantener trazabilidad con el análisis y el manual.

| Módulo | Ruta | Función y salida principal |
|---|---|---|
| **00** | `R/01_preparacion/00_utilidades.R` | Normalización, validaciones y funciones auxiliares, incluida la estimación DiD uniforme. |
| **01** | `R/01_preparacion/01_importar_limpiar.R` | Importación y depuración de carga, rendimiento y perfeccionamiento; `salidas/comun/auditoria_*.csv` y `auditoria_catalogo_formaciones.csv`. |
| **02** | `R/01_preparacion/02_construir_panel.R` | Panel sección–docente y agregaciones; `salidas/comun/02_panel_analisis_resumen.csv`. |
| **08** | `R/01_preparacion/08_auditoria_cohortes.R` | Filtro de formación, definición de cohorte y elegibilidad; `08_registros_formacion.csv`, `08_tratamiento_unificado_resumen.csv`, `08_factibilidad_cohortes_inicio.csv`. |
| **06** | `R/02_estimacion/06_did_inicio_unificado.R` | ATT por cohorte y agregado, con grupos de control y eventos; `06_did_inicio_resultados.csv`, `06_did_inicio_eventos.csv`, `06_did_inicio_estado.csv`. |
| **07** | `R/02_estimacion/07_matching_inicio_unificado.R` | Matching por cohorte y balance; `07_matching_inicio_resultados.csv`, `07_matching_inicio_balance.csv`, `07_matching_inicio_estado.csv`. |
| **09** | `R/03_diagnosticos/09_auditoria_soporte_did.R` | Soporte de cohortes y horizonte de eventos; `09_elegibilidad_cohortes.csv`, `09_soporte_cohorte_anio.csv`, `09_auditoria_evento_mas3.csv`. |
| **10** | `R/03_diagnosticos/10_robustez_temporal.R` | Robustez temporal, año de corte y exposición desde años posteriores; `10_robustez_resultados.csv` y archivos de estado/muestras. |
| **11** | `R/03_diagnosticos/11_consolidacion_validacion.R` | Reconciliación y comparación de modelos; `11_tabla_comparativa_modelos.csv`. |
| **12** | `R/03_diagnosticos/12_validacion_identificacion.R` | Pruebas de tendencias previas, bandas simultáneas, sensibilidad por cohorte y reproducibilidad; `12_prueba_pretrends.csv`, `12_eventos_bandas.csv`. |
| **13** | `R/03_diagnosticos/13_diagnostico_cierre.R` | Resultados absolutos/relativos, contraste entre reglas y pretrends por cohorte; `13_resultados_absolutos_relativos.csv`, `13_pretrends_por_cohorte.csv`. |
| **14** | `R/03_diagnosticos/14_equivalencias_2026.R` | Auditoría opcional de equivalencias curriculares. **Se omite si falta su Excel**; no invalida el resto de módulos. |
| **15** | `R/04_replicacion_informe/15_replicacion_angrist_lavy.R` | Módulo opcional de réplica A&L, poder, asignación de cursos y figuras; `15_*.csv`, `figuras/`. |
| **16** | `R/04_replicacion_informe/16_complementos_informe.R` | Módulo opcional de 2WFE, matching apilado, descriptivos, trayectorias y comparación de estimadores; `16_*.csv`, `figuras/`. |

**Interpretación de unidades:** los coeficientes de nota están en puntos de la escala 1–7; la aprobación se guarda en proporciones cuando así lo hace el CSV y debe multiplicarse por 100 para informar **puntos porcentuales**. Revisar el encabezado de cada salida y `docs/MANUAL.md`.

## 6. Cómo evaluar otra formación: ejemplo Gamificación

En la reunión institucional del 23 de noviembre de 2026 se discutieron cursos de metodologías activas, incluidos **Gamificación** y **Aprendizaje y Servicio (A+S)**, como aplicaciones de sensibilidad. No se documentó en esa transcripción la selección inequívoca de un único taller ni el nombre completo del tercer curso propuesto. Gamificación está incluida en el código como ejemplo configurable bajo `formaciones$taller_ejemplo`.

### 6.1 Buscar nombres efectivos antes de configurar

Revisar `salidas/comun/auditoria_catalogo_formaciones.csv`, generado desde la base **efectivamente leída en esa ejecución**, y no un catálogo de otra versión. En el catálogo institucional disponible al elaborar esta guía aparecen:

- `TALLER GAMIFICACION`, en los años 2023–2026.
- `GAMIFICACION`, en 2026.

Estos nombres corresponden a registros normalizados sin tilde. Para incluir ambas denominaciones bajo una misma definición analítica, debe verificarse previamente que la UVM confirme que corresponden a la misma formación.

Si se confirma la equivalencia, la sección de configuración podría ser:

```yaml
formaciones:
  # ... mantener el bloque diplomado ...
  taller_ejemplo:
    nombre: "Taller de Gamificación"
    filtro:
      columna: nombre_curso
      valores: ["TALLER GAMIFICACION", "GAMIFICACION"]
    fuente_inicio: aprobacion
    excluir_participantes_de: ["diplomado"]
    cohortes_pretrends: []
    cohorte_sensibilidad: null
```

Activar su ejecución:

```yaml
ejecucion:
  formaciones: ["diplomado", "taller_ejemplo"]
  reglas: ["unico", "todos"]
  equivalencias: false
  replicacion_angrist_lavy: false
  complementos: false
```

No crear dos claves `ejecucion` o `formaciones`: **modificar los bloques existentes**. Para esta prueba conviene guardar una copia separada del YAML y usar carpetas de salida independientes de las del diplomado definitivo.

### 6.2 Importante: aprobar no equivale necesariamente a participar

Para talleres sin registros de fecha de inicio, `fuente_inicio: aprobacion` define la cohorte mediante el **año de primera aprobación**. Esta elección no es equivalente al tratamiento del diplomado. Inscritos o asistentes que no aprobaron pueden quedar erróneamente en el grupo de control. Por eso los resultados del taller constituyen una **aplicación técnica y una verificación de sensibilidad**, y no deben describirse como efectos causales del inicio de la participación si no existe esa información.

Si se obtienen de la UVM registros de inscripción, asistencia, entrega de producto y aprobación, debe revisarse la definición del tratamiento y, en su caso, adaptar explícitamente la lógica del módulo 08; **cambiar solo la etiqueta en el informe no basta**.

### 6.3 Diagnóstico de error: «el filtro no encuentra registros»

El mensaje:

```text
El filtro de la formación "taller_ejemplo" no encuentra registros en perfeccionamiento.
```

proviene del módulo **08** y significa que `marcar_formacion(p, f08)` devolvió cero filas. Si apareció tras completar `diplomado/unico` y `diplomado/todos`, esos análisis previos se ejecutaron, pero **no** se completó Gamificación. Que `salidas/taller_ejemplo/unico/` exista y esté vacía es esperable: se crea al iniciar la combinación, antes de que el módulo 08 se detenga.

Verificar en este orden:

1. Confirmar qué archivo de configuración se pasó a `main.R` y qué base `archivos$perfeccionamiento` se está leyendo. `Rscript main.R` y `Rscript main.R ../config_corrida_mac.yml` pueden usar archivos distintos.
2. Abrir `salidas/comun/auditoria_catalogo_formaciones.csv` de **esa misma corrida**, buscar `GAMIFICACION` y copiar literalmente el nombre presente en `curso_nombre`.
3. Verificar que `filtro$columna` sea `nombre_curso` y que `filtro$valores` sea una lista de cadenas, por ejemplo `["TALLER GAMIFICACION"]`. No utilizar `trayectoria` con nombres de cursos.
4. Ejecutar el diagnóstico reproducible siguiente desde `codigo/`, sustituyendo el YAML por el realmente utilizado:

```r
library(yaml)
library(readr)
cfg_test <- yaml::read_yaml("config/config.yml")
print(cfg_test$ejecucion$formaciones)
print(cfg_test$formaciones$taller_ejemplo$filtro)
print(cfg_test$archivos$perfeccionamiento)
catg <- readr::read_csv("salidas/comun/auditoria_catalogo_formaciones.csv", show_col_types = FALSE)
print(subset(catg, grepl("GAMIFICACION", curso_nombre, ignore.case = TRUE)))
valores <- toupper(trimws(as.character(unlist(cfg_test$formaciones$taller_ejemplo$filtro$valores))))
print(sum(catg$registros[catg$curso_nombre %in% valores], na.rm = TRUE))
```

**Interpretación:** si el último número es cero, los valores configurados no coinciden literalmente con el catálogo seleccionado. Si es positivo pero `main.R` sigue diciendo cero, es probable que se esté ejecutando con otro YAML, otra base, o que la configuración haya cambiado entre corridas; comparar las rutas impresas, el contenido real del YAML y la fecha de modificación del catálogo.

5. Una vez corregido, volver a ejecutar y comprobar `salidas/taller_ejemplo/unico/08_registros_formacion.csv` y los archivos `08_*estado`/`06_*estado` (cuando existan) **antes** de interpretar ATT.

La presencia de `You have an unbalanced panel. Proceeding as such.` **no explica este error**; es una advertencia informativa del método.

## 7. Cómo añadir una cohorte o un año nuevo

1. Recibir las bases actualizadas, registrar fecha de corte y conservar versión original.
2. Actualizar las rutas de `archivos` y las hojas de `hojas`. El rendimiento debe incluir una hoja anual para cada año del período configurado.
3. Ajustar `analisis$anio_fin`, `analisis$ultimo_anio_parcial` y el corte `did$anio_corte_robustez`.
4. Si hay una versión del diplomado ausente de postulaciones, no inventar una fecha: solicitar a la UVM información documentada y actualizar `versiones_sin_postulacion`.
5. Actualizar las listas `cohortes_pretrends` y `cohorte_sensibilidad` cuando cambie la disponibilidad temporal.
6. Ejecutar con un YAML copiado y con carpeta nueva de resultados.
7. Comparar las auditorías de importación, los conteos de docentes elegibles y la consistencia de las cohortes frente a la corrida anterior; **no** interpretar solo el cambio del ATT.
8. Si hay nuevas equivalencias curriculares, revisar el módulo 14; su implementación actual está orientada a la tabla de 2026.

La incorporación de nuevos años puede mejorar la precisión, pero no corrige por sí sola la selección no aleatoria ni garantiza identificación causal.

## 8. Validación técnica con datos simulados

La carpeta `codigo/validacion/` incluye el generador y archivos de ejemplo con estructura compatible con el proyecto. Para ejecutar la validación:

```bash
Rscript main.R validacion/config_validacion.yml
```

Las cifras simuladas son un **test técnico**, no resultados de la UVM. En la configuración de validación documentada, el efecto plantado es de **0,25** puntos y la estimación principal de referencia es aproximadamente **0,196** puntos, con IC del 93 % cercano a **[0,082; 0,310]**. Las estimaciones varían si se cambian las muestras, versiones de dependencias o decisiones de cálculo; comparar con el manual y registrar dichas diferencias.

La validación no demuestra tendencias paralelas en las bases institucionales ni convierte las estimaciones reales en pruebas causales concluyentes.

## 9. Seguridad, control de versiones y publicación

- **Bases originales e intermedias:** de acceso restringido; contienen registros administrativos o identificadores seudonimizados. El seudónimo no equivale a anonimización irreversible.
- **Datos procesados:** `datos/procesados/` y `corrida_mac/procesados/` pueden contener información detallada. Se entregan solo por canales autorizados.
- **Salidas agregadas:** revisar celdas pequeñas antes de difundir o incluir en presentaciones; en el proyecto se recomienda no revelar agregados basados en menos de cinco docentes cuando puedan permitir reidentificación.
- **Configuración recomendada para operaciones habituales:** `analisis$generar_exportaciones_detalle: false` si no se necesita generar CSV intermedios con identificadores. Verificar que los módulos sigan ejecutándose con ese parámetro.
- **Repositorios públicos:** nunca publicar bases institucionales, archivos intermedios restringidos, configuraciones que revelen rutas privadas ni resultados desagregados sensibles.
- **Trazabilidad:** cada corrida debe conservar versión del código, YAML utilizado, fecha, fecha de corte de fuentes, versiones relevantes de paquetes R, reglas de atribución y registro de incidencias.

## 10. Resultados institucionales y alcance de la entrega

El informe técnico desarrolla los resultados del diplomado y la comparación entre las dos reglas de atribución. La carpeta `corrida_mac/salidas/` contiene resultados guardados de ambas reglas. **Antes de señalarla como la corrida definitiva**, confrontar su configuración y sus CSV con las tablas y figuras de la versión final del informe; no mezclar sus errores estándar con los de `resultados_verificacion_17dic/`.

La sensibilidad con Gamificación **no está terminada** cuando existe un error de filtro en el módulo 08. No deben incorporarse resultados numéricos de ese taller al informe hasta que se complete la ejecución y se verifique el registro de tratamiento, la elegibilidad y las estimaciones.

El trabajo deja un procedimiento operativo, no una garantía de transferencia causal entre intervenciones ni una conclusión definitiva sobre el impacto del diplomado.

## 11. Problemas frecuentes y solución inicial

| Problema o mensaje | Comprobación recomendada |
|---|---|
| `Falta base de entrada` | Confirmar nombres, rutas y directorio de trabajo del YAML. |
| `carece de columnas` | Revisar la versión del Excel y sus encabezados esperados. |
| `filtro ... no encuentra registros` | Ver sección 6.3; contrastar nombre normalizado y YAML realmente ejecutado. |
| `You have an unbalanced panel...` | Advertencia esperable; verificar disponibilidad de años, no tratarla como fallo automático. |
| Módulo 14 omitido | Si no existe `Equivalencias 2026.xlsx`, revisar si esa auditoría es necesaria. |
| Archivos `*_estado.csv` con errores | Leer la columna de estado y el mensaje antes de interpretar un CSV de ATT. |
| Cambian conteos de tratados | Auditar filtro, cohortes, fechas, bases utilizadas y secciones elegibles. |
| Cambian errores estándar entre computadores | Registrar versiones de R/paquetes, semilla y réplicas bootstrap; no combinar salidas de corridas distintas. |
| Faltan salidas de una formación | Ver si el `main.R` terminó y si pasó el módulo 08 para esa combinación. |

## 12. Continuidad institucional: tareas recomendadas

Para que la herramienta no dependa de quienes la desarrollaron, la UVM debería designar un responsable de custodiar las bases, ejecutar anualmente el pipeline y validar sus auditorías. Se recomienda consolidar un registro por docente y versión de cada formación que distinga **inscripción, inicio efectivo, asistencia, entrega de evaluación, abandono, aprobación/certificación y eventual reincorporación**, con sus fechas. Las bases de solo aprobados son insuficientes para medir con precisión el efecto causal de **iniciar** una actividad de formación.

Se recomienda además registrar la atribución real de la responsabilidad de evaluación en secciones compartidas, mantener identificadores estables entre sistemas y priorizar resultados que no dependan únicamente de la nota fijada por el mismo docente.

**Checklist de aceptación interna:** verificar bases y fechas de corte; instalar paquetes; ejecutar primero con datos simulados y luego con bases institucionales; revisar auditorías y estados; confrontar tablas del informe; confirmar resguardo de información restringida; documentar incidencias, pendientes y responsable de continuidad.

---

### Referencias para profundizar

- `codigo/README.md`: introducción al repositorio de análisis.
- `codigo/docs/MANUAL.md`: documentación técnica detallada de parámetros, módulos y salidas.
- Informe institucional editable en `Informe Diplomado UVM overleaf/`: decisiones metodológicas, resultados y limitaciones.
- Callaway, B. y Sant'Anna, P. H. C. (2021). *Difference-in-Differences with Multiple Time Periods*.
- Angrist, J. D. y Lavy, V. (2001). *Does Teacher Training Affect Pupil Learning?*

**Al cerrar la entrega:** actualizar en este archivo el estado de la sección 7, la ubicación del PDF firmado o final, el nombre de la corrida definitiva, el destinatario institucional y los resultados de cualquier nueva formación efectivamente validada.
