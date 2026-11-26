# SDG 4.1.1a evidence templates: automated update, validation and consolidation in R

> **Educational project.** This repository is a portfolio exercise that shows a
> data-processing workflow. It is not affiliated with, endorsed by or produced for
> UNESCO or the UNESCO Institute for Statistics (UIS). See [Data and rights](#data-and-rights).

A reproducible RStudio project that automates the Excel workflow of an education
survey cycle: **update** the data-collection templates, produce **language
versions**, **read** country submissions, **validate** them against explicit
rules, and **consolidate** the results into a database and a QC report.

The workflow uses Excel versions of the UIS evidence templates for SDG indicator
4.1.1a (minimum proficiency in reading and mathematics), which countries complete
to show that a national assessment meets the UIS reporting criteria.

![Issues found by rule](outputs/figures/issues_by_rule.png)

## Pipeline

```mermaid
flowchart LR
  A[2026 master templates] -->|01 openxlsx2| B[2027 templates]
  B -->|02 label table| C[FR / ES / PT / RU versions]
  E[Country submissions] -->|04 readxl + rules.csv| F[QC log]
  F -->|05 openxlsx2| G[QC log and annotated copy per country]
  E -->|06| H[Consolidated database]
  F --> I[07 QC report]
  H --> I
```

| Step | Script | What it shows | Main tools |
|---|---|---|---|
| 1 | `01_update_templates.R` | Updates the 2026 templates to 2027 from a change log: a version stamp, a new label, a new accepted year range and a new data-entry column with formulas. Formatting, drop-down lists and conditional formats are preserved. | `openxlsx2` |
| 2 | `02_translate_templates.R` | Produces French, Spanish, Portuguese and Russian versions from one label table, so every version keeps the same structure and formulas. | `openxlsx2`, `readr` |
| 4 | `04_validate_submissions.R` | Reads every submission, keeping the sheet and cell of each value, and applies the rules in `data/validation/rules.csv`. | `readxl`, `purrr` |
| 5 | `05_qc_outputs.R` | Writes a QC log per country and an annotated copy of the submission, with flagged cells coloured and commented. | `openxlsx2` |
| 6 | `06_consolidate.R` | Stacks all submissions into one long table, a summary by criterion and a table of reported statistics. | `dplyr` |
| 7 | `07_render_report.R` | Renders the HTML QC report. | `rmarkdown`, `ggplot2` |

The functions are covered by `testthat` tests in `tests/testthat/` (16 checks), run on each push by GitHub Actions.

## Data and rights

**Templates.** The Excel templates in `data/raw/templates/` were built by the
author from the PDF templates published by the UIS on
[Templates for submitting evidence for SDG indicator 4.1.1 reporting](https://www.uis.unesco.org/en/templates-submission-data-criteria-use-assessment-report-sdg-4-1-1)
(MPLa reading and mathematics, Criterion 1 and Criteria 2–7). They are an
unofficial conversion for demonstration only; the UIS provides official
editable versions on request.

**Country submissions.**

| File | Description |
|---|---|
| `ARA_*`, `BOR_*`, `CVD_*` | **Fictional countries** (Arandia, Borealia, Costaverde). The values are invented and errors were seeded on purpose to test the validation rules. They do not describe any real country or assessment. |
| `GHA_*_2024.xlsx` | Excel version of the completed example for Ghana's National Standardised Test, published by the UIS on the page above with the Government of Ghana's permission. Named contacts were removed. |

**Rights.** All rights to the templates, the requirement texts and the
published example belong to UNESCO and the UIS (© UNESCO-UIS 2026; the templates
were developed by ACER International UK). They are used here **solely for
educational purposes**, to illustrate a data-processing workflow. This
repository makes no official claim about any country's assessment, and any
finding shown here is the output of a teaching exercise, not a UIS assessment.

## Validation rules

Rules live in [`data/validation/rules.csv`](data/validation/rules.csv), not in the code. Each rule has a table, a severity, a message and an R expression that is `TRUE` when the row is valid; adding a rule means adding a line.

| Rule | Severity | Checks |
|---|---|---|
| C01–C03 | error | Status values, essential requirements without status or marked *Not Met* |
| C04–C08 | warning | Missing descriptions, *N/A* descriptions marked *Met*, documents not cited or not listed in Evidence, template example text left in place |
| T01–T02 | error / warning | Reported statistics against UIS thresholds (reliability ≥ 0.70, PCM indices, item discrimination) |
| S01 | error | Criterion 1 score-point minimums |
| O01–O02 | error | Required Overview fields and a valid administration year |

All errors seeded in the fictional submissions are caught (see `tests/testthat/test-read_submission.R`).

![Annotated submission](docs/img/annotated_example.png)

## How to run

1. Open `uis-sdg4-qc-pipeline.Rproj` in RStudio.
2. Restore the exact package versions once: `renv::restore()` (renv activates itself when the project opens; see [Reproducibility](#reproducibility)).
3. Run the whole pipeline: `source("run_all.R")`.
4. Run the tests: `source("tests/testthat.R")` (or `Rscript tests/testthat.R`).

Outputs: `outputs/qc_report.html`, `outputs/qc_logs/`, `outputs/annotated/` and `data/processed/consolidated/`.

## Reproducibility

The package environment is managed with [`renv`](https://rstudio.github.io/renv/), so the pipeline runs with the same package versions on every machine.

- `renv.lock` records the R version and the exact version and source of every package used.
- `renv/` and `.Rprofile` activate a project-local library when the project opens, so the pipeline does not depend on, or change, your global R packages.
- `renv::restore()` installs the versions in `renv.lock`. The GitHub Actions workflow does the same with `r-lib/actions/setup-renv`, so CI tests run against the same versions.

If you add or update a package, run `renv::snapshot()` and commit the new `renv.lock`. `renv::status()` shows whether the library and the lockfile agree.

`scripts/00_install_packages.R` installs the latest versions of the packages without `renv`. Use it only if `renv::restore()` is not possible, because results may then differ across package versions.

## Project structure

```
uis-sdg4-qc-pipeline/
├── uis-sdg4-qc-pipeline.Rproj
├── renv.lock                     # exact package versions (renv)
├── renv/, .Rprofile              # renv activation
├── run_all.R                     # runs the steps in order
├── R/                            # functions, one file per step
│   ├── utils.R                   # layout of the templates and shared helpers
│   ├── template_update.R         # 01 update with openxlsx2
│   ├── template_translate.R      # 02 language versions
│   ├── read_submissions.R        # 04 reading with readxl
│   ├── validate_rules.R          # 04 rule engine
│   ├── qc_outputs.R              # 05 QC logs and annotated copies
│   └── consolidate.R             # 06 consolidation
├── scripts/                      # one script per step
├── data/
│   ├── raw/templates/            # master templates (read-only)
│   ├── raw/submissions/          # country submissions (read-only)
│   ├── validation/               # rules.csv, changes_2027.csv
│   ├── translations/labels.csv   # EN / FR / ES / PT / RU labels
│   └── processed/                # generated templates and consolidated data
├── outputs/                      # QC logs, annotated files, report, figures
├── reports/qc_report.Rmd
├── tests/testthat/               # unit tests
└── .github/workflows/qc-pipeline.yaml
```

## Notes

- Raw files are never edited: every change is made by code and written to `data/processed/` or `outputs/`.
- Drop-down codes (*Met*, *Not Met*, *Not Applicable*) stay in English in every language version, because they are the values processed centrally.
- Translations of the labels are a working draft for review by native speakers.

Author: Julio Torres · [github.com/JuLioMys](https://github.com/JuLioMys)
