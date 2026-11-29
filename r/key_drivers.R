# Member experience key-driver analysis in R (base R only), on the 2025 CMS HCAHPS release.
#
# Same method as analysis.py: a hospital-level standardized regression of "would definitely recommend" on 6
# experience dimensions. The 2025 HCAHPS update replaced the single quietness item with a restfulness measure
# (quiet at night, and staff helped the patient rest), so that measure stands in for quietness here.
# R adds what the Python version doesn't report: 95% confidence intervals and variance inflation factors.
#
# Usage: Rscript r/key_drivers.R [path/to/hcahps.csv]
# Default data path is data/hcahps.csv, which analysis.py downloads from the CMS Provider Data Catalog.

args <- commandArgs(trailingOnly = TRUE)
script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
project <- normalizePath(file.path(dirname(script), ".."), winslash = "/")
csv <- if (length(args) >= 1) args[1] else file.path(project, "data", "hcahps.csv")
if (!file.exists(csv)) stop("Data not found. Run analysis.py once to download it, or pass the CSV path.")
out_dir <- file.path(project, "out")
dir.create(out_dir, showWarnings = FALSE)

outcome_id <- "H_RECMND_DY"
drivers <- c(
  "Nurse communication" = "H_COMP_1_A_P",
  "Doctor communication" = "H_COMP_2_A_P",
  "Communication about medicines" = "H_COMP_5_A_P",
  "Discharge information" = "H_COMP_6_Y_P",
  "Cleanliness" = "H_CLEAN_HSP_A_P",
  "Restfulness" = "H_COMP_8_A_P"
)

raw <- read.csv(csv, colClasses = "character", check.names = FALSE)
long <- raw[raw[["HCAHPS Measure ID"]] %in% c(outcome_id, drivers), ]
value <- suppressWarnings(as.numeric(long[["HCAHPS Answer Percent"]]))
surveys <- suppressWarnings(as.numeric(long[["Number of Completed Surveys"]]))

safe_max <- function(v) if (all(is.na(v))) NA_real_ else max(v, na.rm = TRUE)
wide <- tapply(value, list(long[["Facility ID"]], long[["HCAHPS Measure ID"]]), safe_max)
n_surveys <- tapply(surveys, long[["Facility ID"]], safe_max)

fac <- data.frame(recommend = wide[, outcome_id], wide[, drivers], check.names = FALSE)
names(fac) <- c("recommend", names(drivers))
fac$n_surveys <- as.numeric(n_surveys[rownames(fac)])
model_data <- fac[complete.cases(fac[, c("recommend", names(drivers))]), ]

weighted <- function(x, w) {
  ok <- !is.na(x) & !is.na(w)
  sum(x[ok] * w[ok]) / sum(w[ok])
}

# Standardized OLS: every variable scaled to mean 0, sd 1, so coefficients are comparable driver weights.
safe <- make.names(names(drivers))
z <- as.data.frame(scale(model_data[, c("recommend", names(drivers))]))
names(z) <- c("recommend", safe)
fit <- lm(reformulate(safe, "recommend"), data = z)
ci <- confint(fit)[safe, ]

# Variance inflation factor for each driver: how much the other drivers explain it.
vif <- sapply(safe, function(v) {
  r2 <- summary(lm(reformulate(setdiff(safe, v), v), data = z))$r.squared
  1 / (1 - r2)
})

result <- data.frame(
  driver = names(drivers),
  beta = unname(coef(fit)[safe]),
  ci_low = unname(ci[, 1]),
  ci_high = unname(ci[, 2]),
  correlation = sapply(names(drivers), function(n) cor(model_data[[n]], model_data$recommend)),
  top_box = sapply(names(drivers), function(n) weighted(fac[[n]], fac$n_surveys)),
  vif = unname(vif),
  row.names = NULL
)
result <- result[order(-result$beta), ]
r2 <- summary(fit)$r.squared
national <- weighted(fac$recommend, fac$n_surveys)
weakest <- result$driver[which.min(result$top_box)]

write.csv(result, file.path(out_dir, "r_key_drivers.csv"), row.names = FALSE)

png(file.path(out_dir, "r_driver_importance.png"), width = 1400, height = 700, res = 150)
par(mar = c(4.5, 15, 3, 2))
shown <- result[nrow(result):1, ]
centres <- barplot(shown$beta, names.arg = shown$driver, horiz = TRUE, las = 1, col = "#C9A24A", border = NA,
                   xlim = c(min(0, shown$ci_low), max(shown$ci_high) * 1.1),
                   xlab = "Standardized coefficient with 95% interval",
                   main = sprintf("What drives 'would recommend' (2025 HCAHPS, R-squared %.2f)", r2))
arrows(shown$ci_low, centres, shown$ci_high, centres, angle = 90, code = 3, length = 0.04)
abline(v = 0, col = "grey50")
invisible(dev.off())

rows <- sprintf("| %s | %+.2f (%+.2f to %+.2f) | %+.2f | %.1f%% | %.1f |",
                result$driver, result$beta, result$ci_low, result$ci_high, result$correlation, result$top_box,
                result$vif)
report <- c(
  "# Key drivers of recommendation, 2025 CMS HCAHPS release (R)",
  "",
  sprintf("Hospitals in the model: %s of %s. Completed surveys: %s. National 'definitely recommend': %.1f%%.",
          format(nrow(model_data), big.mark = ","), format(nrow(fac), big.mark = ","),
          format(sum(fac$n_surveys, na.rm = TRUE), big.mark = ","), national),
  "",
  sprintf("Standardized regression R-squared: %.2f. Top driver: %s. Lowest top-box score: %s.",
          r2, result$driver[1], weakest),
  "",
  "| Driver | Std. coefficient (95% CI) | Correlation | Avg top-box | VIF |",
  "|---|---|---|---|---|",
  rows,
  "",
  "Restfulness replaces the old single quietness item, which the 2025 HCAHPS update retired.",
  "A VIF above 5 would mean a driver's weight is hard to separate from the others."
)
writeLines(report, file.path(out_dir, "r_key_drivers.md"))

cat(report, sep = "\n")
cat("\nPython check values:\n")
cat(sprintf("%s=%.6f\n", result$driver, result$beta), sep = "")
cat(sprintf("R2=%.6f\n", r2))
