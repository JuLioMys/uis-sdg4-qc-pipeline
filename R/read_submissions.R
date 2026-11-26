# Read country submissions with readxl --------------------------------------
# Every value keeps its sheet and cell, so each issue points to the cell to fix.

read_xl_text <- function(path, sheet, range) {
  readxl::read_excel(path, sheet = sheet, range = range, col_names = FALSE,
                     col_types = "text", .name_repair = "minimal")
}

read_overview <- function(path) {
  x <- read_xl_text(path, "Overview", LAYOUT$overview_range)
  tibble::tibble(field = x[[1]], value = blank_to_na(x[[2]]),
                 sheet = "Overview", cell = cell_ref("B", 3:11))
}

read_evidence <- function(path) {
  v <- blank_to_na(read_xl_text(path, "Evidence", LAYOUT$evidence_range)[[1]])
  v[!is.na(v)]
}

read_criterion <- function(path, sheet) {
  first <- LAYOUT$criterion_header_row + 1
  x <- read_xl_text(path, sheet, sprintf("A%d:G200", first))
  if (nrow(x) == 0) return(NULL)
  names(x) <- names(LAYOUT$criterion_cols)
  x[] <- lapply(x, blank_to_na)
  x$row <- first + seq_len(nrow(x)) - 1      # Excel row of each requirement
  x <- x[!is.na(x$ref), ]
  x$sheet <- sheet
  x$criterion <- as.integer(sub("Criterion ", "", sheet, fixed = TRUE))
  x
}

read_thresholds <- function(path) {
  x <- read_xl_text(path, "Threshold checks", LAYOUT$threshold_range)
  names(x) <- c("ref", "statistic", "op", "threshold", "value")
  x$row <- 5:13
  x$threshold <- as.numeric(x$threshold)
  x$value <- suppressWarnings(as.numeric(x$value))
  x$sheet <- "Threshold checks"
  x$cell <- cell_ref("E", x$row)
  x[!is.na(x$ref), ]
}

read_scorepoints <- function(path, subject) {
  if (subject == "Mathematics") {
    x <- read_xl_text(path, "Score-point check", "A5:D12")
    out <- tibble::tibble(ref = blank_to_na(x[[1]]), label = x[[2]],
                          value = suppressWarnings(as.numeric(x[[3]])),
                          minimum = suppressWarnings(as.numeric(x[[4]])),
                          cell = cell_ref("C", 5:12))
  } else {
    x <- read_xl_text(path, "Score-point check", "A5:B10")
    out <- tibble::tibble(ref = c(NA, "1.1a (R)", "1.2a (R)", NA, NA, NA), label = x[[1]],
                          value = suppressWarnings(as.numeric(x[[2]])),
                          minimum = c(NA, 20, 10, NA, NA, NA),
                          cell = cell_ref("B", 5:10))
  }
  out$sheet <- "Score-point check"
  out
}

read_submission <- function(path) {
  overview <- read_overview(path)
  subject <- overview$value[overview$field == "Subject"]
  country <- overview$value[overview$field == "Country"]
  evidence <- read_evidence(path)
  
  criteria <- do.call(rbind, lapply(LAYOUT$criterion_sheets, function(s) read_criterion(path, s)))
  # is every cited document listed in the Evidence sheet?
  criteria$doc_listed <- vapply(criteria$document, function(d) {
    if (is.na(d)) return(NA)
    all(trimws(strsplit(d, "\n|;")[[1]]) %in% evidence)
  }, logical(1))
  
  add_meta <- function(df) { df$file <- basename(path); df$country <- country; df$subject <- subject; df }
  list(meta = list(file = basename(path), country = country, subject = subject),
       overview = add_meta(overview),
       evidence = evidence,
       criteria = add_meta(criteria),
       thresholds = add_meta(read_thresholds(path)),
       scorepoints = add_meta(read_scorepoints(path, subject)))
}

read_submissions <- function(dir) {
  files <- list.files(dir, pattern = "^[^~].*\\.xlsx$", full.names = TRUE)
  purrr::map(files, read_submission) |> purrr::set_names(basename(files))
}