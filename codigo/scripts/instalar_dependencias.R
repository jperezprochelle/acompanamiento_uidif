# Ejecutar desde cualquier directorio: Rscript scripts/instalar_dependencias.R
paquetes <- c("readxl","writexl","readr","dplyr","tidyr","tibble","purrr", "janitor","stringi","scales","yaml","ggplot2","did","MatchIt","fixest")
faltan <- paquetes[!vapply(paquetes, requireNamespace, logical(1), quietly = TRUE)]
if(length(faltan)) {
  message("Instalando: ", paste(faltan,collapse=", "))
  install.packages(faltan, repos="https://cloud.r-project.org")
} else message("Todas las dependencias estan instaladas.")
