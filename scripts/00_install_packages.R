pkgs <- c("openxlsx2", "zip", "readxl", "dplyr", "purrr", "readr", "tidyr", "tibble",
          "ggplot2", "rmarkdown", "knitr", "testthat", "withr")
missing <- setdiff(pkgs, rownames(installed.packages()))
if (length(missing)) install.packages(missing)