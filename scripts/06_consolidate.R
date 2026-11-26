# 06 - Consolidated database of all submissions
source("scripts/_setup.R")
subs <- readRDS("data/processed/submissions.rds")

criteria <- consolidate_criteria(subs)
summary <- summarise_criteria(criteria)
thresholds <- consolidate_thresholds(subs)

out <- dir_create("data", "processed", "consolidated")
write_csv(criteria, file.path(out, "criteria_long.csv"), na = "")
write_csv(summary, file.path(out, "summary_by_criterion.csv"), na = "")
write_csv(thresholds, file.path(out, "reported_statistics.csv"), na = "")
message("06 done: consolidated files in ", out)