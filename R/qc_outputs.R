# QC outputs with openxlsx2 ---------------------------------------------------------
# * a QC log per submission (one row per issue);
# * an annotated copy: each flagged cell coloured and commented, the rest untouched.

SEVERITY_FILL <- c(error = "FFFFC7CE", warning = "FFFFEB9C")

style_table <- function(wb, sheet, n_cols, n_rows, widths) {
  last <- openxlsx2::int2col(n_cols)
  wb <- openxlsx2::wb_add_font(wb, sheet, dims = sprintf("A1:%s1", last), name = "Arial", bold = TRUE, size = 10)
  wb <- openxlsx2::wb_add_fill(wb, sheet, dims = sprintf("A1:%s1", last), color = openxlsx2::wb_color(hex = "FFD9E2F3"))
  wb <- openxlsx2::wb_set_col_widths(wb, sheet, cols = seq_len(n_cols), widths = widths)
  openxlsx2::wb_freeze_pane(wb, sheet, first_row = TRUE)
}

write_qc_log <- function(log, out_path) {
  x <- as.data.frame(log[, c("severity", "rule_id", "sheet", "cell", "ref", "message")])
  wb <- openxlsx2::wb_workbook(creator = "QC pipeline")
  wb <- openxlsx2::wb_add_worksheet(wb, "QC log")
  wb <- openxlsx2::wb_add_data(wb, "QC log", x, na = "")
  wb <- style_table(wb, "QC log", ncol(x), nrow(x), c(10, 9, 18, 8, 18, 70))
  for (r in seq_len(nrow(x))) {
    wb <- openxlsx2::wb_add_fill(wb, "QC log", dims = sprintf("A%d", r + 1),
                                 color = openxlsx2::wb_color(hex = SEVERITY_FILL[[x$severity[r]]]))
  }
  openxlsx2::wb_save(wb, out_path, overwrite = TRUE)
  invisible(out_path)
}

annotate_submission <- function(in_path, log, out_path) {
  wb <- openxlsx2::wb_load(in_path)
  by_cell <- split(log, paste(log$sheet, log$cell, sep = "!"))   # one comment per cell
  for (key in names(by_cell)) {
    issues <- by_cell[[key]]
    sev <- if (any(issues$severity == "error")) "error" else "warning"
    text <- paste(sprintf("[%s] %s", issues$rule_id, issues$message), collapse = "\n")
    wb <- openxlsx2::wb_add_fill(wb, issues$sheet[1], dims = issues$cell[1],
                                 color = openxlsx2::wb_color(hex = SEVERITY_FILL[[sev]]))
    wb <- openxlsx2::wb_add_comment(wb, issues$sheet[1], dims = issues$cell[1],
                                    comment = openxlsx2::wb_comment(text = text, author = "UIS QC", width = 4, height = 4))
  }
  openxlsx2::wb_save(wb, out_path, overwrite = TRUE)
  invisible(out_path)
}