rules <- read_rules(rules_path)
rule <- function(id) rules[rules$rule_id == id, ]

# A small table built by hand: we know exactly what each rule should find
crit <- tibble::tibble(
  ref = c("1.1", "1.2", "1.3", "1.4", "1.5"),
  essential = c("Essential", "Essential", "Essential", "Recommended", "Essential"),
  status = c("Met", "Not Met", NA, "Met", "Met"),
  description = c("Done.", "Not done.", "N/A - group administered", "Done.", "Not applicable. First year."),
  document = c("Report", "Report", NA, NA, "Report"),
  doc_listed = c(TRUE, TRUE, NA, NA, FALSE),
  row = 4:8, sheet = "Criterion 1", file = "x.xlsx", country = "X", subject = "Reading"
)

test_that("meets() compares with the operator written in the template", {
  expect_equal(meets(c(0.93, 0.65, NA), ">=", 0.70), c(TRUE, FALSE, NA))
})

test_that("C03 flags an essential requirement marked Not Met, with its cell", {
  out <- apply_rule(rule("C03"), crit)
  expect_equal(out$ref, "1.2")
  expect_equal(out$cell, "E5")
})

test_that("C02 accepts a blank status when the description says N/A", {
  expect_null(apply_rule(rule("C02"), crit))
})

test_that("C05 flags 'Not applicable' descriptions marked Met", {
  expect_equal(apply_rule(rule("C05"), crit)$ref, "1.5")
})