# 01 - Update the 2026 master templates to 2027 (openxlsx2)
source("scripts/_setup.R")
out <- dir_create("data", "processed", "templates")
changes <- read_csv("data/validation/changes_2027.csv", show_col_types = FALSE)

for (subject in c("reading", "mathematics")) {
  update_template(
    in_path  = sprintf("data/raw/templates/template_2026_%s.xlsx", subject),
    out_path = file.path(out, sprintf("template_2027_%s.xlsx", subject)),
    changes  = changes)
}
message("01 done: 2027 templates in ", out)