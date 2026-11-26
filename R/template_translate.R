# Language versions from one label table ---------------------------------------
# Drop-down codes (Met / Not Met / Not Applicable) stay in English on purpose:
# they are the values processed centrally.

LANGUAGES <- c("fr", "es", "pt", "ru")

read_labels <- function(path = path_proj("data", "translations", "labels.csv")) {
  labels <- readr::read_csv(path, show_col_types = FALSE, locale = readr::locale(encoding = "UTF-8"))
  wild <- labels$sheet == "Criterion *"            # same header on the 7 sheets
  expanded <- do.call(rbind, lapply(LAYOUT$criterion_sheets, function(s) transform(labels[wild, ], sheet = s)))
  rbind(labels[!wild, ], expanded)
}

translate_template <- function(in_path, out_path, lang, labels = read_labels()) {
  wb <- openxlsx2::wb_load(in_path)
  for (i in seq_len(nrow(labels))) {
    wb <- set_value_keep_style(wb, labels$sheet[i], labels$dims[i], labels[[lang]][i])
  }
  openxlsx2::wb_save(wb, out_path, overwrite = TRUE)
  invisible(out_path)
}

translate_all <- function(in_path, out_dir, labels = read_labels()) {
  stem <- tools::file_path_sans_ext(basename(in_path))
  vapply(LANGUAGES, function(lang)
    translate_template(in_path, file.path(out_dir, sprintf("%s_%s.xlsx", stem, lang)), lang, labels),
    character(1))
}