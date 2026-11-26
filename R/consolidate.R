# Consolidate submissions ---------------------------------------------------------

consolidate_criteria <- function(subs) {
  out <- do.call(rbind, lapply(subs, function(s) s$criteria))
  out[, c("country", "subject", "file", "criterion", "ref", "essential", "status",
          "description", "document", "page", "sheet", "row")]
}

# One row per submission and criterion, like the Summary sheet of the template
summarise_criteria <- function(criteria) {
  criteria |>
    dplyr::group_by(country, subject, criterion) |>
    dplyr::summarise(
      # names differ from `essential`, which summarise() would otherwise overwrite
      n_essential = sum(essential == "Essential", na.rm = TRUE),
      n_essential_met = sum(essential == "Essential" & status %in% "Met"),
      n_essential_not_met = sum(essential == "Essential" & status %in% "Not Met"),
      n_essential_na = sum(essential == "Essential" & status %in% "Not Applicable"),
      n_essential_blank = sum(essential == "Essential" & is.na(status)),
      n_recommended_met = sum(essential == "Recommended" & status %in% "Met"),
      .groups = "drop")
}

consolidate_thresholds <- function(subs) {
  out <- do.call(rbind, lapply(subs, function(s) s$thresholds))
  out[, c("country", "subject", "ref", "statistic", "op", "threshold", "value")]
}