# ==============================================================================
# OBJETIVO: Agregar matrículas por sección y construir panel docente-anio con pesos por estudiantes y regla de atribucion.
# ==============================================================================

message("02/04: Construcción de indicadores y panel")
# Una nota pertenece a una matrícula-sección, no individualmente a TEO o LAB.

# ETAPA 2A. Rendimiento por sección: el número de estudiantes determina los pesos.
secciones_r <- r |> dplyr::group_by(periodo_nrc) |> dplyr::summarise(
 periodo=dplyr::first(periodo), anio=dplyr::first(anio),
 asignatura_rend=dplyr::first(asignatura_id),
 n_estudiantes=dplyr::n(), nota_media=mean(nota, na.rm=TRUE),
 tasa_aprobacion=mean(estado_nota=="APROBADO",na.rm=TRUE),
 n_aprobados=sum(estado_nota=="APROBADO"),
 n_reprobados=sum(estado_nota=="REPROBADO"),
 n_programas=dplyr::n_distinct(cod_programa), .groups="drop")
assert_unica(secciones_r, "periodo_nrc", "resultados_seccion")
# Cada docente puede tener más de una actividad. Resumir a una fila por sección-docente.

# ETAPA 2B. Asignaciones de carga: identificar el número de docentes por sección.
actividades_doc <- c |> dplyr::group_by(periodo_nrc, docente_id) |> dplyr::summarise(
 periodo=dplyr::first(periodo), anio=dplyr::first(anio), asignatura_id=dplyr::first(asignatura_id),
 componentes=paste(sort(unique(tipo_actividad)),collapse="+"),
 n_componentes=dplyr::n_distinct(tipo_actividad),
 modalidad=normalizar(dplyr::first(metodo_educ)),
 tipo_personal=normalizar(dplyr::first(tp_personal)),
 # No sumar PORC_RESPON sin validar: la interpretación por componente puede solaparse.
 responsabilidad_max=max(porc_respon,na.rm=TRUE), .groups="drop")
actividades_doc$responsabilidad_max[!is.finite(actividades_doc$responsabilidad_max)] <- NA_real_
seccion_doc <- actividades_doc |> dplyr::add_count(periodo_nrc,name="n_docentes_seccion") |>
 dplyr::left_join(secciones_r, by="periodo_nrc", suffix=c("_carga","_rend")) |>
 dplyr::mutate(asignatura_coincide=asignatura_id==asignatura_rend,
 seccion_atribuible=!is.na(n_estudiantes) & n_docentes_seccion==1 & asignatura_coincide %in% TRUE)
reporte(seccion_doc |> dplyr::summarise(n_seccion_docente=dplyr::n(),
 n_con_resultados=sum(!is.na(n_estudiantes)),
 n_atribuibles=sum(seccion_atribuible),
 n_varios_docentes=sum(n_docentes_seccion>1),
 n_discrepancia_asignatura=sum(asignatura_coincide %in% FALSE,na.rm=TRUE)),"auditoria_cruce_carga_rendimiento.csv")
# Guardar tabla de nivel sección sin IDs individuales; detalle solo bajo configuración explícita.
guardar(secciones_r,"resultados_seccion.csv")
if(isTRUE(cfg$analisis$generar_exportaciones_detalle)) guardar(seccion_doc,"seccion_docente_restringido.csv")

# ETAPA 2C. Panel sección-docente. No depende de la formación evaluada: el tratamiento lo agrega
# el 08 (tratamiento_docente) en cada corrida.
panel <- seccion_doc

# ETAPA 2D. Panel de análisis y reglas de atribución.
# panel_analisis_todos: todas las secciones con resultados, 5 o más estudiantes (config) y la
# misma asignatura en carga y rendimiento, con peso_docente = 1 / n° de docentes de la sección.
# Regla "unico": solo secciones con un docente. Sin saber qué docente pone la nota o diseña la
# evaluación, repartir una sección compartida diluye el efecto del tratado y contamina a los
# controles que la comparten.
# Regla "todos": secciones compartidas repartidas por igual entre sus docentes (indicación de la
# institución, 23 nov 2026: que la responsabilidad sume más de 100 % no significa nada).
# main.R fija la regla de cada corrida con panel_por_regla().
panel_analisis_todos <- panel |>
  dplyr::filter(!is.na(n_estudiantes), asignatura_coincide %in% TRUE,
                n_estudiantes >= as.integer(cfg$analisis$minimo_estudiantes_seccion),
                anio_carga >= cfg$analisis$anio_inicio, anio_carga <= cfg$analisis$anio_fin) |>
  dplyr::mutate(peso_docente = 1 / n_docentes_seccion)
panel_por_regla <- function(regla) {
  if (!regla %in% c("todos", "unico")) stop("La regla de atribución debe ser 'unico' o 'todos'")
  if (regla == "unico") dplyr::filter(panel_analisis_todos, n_docentes_seccion == 1L) else panel_analisis_todos
}
reporte(dplyr::bind_rows(lapply(c("unico", "todos"), function(regla) {
  panel_por_regla(regla) |>
    dplyr::group_by(anio_carga) |>
    dplyr::summarise(regla = regla, pares_seccion_docente = dplyr::n(),
                     secciones = dplyr::n_distinct(periodo_nrc), docentes = dplyr::n_distinct(docente_id),
                     pares_en_secciones_compartidas = sum(n_docentes_seccion > 1L), .groups = "drop")
})), "02_panel_analisis_resumen.csv")
reporte(panel_por_regla("unico") |> dplyr::group_by(anio_carga) |> dplyr::summarise(
 n_secciones=dplyr::n(),
 n_docentes=dplyr::n_distinct(docente_id),
 promedio_nota=stats::weighted.mean(nota_media, n_estudiantes, na.rm=TRUE),
 aprobacion=stats::weighted.mean(tasa_aprobacion, n_estudiantes, na.rm=TRUE),
 n_estudiantes=sum(n_estudiantes, na.rm=TRUE),
 .groups="drop"),
 "descripcion_anual.csv")
message("02: panel de análisis con ", nrow(panel_analisis_todos), " pares sección-docente (",
        sum(panel_analisis_todos$n_docentes_seccion == 1L), " en secciones con un docente)")
