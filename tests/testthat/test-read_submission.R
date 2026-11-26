gha <- read_submission(sub_path("GHA_reading_2024.xlsx"))

test_that("readxl reads every criterion sheet", {
  expect_equal(gha$meta$country, "Republic of Ghana")
  expect_equal(sort(unique(gha$criteria$criterion)), 1:7)
  expect_equal(nrow(gha$criteria), 59)
})

test_that("each value keeps its Excel row", {
  r <- gha$criteria[gha$criteria$ref == "1.1a (R)", ]
  expect_equal(r$row, 4)
  expect_equal(r$status, "Met")
})

test_that("the errors seeded in the fictional countries are caught", {
  rules <- read_rules(rules_path)
  expected <- list(ARA_reading_2027 = c("C01", "C02", "C03", "T01"),
                   BOR_mathematics_2027 = c("C07", "C08", "S01", "O02", "T02"),
                   CVD_reading_2027 = c("C04", "O01", "T01"))
  for (stem in names(expected)) {
    log <- validate_submission(read_submission(sub_path(paste0(stem, ".xlsx"))), rules)
    expect_true(all(expected[[stem]] %in% log$rule_id), info = stem)
  }
})