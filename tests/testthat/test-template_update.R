src <- file.path(root, "data", "raw", "templates", "template_2026_reading.xlsx")
changes <- readr::read_csv(file.path(root, "data", "validation", "changes_2027.csv"), show_col_types = FALSE)
out <- withr::local_tempfile(fileext = ".xlsx")
update_template(src, out, changes)

test_that("the update keeps every existing validation and conditional format", {
  before <- template_fingerprint(src); after <- template_fingerprint(out)
  untouched <- before$sheet != "Threshold checks"
  expect_equal(after[untouched, ], before[untouched, ], ignore_attr = TRUE)
  expect_equal(after$cond_formats, before$cond_formats)
})

test_that("text changes keep the original cell style", {
  expect_equal(openxlsx2::wb_get_cell_style(openxlsx2::wb_load(out), "Overview", "A11"),
               openxlsx2::wb_get_cell_style(openxlsx2::wb_load(src), "Overview", "A11"))
})