# ==============================================================================
# Evaluación del efecto de una formación docente sobre la nota y la aprobación
# de los cursos de quienes la inician. UVM, versión para la institución (dic. 2026).
#
# Ejecutar desde la carpeta raíz:
#   Rscript main.R                                   (usa config/config.yml)
#   Rscript main.R validacion/config_validacion.yml  (prueba con datos simulados)
# En RStudio: source("main.R", encoding = "UTF-8"). Para otra configuración, definir
# antes ruta_config <- "validacion/config_validacion.yml".
#
# Qué hace:
#   1. Importa y depura las bases y arma el panel sección-docente (una sola vez).
#   2. Para cada formación de ejecucion$formaciones y cada regla de ejecucion$reglas,
#      define el tratamiento, estima y diagnostica. Los resultados de cada combinación
#      quedan en <salidas>/<formacion>/<regla>/; lo común, en <salidas>/comun/.
# Ver docs/MANUAL.md.
# ==============================================================================

options(stringsAsFactors = FALSE)
if (!file.exists("main.R") || !dir.exists("R")) stop("Ejecute main.R desde la carpeta raíz del proyecto")
args_main <- commandArgs(trailingOnly = TRUE)
if (length(args_main)) ruta_config <- args_main[1]
if (!exists("ruta_config")) ruta_config <- "config/config.yml"
if (!file.exists(ruta_config)) stop("No existe el archivo de configuración: ", ruta_config)

paquetes <- c("readxl", "readr", "dplyr", "tidyr", "purrr", "tibble", "janitor",
              "yaml", "ggplot2", "scales", "stringi", "did", "MatchIt", "fixest")
faltantes <- paquetes[!vapply(paquetes, requireNamespace, logical(1), quietly = TRUE)]
if (length(faltantes)) stop("Faltan paquetes: ", paste(faltantes, collapse = ", "),
                            ". Ejecute: Rscript scripts/instalar_dependencias.R")
cfg <- yaml::read_yaml(ruta_config)
for (entrada in unlist(cfg$archivos[c("carga", "rendimiento", "perfeccionamiento")])) {
  if (!file.exists(entrada)) stop("Falta base de entrada: ", entrada)
}
formaciones_main <- unlist(cfg$ejecucion$formaciones)
reglas_main <- unlist(cfg$ejecucion$reglas)
if (!length(formaciones_main)) stop("ejecucion$formaciones está vacío en ", ruta_config)
if (!length(reglas_main) || !all(reglas_main %in% c("unico", "todos")))
  stop("ejecucion$reglas debe contener 'unico', 'todos' o ambas")

carpeta_salidas <- if (is.null(cfg$carpetas$salidas)) "salidas" else cfg$carpetas$salidas
carpeta_procesados <- if (is.null(cfg$carpetas$procesados)) "datos/procesados" else cfg$carpetas$procesados
usar_carpetas <- function(subcarpeta) {
  dir_salidas <<- file.path(carpeta_salidas, subcarpeta)
  dir_procesados <<- file.path(carpeta_procesados, subcarpeta)
  dir.create(dir_salidas, showWarnings = FALSE, recursive = TRUE)
  dir.create(dir_procesados, showWarnings = FALSE, recursive = TRUE)
}
ejecutar <- function(archivo, descripcion) {
  cat("\n", strrep("=", 72), "\n", descripcion, "\n", archivo, "\n", sep = "")
  source(archivo, encoding = "UTF-8", local = FALSE)
}
inicio_main <- Sys.time()

# ------------------------------------------------------------------------------
# FASE 1: PREPARACIÓN COMÚN (no depende de la formación ni de la regla)
# ------------------------------------------------------------------------------
usar_carpetas("comun")
ejecutar("R/01_preparacion/00_utilidades.R", "00 | Utilidades comunes")
for (form_main in formaciones_main) formacion_cfg(cfg, form_main)   # valida la configuración antes de leer las bases
ejecutar("R/01_preparacion/01_importar_limpiar.R", "01 | Importación y depuración")
ejecutar("R/01_preparacion/02_construir_panel.R", "02 | Construcción del panel")
objetos_comunes <- c(ls(), "objetos_comunes", "form_main", "regla_main", "formacion", "regla_atribucion", "panel_analisis")

# ------------------------------------------------------------------------------
# FASE 2: UNA CORRIDA POR FORMACIÓN Y REGLA
# ------------------------------------------------------------------------------
for (form_main in formaciones_main) for (regla_main in reglas_main) {
  # Se borra lo que dejó la corrida anterior, para que ningún resultado pase de una a otra.
  rm(list = setdiff(ls(), objetos_comunes))
  # Las bases comunes (p: perfeccionamiento, c: carga, r: rendimiento) no deben cambiar entre corridas.
  if (!is.data.frame(p) || !is.data.frame(c) || !is.data.frame(r) || !is.data.frame(panel_analisis_todos))
    stop("Un módulo sobrescribió una base común (p, c, r o panel_analisis_todos)")
  formacion <- formacion_cfg(cfg, form_main)
  regla_atribucion <- regla_main
  panel_analisis <- panel_por_regla(regla_main)
  usar_carpetas(file.path(form_main, regla_main))
  cat("\n", strrep("#", 72), "\n# Formación: ", formacion$nombre, " | regla: ", regla_main,
      "\n# Resultados en ", dir_salidas, "\n", strrep("#", 72), "\n", sep = "")

  ejecutar("R/01_preparacion/08_auditoria_cohortes.R", "08 | Tratamiento y cohortes")
  ejecutar("R/02_estimacion/06_did_inicio_unificado.R", "06 | DiD escalonado (Callaway y Sant'Anna)")
  ejecutar("R/02_estimacion/07_matching_inicio_unificado.R", "07 | Emparejamiento por cohorte")
  ejecutar("R/03_diagnosticos/09_auditoria_soporte_did.R", "09 | Soporte y elegibilidad")
  ejecutar("R/03_diagnosticos/10_robustez_temporal.R", "10 | Robustez temporal")
  ejecutar("R/03_diagnosticos/11_consolidacion_validacion.R", "11 | Comparación de modelos")
  ejecutar("R/03_diagnosticos/12_validacion_identificacion.R", "12 | Tendencias previas e inferencia")
  ejecutar("R/03_diagnosticos/13_diagnostico_cierre.R", "13 | Resultados relativos y ambas reglas")
  if (!isFALSE(cfg$ejecucion$equivalencias))
    ejecutar("R/03_diagnosticos/14_equivalencias_2026.R", "14 | Equivalencias de asignaturas (opcional)")
  if (!isFALSE(cfg$ejecucion$replicacion_angrist_lavy))
    ejecutar("R/04_replicacion_informe/15_replicacion_angrist_lavy.R", "15 | Réplica de Angrist y Lavy, poder y figuras (opcional)")
  if (!isFALSE(cfg$ejecucion$complementos))
    ejecutar("R/04_replicacion_informe/16_complementos_informe.R", "16 | Complementos (opcional)")
}

cat("\nEjecución terminada en ", round(as.numeric(difftime(Sys.time(), inicio_main, units = "mins")), 1),
    " minutos. Resultados en ", carpeta_salidas, "/<formacion>/<regla>/ y ", carpeta_salidas, "/comun/.\n", sep = "")
