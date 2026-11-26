# 02 - French, Spanish, Portuguese and Russian versions
source("scripts/_setup.R")
out <- dir_create("data", "processed", "templates", "translated")
labels <- read_labels("data/translations/labels.csv")
for (subject in c("reading", "mathematics")) {
  translate_all(sprintf("data/processed/templates/template_2027_%s.xlsx", subject), out, labels)
}
message("02 done: ", length(list.files(out)), " translated templates in ", out)