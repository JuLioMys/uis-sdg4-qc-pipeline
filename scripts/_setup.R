suppressPackageStartupMessages({
  library(openxlsx2); library(readxl); library(dplyr); library(purrr); library(readr)
})
for (f in list.files("R", pattern = "\\.R$", full.names = TRUE)) source(f)
dir_create <- function(...) { p <- file.path(...); dir.create(p, showWarnings = FALSE, recursive = TRUE); invisible(p) }