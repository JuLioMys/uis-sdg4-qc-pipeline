# 05 - QC log and annotated copy for each submission (openxlsx2)
source("scripts/_setup.R")
subs <- readRDS("data/processed/submissions.rds")
qc_log <- read_csv("outputs/qc_log_all.csv", show_col_types = FALSE, col_types = cols(.default = "c"))
log_dir <- dir_create("outputs", "qc_logs")
ann_dir <- dir_create("outputs", "annotated")

for (f in names(subs)) {
  stem <- tools::file_path_sans_ext(f)
  log_f <- qc_log[qc_log$file == f, ]
  write_qc_log(log_f, file.path(log_dir, paste0(stem, "_qc_log.xlsx")))
  annotate_submission(file.path("data/raw/submissions", f), log_f,
                      file.path(ann_dir, paste0(stem, "_annotated.xlsx")))
}
message("05 done: QC logs in ", log_dir, ", annotated submissions in ", ann_dir)