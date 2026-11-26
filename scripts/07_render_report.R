# 07 - Render the QC report
rmarkdown::render("reports/qc_report.Rmd", output_dir = "outputs", quiet = TRUE,
                  knit_root_dir = normalizePath("."))
message("07 done: outputs/qc_report.html")