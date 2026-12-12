## statistics-report-sample.R - every number of the sample statistics report on rectal indomethacin and pancreatitis after ERCP, worked out from the trial's open data
## Use: Rscript statistics-report-sample.R   (or open it in RStudio and press Source; run install.packages("medicaldata") once before)
##
## Data   indo_rct in the R package medicaldata 0.2.0 (MIT licence): the 602 patients of the trial by Elmunzer et al.,
##        N Engl J Med 2012;366:1414-22, doi 10.1056/NEJMoa1111103, free to read at PMC3339271
## From   Scholar Scribe Consulting, https://scholarscribeconsulting.com/statistics-report-sample/
##        You may use and change this script. Apart from the data it needs base R only.

data("indo_rct", package = "medicaldata")
d <- as.data.frame(indo_rct)
yes <- function(x) as.integer(grepl("yes", x))
indo <- d$rx == "1_indomethacin"
y <- yes(d$outcome)
n1 <- sum(indo)
n0 <- sum(!indo)
num <- function(x, digits = 1) { r <- round(x + sign(x) * 1e-9, digits); r[r == 0] <- 0; formatC(r, format = "f", digits = digits) }   # a half rounds up, as in the paper
npc <- function(k, n) sprintf("%d (%s)", k, num(100 * k / n))
z <- qnorm(0.975)

## Table 1. Baseline characteristics --------------------------------------------------------------------------------
std_mean <- function(x) (mean(x[indo]) - mean(x[!indo])) / sqrt((var(x[indo]) + var(x[!indo])) / 2)
std_prop <- function(a, b) (a - b) / sqrt((a * (1 - a) + b * (1 - b)) / 2)
row1 <- function(label, x) { a <- sum(x[indo]); b <- sum(x[!indo])
  data.frame(characteristic = label, indomethacin = npc(a, n1), placebo = npc(b, n0), std_diff = num(std_prop(a / n1, b / n0), 2)) }
mean_sd <- function(x) sprintf("%s (%s)", num(mean(x)), num(sd(x)))

table1 <- rbind(
  data.frame(characteristic = "Age, years, mean (SD)", indomethacin = mean_sd(d$age[indo]), placebo = mean_sd(d$age[!indo]), std_diff = num(std_mean(d$age), 2)),
  row1("Female sex", as.integer(d$gender == "1_female")),
  row1("Dysfunction suspected: none", as.integer(d$type == "0_no SOD")),
  row1("Dysfunction suspected: type 1", as.integer(d$type == "1_type 1")),
  row1("Dysfunction suspected: type 2", as.integer(d$type == "2_type 2")),
  row1("Dysfunction suspected: type 3", as.integer(d$type == "3_type 3")),
  row1("Sphincter of Oddi manometry", yes(d$sodsom)),
  row1("Previous pancreatitis after ERCP", yes(d$pep)),
  row1("Recurrent pancreatitis", yes(d$recpanc)),
  row1("Difficult cannulation", yes(d$difcan)),
  row1("Precut sphincterotomy", yes(d$precut)),
  row1("Pancreatic sphincterotomy", yes(d$psphinc)),
  row1("Pancreatic acinarization", yes(d$acinar)),
  row1("Biliary sphincterotomy", yes(d$bsphinc)),
  row1("Ampullectomy", yes(d$amp)),
  row1("Pancreatic stent placed", yes(d$pdstent)),
  row1("Trainee took part", yes(d$train)))
cat("\nTable 1. Baseline characteristics, n (%) unless stated; n =", n1, "and", n0, "\n")
print(table1, row.names = FALSE, right = FALSE)

## Table 2 and Figure 1. Pancreatitis after ERCP --------------------------------------------------------------------
wilson <- function(k, n) { p <- k / n; m <- (p + z^2 / (2 * n)) / (1 + z^2 / n)
  h <- z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2)) / (1 + z^2 / n); c(m - h, m + h) }
compare <- function(use = rep(TRUE, nrow(d))) {
  a <- sum(y[use & indo]); na <- sum(use & indo); b <- sum(y[use & !indo]); nb <- sum(use & !indo)
  p1 <- a / na; p0 <- b / nb; w1 <- wilson(a, na); w0 <- wilson(b, nb); rd <- p1 - p0; rr <- p1 / p0
  se <- sqrt(1 / a - 1 / na + 1 / b - 1 / nb)
  list(a = a, na = na, b = b, nb = nb, p1 = p1, p0 = p0, w1 = w1, w0 = w0, rd = rd,
       rd_ci = c(rd - sqrt((p1 - w1[1])^2 + (w0[2] - p0)^2), rd + sqrt((w1[2] - p1)^2 + (p0 - w0[1])^2)),
       rr = rr, rr_ci = rr * exp(c(-1, 1) * z * se), p = fisher.test(matrix(c(a, na - a, b, nb - b), 2))$p.value) }
m <- compare()
cat("\nTable 2. Pancreatitis after ERCP\n")
cat("  Patients, n (%):", npc(m$a, n1), "with indomethacin,", npc(m$b, n0), "with placebo\n")
cat("  Risk difference, percentage points (95% CI):", sprintf("%s (%s to %s)", num(100 * m$rd), num(100 * m$rd_ci[1]), num(100 * m$rd_ci[2])), "\n")
cat("  Risk ratio (95% CI):", sprintf("%s (%s to %s)", num(m$rr, 2), num(m$rr_ci[1], 2), num(m$rr_ci[2], 2)), "\n")
cat("  P value, Fisher's exact test:", num(m$p, 3), "\n")
cat("  Number needed to treat:", num(1 / abs(m$rd), 0), "| relative risk reduction, %:", num(100 * (1 - m$rr), 0), "\n")
cat("\nFigure 1. Percentage (95% CI): indomethacin", sprintf("%s (%s to %s)", num(100 * m$p1), num(100 * m$w1[1]), num(100 * m$w1[2])),
    "| placebo", sprintf("%s (%s to %s)", num(100 * m$p0), num(100 * m$w0[1]), num(100 * m$w0[2])), "\n")

## Table 3. Logistic regression -------------------------------------------------------------------------------------
x <- data.frame(y, indomethacin = as.integer(indo), age_10_years = d$age / 10, female = as.integer(d$gender == "1_female"),
                dysfunction_suspected = yes(d$sod), previous_pancreatitis = yes(d$pep), difficult_cannulation = yes(d$difcan),
                pancreatic_sphincterotomy = yes(d$psphinc))
fit <- summary(glm(y ~ ., binomial, x))$coefficients[-1, ]
cat("\nTable 3. Adjusted odds of pancreatitis after ERCP\n")
print(data.frame(factor = rownames(fit), odds_ratio = num(exp(fit[, 1]), 2), from = num(exp(fit[, 1] - z * fit[, 2]), 2),
                 to = num(exp(fit[, 1] + z * fit[, 2]), 2), p = ifelse(fit[, 4] < 0.001, "<0.001", num(fit[, 4], 3))), row.names = FALSE, right = FALSE)

## Figure 2. Subgroups ----------------------------------------------------------------------------------------------
groups <- list("pancreatic stent" = yes(d$pdstent), "dysfunction suspected" = yes(d$sod), "women" = as.integer(d$gender == "1_female"), "previous pancreatitis" = yes(d$pep))
cat("\nFigure 2. Risk ratio in subgroups (95% CI), and the P value for interaction\n")
for (g in names(groups)) { v <- groups[[g]]
  p_int <- anova(glm(y ~ indo + v, binomial), glm(y ~ indo * v, binomial), test = "Chisq")[2, 5]
  for (k in 0:1) { s <- compare(v == k)
    cat(sprintf("  %-24s %-4s %s, %s | %s (%s to %s) | P %s\n", g, c("no", "yes")[k + 1], npc(s$a, s$na), npc(s$b, s$nb), num(s$rr, 2), num(s$rr_ci[1], 2), num(s$rr_ci[2], 2), num(s$p, 3))) }
  cat(sprintf("  %-24s interaction P %s\n", g, num(p_int, 2))) }

## The other lines of Table 4 ---------------------------------------------------------------------------------------
cat("\nP value in the three subgroups the paper prints: with a stent", num(compare(yes(d$pdstent) == 1)$p, 2), "| without", num(compare(yes(d$pdstent) == 0)$p, 3),
    "| dysfunction not suspected", num(compare(yes(d$sod) == 0)$p, 2), "\n")
cat("Dysfunction suspected, any type:", npc(sum(yes(d$sod)[indo]), n1), "|", npc(sum(yes(d$sod)[!indo]), n0), "\n")
p_risk <- anova(glm(y ~ indo + d$risk, binomial), glm(y ~ indo * d$risk, binomial), test = "Chisq")[2, 5]
cat("Effect across the risk score, interaction P:", num(p_risk, 2), "\n")
## The package's help page calls code 2 a bleed. Code 1 gives the counts the paper prints (4 and 7), so code 1 is used.
b1 <- sum(d$bleed[indo] == 1, na.rm = TRUE)
b0 <- sum(d$bleed[!indo] == 1, na.rm = TRUE)
cat("Bleeding, patients:", b1, "and", b0, "| P:", num(fisher.test(matrix(c(b1, n1 - b1, b0, n0 - b0), 2))$p.value, 2), "\n")
