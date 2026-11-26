# Update the master template for a new survey cycle (openxlsx2) ----------------
# openxlsx2 edits the workbook in place: styles, drop-down lists, conditional
# formats and formulas that are not touched stay as they were.

update_template <- function(in_path, out_path, changes) {
  if (is.character(changes)) changes <- readr::read_csv(changes, show_col_types = FALSE)
  wb <- openxlsx2::wb_load(in_path)
  for (i in seq_len(nrow(changes))) {
    ch <- changes[i, ]
    wb <- switch(ch$action,
                 set_value      = set_value_keep_style(wb, ch$sheet, ch$dims, ch$value),
                 set_year_range = set_year_range(wb, ch$sheet, ch$dims, ch$value),
                 add_prev_cycle = add_prev_cycle(wb, ch$sheet),
                 stop("Unknown action in change log: ", ch$action))
  }
  openxlsx2::wb_save(wb, out_path, overwrite = TRUE)
  invisible(out_path)
}

# Write a value without losing the cell's formatting
set_value_keep_style <- function(wb, sheet, dims, value) {
  style <- openxlsx2::wb_get_cell_style(wb, sheet = sheet, dims = dims)
  wb <- openxlsx2::wb_add_data(wb, sheet = sheet, x = value, dims = dims, col_names = FALSE)
  openxlsx2::wb_set_cell_style(wb, sheet = sheet, dims = dims, style = style)
}

# Replace the accepted year range of a whole-number validation
set_year_range <- function(wb, sheet, dims, value) {
  rng <- as.integer(strsplit(value, "-", fixed = TRUE)[[1]])
  ws <- wb$worksheets[[which(wb$get_sheet_names() == sheet)]]
  keep <- !grepl(sprintf('sqref="%s"', dims), ws$dataValidations, fixed = TRUE)
  ws$dataValidations <- ws$dataValidations[keep]          # drop the old rule
  openxlsx2::wb_add_data_validation(
    wb, sheet = sheet, dims = dims, type = "whole", operator = "between",
    value = rng, show_error_msg = TRUE, error_title = "Administration year",
    error = sprintf("Enter a year between %d and %d.", rng[1], rng[2]))
}

# New data-entry column + formula: like adding a new year to a multi-year template
add_prev_cycle <- function(wb, sheet = "Threshold checks") {
  rows <- 5:13
  header_style <- openxlsx2::wb_get_cell_style(wb, sheet = sheet, dims = "E4")
  input_style  <- openxlsx2::wb_get_cell_style(wb, sheet = sheet, dims = "E5")
  wb <- openxlsx2::wb_add_data(wb, sheet, x = "Previous cycle value", dims = "G4", col_names = FALSE)
  wb <- openxlsx2::wb_add_data(wb, sheet, x = "Change vs previous cycle", dims = "H4", col_names = FALSE)
  wb <- openxlsx2::wb_set_cell_style(wb, sheet, dims = "G4:H4", style = header_style)
  wb <- openxlsx2::wb_set_cell_style(wb, sheet, dims = "G5:G13", style = input_style)
  for (r in rows) {
    wb <- openxlsx2::wb_add_formula(wb, sheet,
                                    x = sprintf('IF(OR(E%1$d="",G%1$d=""),"",E%1$d-G%1$d)', r), dims = sprintf("H%d", r))
  }
  wb <- openxlsx2::wb_add_data_validation(wb, sheet, dims = "G5:G13", type = "decimal",
                                          operator = "between", value = c(-100, 100), show_error_msg = TRUE, error = "Enter a number.")
  openxlsx2::wb_set_col_widths(wb, sheet, cols = 7:8, widths = c(16, 20))
}

# Count validations and conditional formats per sheet (used by the tests)
template_fingerprint <- function(path) {
  wb <- openxlsx2::wb_load(path)
  sheets <- wb$get_sheet_names()
  data.frame(
    sheet = unname(sheets),
    validations = vapply(seq_along(sheets), function(i) length(wb$worksheets[[i]]$dataValidations), integer(1)),
    cond_formats = vapply(seq_along(sheets), function(i) length(wb$worksheets[[i]]$conditionalFormatting), integer(1)),
    row.names = NULL)
}