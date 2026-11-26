# Rule-based validation -------------------------------------------------------
# Rules live in data/validation/rules.csv. Each has a table, a severity, a
# message, the column of the cell to report and an R expression that is TRUE
# when the row is valid.

read_rules <- function(path = path_proj("data", "validation", "rules.csv")) {
  rules <- readr::read_csv(path, show_col_types = FALSE)
  stopifnot(all(c("rule_id", "table", "severity", "description", "cell_col", "test") %in% names(rules)),
            !anyDuplicated(rules$rule_id),
            all(rules$severity %in% c("error", "warning")))
  rules
}

# Evaluate one rule on one table; return the failing rows as QC issues
apply_rule <- function(rule, data) {
  if (is.null(data) || nrow(data) == 0) return(NULL)
  ok <- eval(parse(text = rule$test), envir = data, enclos = environment(starts_na))
  if (length(ok) == 1) ok <- rep(ok, nrow(data))
  if (length(ok) != nrow(data)) stop("Rule ", rule$rule_id, " did not return one value per row")
  bad <- which(!is.na(ok) & !ok)
  if (length(bad) == 0) return(NULL)
  d <- data[bad, , drop = FALSE]
  cell <- if ("cell" %in% names(d)) d$cell else cell_ref(rule$cell_col, d$row)
  tibble::tibble(
    file = d$file, country = d$country, subject = d$subject,
    rule_id = rule$rule_id, severity = rule$severity,
    sheet = d$sheet, cell = cell,
    ref = if ("ref" %in% names(d)) d$ref else if ("field" %in% names(d)) d$field else NA_character_,
    message = rule$description
  )
}

validate_submission <- function(sub, rules = read_rules()) {
  issues <- lapply(seq_len(nrow(rules)), function(i) apply_rule(rules[i, ], sub[[rules$table[i]]]))
  out <- do.call(rbind, issues)
  if (is.null(out)) out <- empty_qc_log()
  out
}

validate_all <- function(subs, rules = read_rules()) {
  log <- do.call(rbind, lapply(subs, validate_submission, rules = rules))
  log <- log[order(log$file, log$severity, log$sheet, log$rule_id), ]
  rownames(log) <- NULL
  log
}

empty_qc_log <- function() {
  tibble::tibble(file = character(), country = character(), subject = character(),
                 rule_id = character(), severity = character(), sheet = character(),
                 cell = character(), ref = character(), message = character())
}