#' PCPTRC 2.0 prostate biopsy risk
#'
#' Probabilities of no cancer, low-grade cancer (Gleason grade < 7) and
#' high-grade cancer (Gleason grade >= 7) if a prostate biopsy were performed,
#' from the Prostate Cancer Prevention Trial Risk Calculator 2.0 core model
#' (Ankerst et al., Urology 2014), a multinomial logistic regression. For men
#' aged 55 or older with no previous diagnosis of prostate cancer.
#'
#' Prior biopsy, DRE and family history may be unknown: as in the authors'
#' `risk()` function, a separately fitted model without the unknown inputs is
#' then used (not the full model with terms dropped). The riskcalc.org web form
#' differs for two of them: it sends DRE "Not performed or not sure" as normal
#' and family history "Do not know" as no; see the README.
#'
#' @param psa PSA, ng/mL (greater than 0, at most 50).
#' @param age Age, years (55 to 90).
#' @param race "african_american", "caucasian", "hispanic" or "other". The
#'   model uses African American versus all others.
#' @param prior_negative_biopsy One or more prior biopsies, all negative:
#'   yes/no ("no" = never had a prior biopsy), or `NA`/"unknown".
#' @param dre Digital rectal examination: "abnormal", "normal", or
#'   `NA`/"unknown" (not performed or not sure).
#' @param family_history Prostate cancer in a father, brother or son: yes/no,
#'   or `NA`/"unknown".
#' @return A list: `no_cancer`, `low_grade`, `high_grade` and `any_cancer`
#'   (probabilities, 0-1); `calculator_percent`, the percentages as the
#'   authors' calculator rounds them; and `inputs_used`.
#' @export
pcptrc_risk <- function(psa, age, race, prior_negative_biopsy = NA, dre = NA,
                        family_history = NA) {
  psa <- .pc_psa(psa)
  age <- .pc_num(age, "age", 55, 90)
  aa <- .pc_race(race)
  pb <- .pc_optional(prior_negative_biopsy, "prior_negative_biopsy",
                     yes = c("yes", "1", "true", "prior negative biopsy"),
                     no = c("no", "0", "false", "never had a prior biopsy", "never"))
  dr <- .pc_optional(dre, "dre", yes = c("abnormal", "yes", "1", "true"),
                     no = c("normal", "no", "0", "false"))
  fh <- .pc_optional(family_history, "family_history")

  known <- c(prior_negative_biopsy = !is.na(pb), dre = !is.na(dr),
             family_history = !is.na(fh))
  x <- c(1, log(psa, 2), age, aa, c(pb, dr, fh)[known])
  m <- .pc_models[[sprintf("a%db%dc%d", known[[1]], known[[2]], known[[3]])]]
  s1 <- sum(m$no_low * x)
  s2 <- sum(m$no_high * x)
  denom <- 1 + exp(s1) + exp(s2)
  p <- c(no_cancer = 1 / denom, low_grade = exp(s1) / denom, high_grade = exp(s2) / denom)

  # The calculator rounds no-cancer and low-grade to whole percentages and
  # shows high-grade as the remainder to 100.
  shown_no <- round(100 * p[["no_cancer"]])
  shown_low <- round(100 * p[["low_grade"]])
  list(no_cancer = p[["no_cancer"]], low_grade = p[["low_grade"]],
       high_grade = p[["high_grade"]], any_cancer = 1 - p[["no_cancer"]],
       calculator_percent = list(no_cancer = shown_no, low_grade = shown_low,
                                 high_grade = 100 - shown_no - shown_low),
       inputs_used = c("psa", "age", "race", names(known)[known]))
}

.pc_key <- function(x) gsub("[_ ]+", " ", tolower(trimws(as.character(x))))

.pc_race <- function(x) {
  if (is.null(x) || length(x) != 1L || is.na(x)) {
    stop("`race` is required: african_american, caucasian, hispanic or other.",
         call. = FALSE)
  }
  key <- .pc_key(x)
  if (key %in% c("african american", "black", "aa")) return(1L)
  if (key %in% c("caucasian", "white", "hispanic", "other")) return(0L)
  stop("Unrecognised `race`: \"", x, "\". Use african_american, caucasian, ",
       "hispanic or other.", call. = FALSE)
}

# yes/no, or NA for unknown.
.pc_optional <- function(x, field, yes = c("yes", "1", "true"), no = c("no", "0", "false")) {
  if (is.null(x) || (length(x) == 1L && is.na(x))) return(NA_integer_)
  if (length(x) != 1L) stop("`", field, "` must be a single value.", call. = FALSE)
  key <- .pc_key(x)
  if (key %in% yes) return(1L)
  if (key %in% no) return(0L)
  if (key %in% c("unknown", "", "na", "not sure", "dont know", "don't know",
                 "do not know", "not performed", "not performed or not sure")) {
    return(NA_integer_)
  }
  stop("Unrecognised `", field, "`: \"", x, "\". Use ", yes[1], ", ", no[1],
       " or unknown.", call. = FALSE)
}

.pc_num <- function(x, field, lo, hi) {
  if (is.character(x)) x <- suppressWarnings(as.numeric(x))
  if (!is.numeric(x) || length(x) != 1L || is.na(x) || x < lo || x > hi) {
    stop("`", field, "` must be a number between ", lo, " and ", hi, ".",
         call. = FALSE)
  }
  x
}

# The calculator accepts 0 < PSA <= 50 ng/mL.
.pc_psa <- function(x) {
  if (is.character(x)) x <- suppressWarnings(as.numeric(x))
  if (!is.numeric(x) || length(x) != 1L || is.na(x) || x <= 0 || x > 50) {
    stop("`psa` must be a number greater than 0 and at most 50 (ng/mL).",
         call. = FALSE)
  }
  x
}
