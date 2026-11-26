# Shared helpers --------------------------------------------------------------

path_proj <- function(...) file.path(getOption("qc.root", "."), ...)

# Layout of the evidence templates (one place to change if the template moves)
LAYOUT <- list(
  criterion_sheets = paste("Criterion", 1:7),
  criterion_header_row = 3,
  criterion_cols = c(ref = "A", requirement = "B", description = "C",
                     essential = "D", status = "E", document = "F", page = "G"),
  overview_range = "A3:B11",
  evidence_range = "C7:C40",
  threshold_range = "A5:E13",
  allowed_status = c("Met", "Not Met", "Not Applicable")
)

# TRUE when a description starts with "N/A" or "Not applicable"
starts_na <- function(x) {
  !is.na(x) & grepl("^\\s*(N/?A|Not applicable)\\b", x, ignore.case = TRUE)
}

# Compare a value with a threshold using an operator written as text
meets <- function(value, op, threshold) {
  value <- suppressWarnings(as.numeric(value))
  threshold <- rep_len(suppressWarnings(as.numeric(threshold)), length(value))
  op <- rep_len(op, length(value))   # ifelse() takes its length from `op`
  out <- ifelse(op == ">=", value >= threshold,
                ifelse(op == "<=", value <= threshold, NA))
  out[is.na(value)] <- NA
  out
}

# Column letter + row number -> Excel reference ("E12")
cell_ref <- function(col, row) paste0(col, row)

# Empty strings become NA
blank_to_na <- function(x) {
  x <- trimws(as.character(x))
  x[x == ""] <- NA_character_
  x
}