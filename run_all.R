# Runs the whole pipeline in order. Open the RStudio project and source this file.
steps <- c("scripts/01_update_templates.R", "scripts/02_translate_templates.R",
           "scripts/04_validate_submissions.R", "scripts/05_qc_outputs.R",
           "scripts/06_consolidate.R", "scripts/07_render_report.R")
for (s in steps) {
  message("\n== ", s)
  source(s, local = new.env())
}