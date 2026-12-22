# Guía de lectura e interpretación de resultados
## Evaluación de formaciones docentes — Universidad de Viña del Mar (UVM)

**Versión:** 22 de diciembre de 2026  
**Ubicación sugerida:** `codigo/docs/GUIA_INTERPRETACION_RESULTADOS.md`  
**Documentos complementarios:** `codigo/README.md`, `codigo/docs/MANUAL.md` y `config/config.yml`.

> **Propósito.** Esta guía está dirigida a quienes ejecutan y utilizan los resultados del procedimiento en R. Explica **qué archivo abrir, qué significan sus columnas, cómo interpretar una estimación y qué revisar antes de comunicar conclusiones**. No reemplaza el manual técnico ni la revisión metodológica de cada nueva formación.

---

## 1. Ruta rápida: cómo leer una corrida en 10 pasos

Una vez ejecutado `Rscript main.R`, abra los archivos en este orden:

| Paso | Archivo | Pregunta que debe responder |
|---|---|---|
| 1 | `salidas/comun/auditoria_catalogo_formaciones.csv` | ¿La formación aparece con todos sus nombres históricos? |
| 2 | `08_registros_formacion.csv` y `08_tratamiento_unificado_resumen.csv` | ¿Se reconoció correctamente la formación y cómo se clasificaron los docentes? |
| 3 | `08_factibilidad_cohortes_inicio.csv` y `06_factibilidad_por_cohorte.csv` | ¿Cuántos tratados y cohortes tienen datos que permiten estimar efectos? |
| 4 | `06_did_inicio_estado.csv` | ¿Se completó la estimación principal o hubo celdas/problemas que impidieron estimarla? |
| 5 | `13_resultados_absolutos_relativos.csv` | ¿Cuál es el ATT principal para nota y aprobación, brutas y relativas? |
| 6 | `12_prueba_pretrends.csv` | ¿Hay evidencia de diferencias en la evolución **antes** del tratamiento? |
| 7 | `09_resumen_soporte_eventos.csv` y `12_eventos_bandas.csv` | ¿Qué cohortes y cuántos docentes sustentan cada efecto dinámico? |
| 8 | `10_robustez_resultados.csv`, `12_sensibilidad_sin_cohorte.csv` y `07_matching_inicio_balance.csv` | ¿El resultado cambia ante decisiones razonables de análisis? ¿El emparejamiento balanceó las variables? |
| 9 | `11_tabla_comparativa_modelos.csv` y `16_diferencia_estimadores.csv` | ¿Qué cambia entre métodos y son estadísticamente distinguibles sus estimaciones? |
| 10 | Archivos `*_estado.csv`, `*_muestras.csv` y auditorías | ¿Hay advertencias, pérdidas de muestra o problemas de calidad que deban acompañar la conclusión? |

**Regla esencial:** primero verificar que el tratamiento y la muestra están bien construidos; después observar el coeficiente; **antes de interpretarlo causalmente**, revisar el diseño, las tendencias previas y el soporte.

---

## 2. Organización de las carpetas

```text
codigo/
├── main.R
├── config/config.yml
├── docs/MANUAL.md
└── salidas/
    ├── comun/
    │   ├── auditoria_catalogo_formaciones.csv
    │   ├── 02_panel_analisis_resumen.csv
    │   ├── descripcion_anual.csv
    │   └── auditoria_*.csv
    ├── diplomado/
    │   ├── unico/
    │   │   └── [resultados 06 a 16]
    │   └── todos/
    │       └── [resultados 06 a 16]
    └── taller_ejemplo/
        ├── unico/
        └── todos/
```

- **`comun/`**: preparación y calidad de los datos, compartidas por todas las formaciones.
- **`<formacion>/`**: resultados de una formación definida en `config.yml`. El nombre de la carpeta corresponde a la *clave de configuración*; puede ser `taller_ejemplo` aunque el nombre visible sea «Taller de Gamificación».
- **`unico/`**: únicamente secciones con **un docente asignado**.
- **`todos/`**: incluye secciones compartidas y **reparte su peso entre los docentes asignados**. No divide la nota numérica entre ellos.
- **`datos/procesados/`**: archivos internos de procesamiento, potencialmente más sensibles. **No deben confundirse con las salidas agregadas diseñadas para compartir**.

**No mezcle filas de distintas carpetas sin comprobar la regla de atribución y la formación.** Son poblaciones de análisis que pueden diferir considerablemente.

---

## 3. Conceptos fundamentales

### 3.1 Tratamiento, cohorte y grupos de comparación

- **Tratado**: docente identificado como participante de la formación según la definición configurada.
- **Cohorte (`g_anual`, `anio_inicio`, `cohorte`)**: año de la primera exposición definida por el procedimiento. Para el diplomado se usa la primera postulación a una versión que efectivamente comenzó; para Gamificación se usa la primera **aprobación registrada**.
- **Nunca iniciado**: docente sin inicio observado de esa formación bajo la definición y ventana empleadas; **no significa** que no haya participado en ninguna otra capacitación.
- **Aún no iniciado**: docente que iniciará en un año posterior y puede actuar como comparación mientras no haya iniciado, sujeto al diseño y a la anticipación.
- **Celdas grupo-tiempo**: combinaciones de cohorte y año calendario utilizadas para estimar efectos; algunas pueden no ser estimables.
- **Unidad principal del panel**: docente-año; los indicadores se construyen a partir de las secciones y sus estudiantes.

**Aclaración importante:** los `registros` encontrados en la base de perfeccionamiento, los docentes únicos identificados y los *tratados elegibles para el ATT* son cantidades distintas.

### 3.2 Qué representan los resultados

| Resultado | Unidad del ATT | Interpretación de ejemplo |
|---|---|---|
| `nota` o nota bruta | Puntos en escala de 1 a 7 | `att = -0.10` equivale a −0,10 puntos de nota media. |
| `aprobacion` bruta | Proporción entre 0 y 1 | `att = -0.021` equivale a −2,1 **puntos porcentuales**; no a −2,1 %. |
| Nota relativa al programa | Puntos de nota respecto de la referencia de programa-período | `att = 0.02` equivale a +0,02 puntos de nota relativa. |
| Aprobación relativa al programa | Proporción relativa a referencia de programa-período | `att = -0.012` equivale a −1,2 puntos porcentuales relativos. |

La versión **relativa al programa** compara el resultado con la media de otros estudiantes de su programa y período, excluyendo la propia sección. Su objetivo es reducir diferencias en la composición de los programas; **no equivale a una medición externa del aprendizaje**.

### 3.3 Qué es el ATT

**ATT** (*Average Treatment Effect on the Treated*) es el efecto promedio estimado para el grupo de docentes tratados bajo el modelo y los supuestos de identificación. En el DiD escalonado, primero se calculan efectos por cohorte y período; después se agregan.

**No se debe decir automáticamente** «el diplomado causó una disminución de 0,10» por observar `att = -0.10`. La interpretación causal requiere, entre otros elementos, comparabilidad de las tendencias potenciales, tratamiento correctamente definido y ausencia de problemas graves de composición o anticipación.

### 3.4 Incertidumbre: EE, intervalos y significancia

| Columna habitual | Significado | Cómo leerla |
|---|---|---|
| `att` | Estimación puntual | Magnitud y dirección estimadas. |
| `ee` | Error estándar | Incertidumbre de la estimación; no es un efecto. |
| `ic93_inf`, `ic93_sup` | Límites inferior y superior del intervalo de confianza del 93 % | Si ambos límites quedan del mismo lado de 0, el intervalo excluye 0. |
| `significativo_alpha07` | Indicador automático de significancia al 7 % | `TRUE` / `1` no garantiza validez causal. |
| `p_normal_aprox`, `p_aprox` | Valor p aproximado de un contraste sobre el efecto | Se compara con `alpha = 0.07`, considerando el método de inferencia usado. |
| `alpha` | Nivel de significancia | En el proyecto: 0,07. |
| `confianza` | Nivel de confianza | En el proyecto: 0,93. |
| `celdas_validas`, `celdas_faltantes` | Comparaciones cohortes-años disponibles o no estimables | Revisar especialmente cuando la muestra es pequeña. |

Un intervalo que **incluye 0** indica que no se rechaza la hipótesis de efecto cero al umbral especificado. **No demuestra que el efecto sea exactamente cero.** Un intervalo también permite evaluar qué magnitudes quedan o no quedan compatibles con los datos, en el marco del modelo.

### 3.5 Diferencia entre significancia, credibilidad y relevancia

1. **Significancia estadística:** ¿el intervalo excluye cero?
2. **Credibilidad causal:** ¿el diseño y los diagnósticos permiten atribuir el cambio a la formación?
3. **Relevancia práctica:** ¿la magnitud del efecto sería relevante para la institución?

Puede haber una estimación significativa con **credibilidad causal insuficiente**. Ese es un punto central de la aplicación a Gamificación.

---

## 4. Diccionario de salidas, módulo por módulo

Los nombres listados se comprobaron contra el paquete institucional disponible. Algunas salidas son opcionales y pueden faltar según la configuración, los datos o la factibilidad de cada estimación.

### 4.1 Preparación común (`salidas/comun/`)

| Archivo / familia | Qué contiene | Qué comprobar |
|---|---|---|
| `auditoria_catalogo_formaciones.csv` | Catálogo de nombres de formaciones observado en los datos | Variantes históricas que deben entrar al filtro; por ejemplo `GAMIFICACION` y `TALLER GAMIFICACION`. |
| `02_panel_analisis_resumen.csv` | Resumen del panel construido | Cobertura de años, docentes y observaciones, según variables del archivo. |
| `descripcion_anual.csv` | Caracterización anual de la muestra | Cambios atípicos de tamaño, resultados o composición. |
| `auditoria_carga_periodos.csv` y `auditoria_periodos_por_hoja.csv` | Cobertura y correspondencia de períodos | Que el año y período se hayan leído correctamente. |
| `auditoria_cruce_carga_rendimiento.csv` | Integración entre carga y rendimiento | Qué registros se logran vincular. |
| `auditoria_exclusiones_rendimiento.csv` | Exclusiones de rendimiento | Cuántos registros se descartan y por qué. |
| `auditoria_matriculas_repetidas.csv`, `auditoria_actividad_repetida.csv`, `auditoria_conflictos_duplicados.csv` | Riesgos de duplicación | Que los totales no resulten artificialmente inflados. |
| `auditoria_info_docente_cobertura.csv` | Cobertura de información docente | Posibles ausencias de datos auxiliares. |
| `auditoria_notas_conceptuales*.csv` | Presencia / tratamiento de calificaciones conceptuales | Si afectan la definición de resultados calificables. |

**Cómo leer una auditoría:** no suponga que un número distinto de cero siempre representa un error. Revise el motivo, las reglas de exclusión y si el resultado final sigue siendo consistente con las bases de origen.

### 4.2 Módulo 08 — Identificación del tratamiento y factibilidad

| Archivo | Columnas observadas o relevantes | Interpretación |
|---|---|---|
| `08_registros_formacion.csv` | `trayectoria`, `curso_nombre`, `anio_certificado`, `registros` | Cuenta **registros** administrativos, no necesariamente docentes únicos ni tratados elegibles. |
| `08_tratamiento_unificado_resumen.csv` | `rol_analitico`, `g_anual`, `docentes` | Número de docentes por rol analítico y cohorte. |
| `08_tratamiento_unificado_validacion.csv` | `rol_analitico`, `docentes`, `retornos`, `certificados` | Auditoría de situaciones de retorno/certificación. |
| `08_factibilidad_cohortes_inicio.csv` | `anio_inicio`, `docentes_inicio`, `con_1_anio_pre`, `con_1_anio_post_inicio`, `con_pre_y_post_inicio` | Cantidad de personas identificadas y disponibilidad **descriptiva** de seguimiento antes/después. |
| `08_controles_potenciales_por_anio.csv` | `anio`, `controles_temporales_potenciales`, `controles_sin_postulacion` | Oferta potencial de controles en cada año. |
| `08_auditoria_control_calidad.csv` | Inicio, certificación, retornos, alertas | Inconsistencias administrativas que requieren atención. |
| `08_auditoria_postulaciones_por_version.csv` | `version`, `fecha_inicio`, `n_postulaciones`, `n_docentes` | Cobertura de versiones cuando se usa postulaciones. |
| `08_auditoria_trayectorias_resumen.csv` | `trayectoria`, `docentes` | Participación observada por trayectoria. |

**No confundir:** `con_pre_y_post_inicio` de 08 no tiene por qué ser igual al conteo final de tratados de los archivos 06 o 13. La selección final depende de elegibilidad de resultados, grupo de comparación, estimando y otras restricciones.

### 4.3 Módulo 06 — Diferencias en diferencias escalonadas (Callaway y Sant’Anna)

| Archivo | Columnas relevantes | Interpretación |
|---|---|---|
| `06_did_inicio_resultados.csv` | `especificacion`, `resultado`, `att`, `ee`, `ic93_inf`, `ic93_sup`, `docentes_tratados`, `observaciones`, `celdas_validas` | Efecto agregado por especificación y resultado. **Identifique explícitamente cuál especificación se informa.** |
| `06_did_inicio_eventos.csv` | `especificacion`, `resultado`, `tiempo_relativo`, `att`, `ee`, límites del IC | Estimación para un año relativo al inicio (`0`, `+1`, `+2`, etc.). |
| `06_factibilidad_por_cohorte.csv` | `g_anual`, `docentes`, `con_pre_post` | Soporte de cohortes en el conjunto utilizado por el módulo. |
| `06_did_celdas_diagnostico.csv` | `especificacion`, `resultado`, `cohorte`, `valida`, `motivo`, `n_celdas` | Por qué algunas comparaciones pueden no estimarse. |
| `06_did_inicio_estado.csv` | `especificacion`, `resultado`, `estado`, `detalle` | Estado de cada intento de estimación. |
| `06_composicion_anual.csv` | `anio`, `nunca_iniciados`, `aun_no_iniciados`, `iniciados` | Evolución de la composición de grupos. |

**El ATT de una especificación no es automáticamente comparable con el de otra:** el conjunto de controles, las cohortes usadas y el estimando pueden cambiar. El proyecto utiliza un estimador apropiado para inicios escalonados y compara alternativas como controles nunca iniciados y aún no iniciados.

### 4.4 Módulo 07 — Emparejamiento por cohorte

| Archivo | Qué mirar | Interpretación |
|---|---|---|
| `07_matching_inicio_conteo.csv` | Tratados y controles antes/después de emparejar | ¿Se encontraron hasta tres controles por tratado? |
| `07_matching_inicio_balance.csv` | `cohorte`, `variable`, `smd_antes`, `smd_despues` | La **diferencia estandarizada de medias (SMD)** debería disminuir en valor absoluto después del emparejamiento. |
| `07_matching_inicio_resultados.csv` | `cohorte`, `resultado`, `att`, `ee`, IC | Resultado de la comparación emparejada por cohorte. |
| `07_matching_inicio_estado.csv` | Estado, motivo y conteos | Cohortes que no pudieron emparejarse o estimarse. |

**Precaución:** un SMD menor es mejor, pero el emparejamiento no garantiza eliminar diferencias no observadas. Si persisten diferencias grandes, la comparación sigue siendo frágil. En la presentación se documentaron SMD posteriores superiores a 0,25 para algunas variables/cohortes.

### 4.5 Módulo 09 — Soporte de los estudios de eventos

| Archivo | Columnas relevantes | Uso |
|---|---|---|
| `09_resumen_soporte_eventos.csv` | `resultado`, `tiempo_relativo`, `cohortes_con_pares`, `docentes_pares_suma` | Cuántas cohortes y pares respaldan cada año relativo. |
| `09_soporte_cohorte_anio.csv` | `cohorte`, `anio`, `tiempo_relativo`, `tratados_con_pre_gmenos1_y_t`, `controles_potenciales_con_pre_y_t` | Identifica exactamente de dónde sale el soporte de cada evento. |
| `09_auditoria_evento_mas3.csv` | Cohorte, año, tratados, advertencia | Permite evaluar específicamente un efecto tardío como `+3`. |
| `09_elegibilidad_cohortes.csv`, `09_descomposicion_tratados.csv` | Elegibilidad y motivos | Reconcilian tratados identificados con tratados efectivamente utilizables. |

**Ejemplo:** en el diplomado, el efecto de nota del año `+3` se apoya en **11 docentes de la cohorte 2023**. Aunque el intervalo excluya cero, no debe comunicarse como evidencia estable de un efecto tardío sin nuevas cohortes.

### 4.6 Módulo 10 — Robustez temporal

| Archivo | Qué mirar | Uso |
|---|---|---|
| `10_robustez_resultados.csv` | `corte`, `resultado`, `estimando`, `att`, `ee`, IC, `advertencia` | Efecto en diferentes ventanas temporales o definiciones de agregación. |
| `10_robustez_muestras.csv` | `corte`, tratados, controles, observaciones | Cambios de muestra que acompañan la comparación. |
| `10_robustez_eventos.csv` | `corte`, `evento`, efecto e IC | Cambios en la trayectoria dinámica. |
| `10_robustez_celdas.csv`, `10_robustez_estado.csv` | Comparaciones válidas y estado | Motivos de resultados faltantes. |

Un corte `hasta_2025` **no es una cohorte**: excluye años calendario posteriores a 2025. En cambio, quitar la *cohorte 2025* excluye del análisis a quienes iniciaron ese año, incluso si tienen datos de otros años.

### 4.7 Módulo 11 — Comparaciones, reconciliación y calidad de la comparación

| Archivo | Uso |
|---|---|
| `11_tabla_comparativa_modelos.csv` | Reúne modelos y variantes: compare `modelo`, `corte`, `resultado`, `estimando`, `att`, `ee`, límites de IC, `unidad`. |
| `11_cohortes_comunes_resultados.csv` y `11_cohortes_comunes_muestras.csv` | Comparaciones restringidas a cohortes/muestras más homogéneas; revise el `criterio`. |
| `11_reconciliacion_06_10.csv` | Comprueba concordancia entre estimaciones equivalentes de los módulos 06 y 10; revise `att_coincide`, `ee_coincide`, `estado`. |
| `11_matching_balance_resumen.csv` | Mayor SMD absoluto previo y posterior por cohorte. |
| `11_cohortes_comunes_celdas.csv`, `11_cohortes_comunes_estado.csv` | Soporte y estado de las comparaciones. |

**No confundir diferencias de signo con diferencias significativas entre métodos.** Para probar que dos estimadores difieren, consulte `16_diferencia_estimadores.csv`.

### 4.8 Módulo 12 — Tendencias previas y efectos dinámicos

| Archivo | Columnas clave | Lectura |
|---|---|---|
| `12_prueba_pretrends.csv` | `escenario`, `resultado`, `estadistico_wald`, `p_wald_pre`, `rechaza_pre`, `celdas_pre_estimables`, `celdas_pre_faltantes` | Contraste conjunto de efectos previos estimables. |
| `12_eventos_bandas.csv` | `evento`, `att`, IC puntual y `banda93_simultanea_inf/sup` | Bandas simultáneas: adecuadas al interpretar varios períodos a la vez. |
| `12_sensibilidad_sin_cohorte.csv` | `escenario`, `resultado`, `att`, `ee`, IC | Resultado al excluir la cohorte configurada. |
| `12_muestras.csv`, `12_estado.csv` | Muestra y estado | Cuántos datos hay detrás de cada escenario. |
| `12_reproducibilidad_bootstrap.csv` | Semilla, réplicas, estimaciones de dos corridas, `reproducible` | Prueba técnica de reproducibilidad. |

**Cómo leer `p_wald_pre`:**

- `p_wald_pre < 0.07`: **se rechaza** la hipótesis conjunta de efectos previos nulos, señal de alerta importante para el diseño.
- `p_wald_pre >= 0.07`: **no se rechaza**, pero **no prueba** que las tendencias paralelas sean verdaderas; el test puede tener poca potencia.
- Un resultado presentado como `0` o `<0.001` puede ser un redondeo, no una probabilidad matemáticamente idéntica a cero.
- La prueba es un **diagnóstico**, no una certificación automática de causalidad.

### 4.9 Módulo 13 — Resultado consolidado bruto y relativo

Este es el **archivo recomendado para construir la tabla ejecutiva** de una formación:

`13_resultados_absolutos_relativos.csv`

| Columna comprobada | Qué significa |
|---|---|
| `escenario` | Variante analítica ejecutada. |
| `regla_atribucion` | Regla `unico` o `todos`. |
| `corte` | Ventana temporal de la estimación. |
| `resultado` | Nota o aprobación, según variable del archivo. |
| `tipo_escala` | Bruta o relativa. |
| `att`, `ee` | Estimación puntual e incertidumbre. |
| `ic93_inf`, `ic93_sup` | Intervalo de confianza del 93 %. |
| `significativo_alpha07` | Indicador estadístico al umbral configurado. |
| `p_wald_pre` | Diagnóstico de tendencias previas asociado. |
| `tratados`, `controles_sin_inicio`, `observaciones` | Tamaños de muestra del escenario. |
| `excluidos_sin_pre_post`, `celdas_validas` | Pérdidas de elegibilidad y soporte. |

Archivos complementarios: `13_pretrends_por_cohorte.csv`, `13_cobertura_resultados.csv`, `13_celdas_att.csv`, `13_auditoria_referencias.csv`, `13_reconciliacion_inferencia.csv` y `13_estado.csv`. Sirven para comprobar cobertura, soporte, construcción de la escala relativa y consistencia entre fuentes.

### 4.10 Módulo 14 — Equivalencias curriculares

| Archivo | Lectura |
|---|---|
| `14_auditoria_equivalencias.csv` | Revisión de códigos de asignaturas de la modernización curricular de 2026, correspondencias y casos sin equivalencia. |
| `14_continuidad_asignaturas.csv` | Continuidad de asignaturas identificadas después de reconciliar códigos, bajo la lógica específica del módulo. |

**Precaución:** el módulo 14 disponible fue programado para equivalencias de 2026. Para nuevas reformas curriculares posteriores debe revisarse; sus diagnósticos no se generalizan automáticamente a 2027 o 2028.

### 4.11 Módulo 15 — Replicación de Angrist y Lavy y complementos

| Archivo | Lectura |
|---|---|
| `15_replica_tabla1_angrist_lavy.csv` | Estimaciones con distintas estrategias de referencia; examine `estrategia`, `horizonte`, muestra y unidad. |
| `15_comparacion_angrist_lavy.csv`, `15_angrist_lavy_cifras_originales.csv` | Insumos para comparar resultados del proyecto con cifras del estudio de referencia. |
| `15_escala_desviaciones.csv` | Desviaciones estándar usadas para expresar efectos en unidades comparables. |
| `15_poder_grupos_control.csv` | Efecto mínimo detectable (`emd`) bajo ciertos diseños; no equivale al ATT observado. |
| `15_asignacion_cursos.csv` | Cambios en características de cursos asignados después del inicio. |
| `15_trayectorias_por_cohorte.csv` | Trayectorias descriptivas por cohorte. |

**Interpretación del efecto mínimo detectable:** informa qué magnitud podría detectar el análisis con una potencia determinada, según sus supuestos. No significa que magnitudes menores sean imposibles ni que el programa necesariamente produzca ese cambio.

### 4.12 Módulo 16 — Modelos alternativos y trayectorias

| Archivo | Qué mirar |
|---|---|
| `16_matching_apilado.csv` | Estimación del emparejamiento apilado e intervalos; no necesariamente igual al estimando principal. |
| `16_twfe_muestra.csv`, `16_twfe_periodo_base.csv`, `16_twfe_eventos.csv` | Modelos de efectos fijos de docente y año, variantes y dinámicas. |
| `16_diferencia_estimadores.csv` | **Diferencia estimada entre estimadores**, con intervalo calculado mediante bootstrap; es la prueba pertinente para comparar dos métodos estadísticamente. |
| `16_descriptivos_pre.csv` | Características previas de tratados y controles. |
| `16_trayectorias_agrupadas.csv` y `16_controles_trayectorias.csv` | Evolución descriptiva y controles que sostienen cada comparación temporal. |
| `16_nota_por_regimen.csv` | Notas por régimen académico. |

Los gráficos `figuras/F1` a `F4` facilitan la comunicación, pero deben leerse con sus tablas subyacentes y notas metodológicas. **Las trayectorias brutas no son por sí mismas efectos causales**.

---

## 5. Ejemplo completo A: Diplomado en Docencia para la Educación Superior

*Cifras redondeadas de la presentación final del 22 de diciembre de 2026; al reproducirlas se debe usar la corrida y configuración correspondientes.*

### 5.1 Resultado principal (regla `unico`)

| Resultado | ATT | IC 93 % | p de prueba previa | Lectura |
|---|---:|---|---:|---|
| Nota bruta | −0,10 puntos | [−0,25; +0,04] | 0,070 | No significativo al 7 %; diagnóstico previo **muy cercano al umbral**. |
| Aprobación bruta | −2,1 pp | [−5,0; +0,7] | 0,263 | No significativo; no rechazo de test previo. |
| Nota relativa | +0,02 puntos | [−0,11; +0,15] | 0,106 | No significativo; cambio prácticamente nulo en escala relativa. |
| Aprobación relativa | −1,2 pp | [−4,0; +1,6] | 0,282 | No significativo. |

**Conclusión admisible:** «Con los datos y supuestos del estudio, no se detecta un efecto estadísticamente significativo del inicio del diplomado sobre estas medidas. Los intervalos permiten descartar algunas mejoras grandes, pero no efectos de menor magnitud».

**No afirmar:** «Se demostró que el diplomado no tiene ningún efecto» o «Todos los docentes empeoraron 0,10 puntos».

### 5.2 ¿Por qué no se privilegia `todos`?

La regla de reparto por igual aumenta la muestra, pero la presentación reporta **rechazo de las pruebas previas para las cuatro medidas**. La regla `unico` no las rechaza al umbral del 7 %, aunque para nota bruta está justo en el límite. La selección de la regla principal responde tanto a la atribución más clara de las calificaciones como al diagnóstico de comparabilidad; **no prueba que la regla `unico` sea perfecta**.

### 5.3 ¿Qué hacer con el año `+3`?

El estudio de eventos registra una estimación negativa y significativa en `+3`, pero el soporte se restringe a **11 docentes de la cohorte 2023**. Debe informarse como un hallazgo **frágil y sujeto a seguimiento**, no como evidencia concluyente de que el efecto aparece al tercer año.

### 5.4 ¿Por qué la nota bruta y la relativa pueden diferir?

Los docentes pueden dictar tipos de cursos o programas distintos después del inicio. La nota relativa intenta descontar parte de esas diferencias de composición. En la presentación se observa una reducción de la proporción de secciones trimestrales después del inicio; **esto es una explicación descriptiva plausible, no prueba por sí sola el mecanismo causal**.

---

## 6. Ejemplo completo B: Taller de Gamificación

Se unificaron las denominaciones `TALLER GAMIFICACION` y `GAMIFICACION` conforme a la tabla de equivalencias de la institución. El filtro corregido reconoció **125 registros** administrativos (frente a 120 antes de la corrección). **Los registros no equivalen a tratados elegibles.**

Como no hay una base de postulantes equivalente, la definición disponible para la formación es el **año de la primera aprobación**, no la fecha real de inicio. Quienes participaron pero no aprobaron pueden quedar clasificados entre los no tratados; esto limita la interpretación.

| Resultado | Regla `unico` | Regla `todos` | Lectura |
|---|---:|---:|---|
| Nota bruta | −0,27 puntos* | −0,17 puntos* | Intervalos de 93 % excluyen cero. |
| Aprobación bruta | −3,1 pp | −2,3 pp* | Significativo solamente con `todos`. |
| Nota relativa | −0,01 puntos | +0,05 puntos | No significativos. |
| Aprobación relativa | −0,06 pp | −0,5 pp | No significativos. |
| Prueba previa, nota | p < 0,001 | p < 0,001 | Rechazo en ambas reglas. |
| Prueba previa, aprobación | p = 0,019 | p < 0,001 | Rechazo en ambas reglas. |

\* Estadísticamente significativo al 7 % **bajo el modelo**.

**Tamaños del análisis:** `unico`: 47 tratados, 1.289 controles nunca iniciados y 3.505 observaciones; `todos`: 59 tratados, 2.621 controles nunca iniciados y 6.695 observaciones.

**Interpretación correcta:** «El procedimiento puede ejecutarse con otra formación, pero las diferencias previas y la definición del tratamiento no respaldan atribuir causalmente los coeficientes negativos al taller».

**Interpretación incorrecta:** «Gamificación reduce las notas». El signo y la significancia del ATT no bastan cuando falla un diagnóstico clave de identificación.

**Contraste adicional:** el matching apilado de la regla `unico` produjo aproximadamente +0,03 puntos de nota, EE 0,06, no significativo. **No se debe presentar como una contradicción causal automática**: las muestras, los métodos y el estimando pueden ser diferentes.

---

## 7. Guía para clasificar una nueva corrida: ¿qué se puede concluir?

| Situación observada | Conclusión prudente | Acción sugerida |
|---|---|---|
| El filtro no reconoce la formación | No se ha construido correctamente el tratamiento | Revisar catálogo, nombres equivalentes y fechas. |
| No hay suficientes tratados con antes/después | No hay soporte suficiente para esa estimación | Reportar factibilidad; no forzar un ATT. |
| `estado` indica error o celdas no estimables | La salida puede estar incompleta | Revisar `detalle`, celdas y muestras. |
| IC incluye 0; pruebas previas sin rechazo | No se detecta efecto significativo | Informar intervalo y magnitudes compatibles; no afirmar efecto nulo. |
| IC excluye 0; pruebas previas sin rechazo | Evidencia estadística compatible con un efecto | Aún revisar supuestos, composición, robustez y medición del tratamiento. |
| IC excluye 0; pruebas previas rechazan | Asociación estimada significativa, **sin respaldo suficiente para causalidad** | Evitar lenguaje causal, revisar diseño y muestras alternativas. |
| Efecto solo en `+3`, con una cohorte | Hallazgo de baja generalización | Revisar `09_auditoria_evento_mas3.csv`; esperar seguimiento adicional. |
| `unico` y `todos` difieren | Sensibilidad a atribución y muestra | Comparar diagnósticos, soporte y reglas antes de escoger una. |
| Matching mejora resultados pero balance queda deficiente | Robustez insuficiente para resolver confusión | Documentar las variables mal balanceadas. |
| Estimadores tienen signos opuestos | No necesariamente son significativamente distintos | Consultar intervalo de **la diferencia** en el módulo 16. |

### Protocolo mínimo para publicar o presentar un resultado

Marque cada verificación antes de redactar conclusiones:

- [ ] Formación identificada, incluidas denominaciones históricas equivalentes.
- [ ] Definición de tratamiento explicitada: **inicio**, **aprobación** u otra.
- [ ] Se documentó la exclusión de participantes de otras formaciones y sus implicancias.
- [ ] Se eligió y explicó la regla `unico` o `todos`.
- [ ] Número de tratados, cohortes, controles y observaciones comprobado.
- [ ] Se revisaron el estado del modelo y las celdas no estimables.
- [ ] Se revisaron las pruebas de tendencias previas **sin tratarlas como certificación**.
- [ ] Se evaluó el soporte de cada horizonte dinámico.
- [ ] Se consultaron estimaciones de robustez y el balance del matching.
- [ ] Se comprobó el significado de unidades: puntos de nota o puntos porcentuales.
- [ ] Se informó si el último año está incompleto.
- [ ] Se separó claramente «significativo», «causalmente creíble» y «relevante para decisiones».

---

## 8. Preguntas frecuentes

**¿Qué hago si `att` o `ee` aparece como `NA`?**  
Primero revise el archivo `*_estado.csv` del mismo módulo y los diagnósticos de celdas. Puede deberse a falta de tratados, controles, observaciones previas, soporte por cohorte o problemas computacionales. **No sustituya `NA` por cero**.

**¿Un `p_wald_pre` mayor que 0,07 confirma tendencias paralelas?**  
No. Solo significa que esa prueba no encontró evidencia estadística suficiente para rechazar su hipótesis nula al umbral establecido. La ausencia de rechazo puede reflejar baja potencia.

**¿Una estimación no significativa demuestra que la formación no sirve?**  
No. La conclusión es relativa al resultado medido, la muestra, el horizonte, el diseño y la precisión. Las notas internas pueden no medir íntegramente el aprendizaje.

**¿Puedo afirmar que se midió el efecto de completar el diplomado?**  
No con la definición principal disponible: el diplomado se estudia desde el **inicio**, porque no existe un registro completo de abandonos. Completar una formación es otra intervención/estimando.

**¿Puedo decir que Gamificación se evaluó desde que comenzó?**  
No. En esta aplicación, la exposición se fechó mediante la **primera aprobación observada**. Esa distinción debe aparecer en toda interpretación.

**¿Por qué una fila con pocos tratados puede dar un efecto grande?**  
Muestras pequeñas y horizontes con una sola cohorte pueden producir estimaciones inestables. Revise módulo 09 y el intervalo de confianza.

**¿Cuál archivo abro si solo necesito reportar cuatro resultados?**  
`13_resultados_absolutos_relativos.csv`, filtrando formación, regla, ventana temporal y escalas correctas; después valide con `12_prueba_pretrends.csv` y `09_resumen_soporte_eventos.csv`.

**¿Qué hago al añadir datos de 2027?**  
Actualizar bases y `config.yml`, ejecutar `main.R`, revisar cobertura de hojas/años, nuevas cohortes, definiciones de tratamiento, cortes de robustez y **volver a pasar la lista de validación anterior**. No reutilice automáticamente la interpretación redactada con 2026.

**¿Qué sucede si aparece otro nombre para una formación?**  
Buscar todas las variantes en `auditoria_catalogo_formaciones.csv`; confirmar institucionalmente que son equivalentes y actualizar el filtro. Después volver a ejecutar la corrida y verificar diferencias de registros **y** muestras elegibles.

**¿Los CSV agregados se pueden compartir sin revisar?**  
Están pensados como resultados agregados, pero para difusión externa es recomendable revisar celdas con conteos muy pequeños y las normas de confidencialidad institucional. Nunca adjuntar bases originales o procesadas con identificadores sin autorización.

---

## 9. Plantilla para informar resultados de una formación nueva

Copie y complete **solo con cifras verificadas de la nueva corrida**:

> **Formación y tratamiento.** Se evaluó [nombre], identificada mediante [filtro y equivalencias]. El año de tratamiento corresponde a [inicio real / primera aprobación / otra definición]. Se excluyó a [criterios].
>
> **Datos y muestra.** El análisis utiliza registros de [años]. Bajo la regla [unico/todos] se emplearon [n] docentes tratados, [n] controles y [n] observaciones docente-año, con [n] cohortes estimables.
>
> **Resultado principal.** El ATT sobre [resultado] fue [valor] [puntos / pp], con IC del [nivel] % [límite inferior; límite superior]. [Incluye / excluye] cero.
>
> **Identificación y robustez.** La prueba conjunta de tendencias previas arrojó p = [valor]. El resultado [se mantiene / cambia] en [cortes, cohorte excluida, matching], con las limitaciones [especificar].
>
> **Interpretación.** [Afirmación ajustada a precisión y supuestos]. Este resultado [sí/no] admite una interpretación causal razonablemente sustentada bajo los supuestos discutidos.

---

## 10. Referencias operativas y alcance

**Alcance:** los ejemplos corresponden a la versión de datos y código de diciembre de 2026. Las columnas y los nombres podrían cambiar tras futuras actualizaciones del procedimiento. **Ante discrepancias, tienen prioridad la corrida verificada, su `config.yml`, las auditorías y el manual técnico del mismo paquete**, no las cifras ilustrativas de esta guía.

**Recomendación de mantenimiento:** al actualizar scripts o agregar una formación, actualizar esta guía si cambian el esquema de los CSV, los estimandos o las reglas de elegibilidad. Registrar fecha, versión y responsable de cada cambio.
