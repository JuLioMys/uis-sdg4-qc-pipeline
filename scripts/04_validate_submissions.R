# 04 - Read every submission (readxl) and apply the validation rules
source("scripts/_setup.R")
subs <- read_submissions("data/raw/submissions")
rules <- read_rules("data/validation/rules.csv")
qc_log <- validate_all(subs, rules)

dir_create("outputs"); dir_create("data", "processed")
write_csv(qc_log, "outputs/qc_log_all.csv", na = "")
saveRDS(subs, "data/processed/submissions.rds")

print(count(qc_log, file, severity))
message("04 done: ", nrow(qc_log), " issues in ", length(subs), " submissions")