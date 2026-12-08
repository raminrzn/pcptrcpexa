test_that("the paper's worked examples are reproduced (Ankerst 2014, Comment)", {
  # PSA 3.8, 55-yr-old Caucasian, prior negative biopsy, no family history:
  # low-grade 11%, high-grade 3%. DRE is not stated; normal reproduces it.
  r <- pcptrc_risk(3.8, 55, "caucasian", "yes", "normal", "no")
  expect_equal(round(100 * r$low_grade), 11)
  expect_equal(round(100 * r$high_grade), 3)
  expect_equal(unname(unlist(r$calculator_percent)), c(86, 11, 3))
  # Same PSA, 73-yr-old African American, family history, no prior biopsy:
  # 22% for both. The calculator shows 22/22 (high grade as the remainder);
  # unrounded the figures are 22.45% and 21.49%.
  r <- pcptrc_risk(3.8, 73, "african_american", "no", "normal", "yes")
  expect_equal(r$calculator_percent$low_grade, 22)
  expect_equal(r$calculator_percent$high_grade, 22)
  expect_equal(round(100 * r$low_grade, 2), 22.45)
  expect_equal(round(100 * r$high_grade, 2), 21.49)
  # 55-yr-old Caucasian with a nodule (abnormal DRE), no other risk factors,
  # PSA 0.4: low-grade 8%, high-grade < 1%.
  r <- pcptrc_risk(0.4, 55, "caucasian", "no", "abnormal", "no")
  expect_equal(round(100 * r$low_grade), 8)
  expect_lt(r$high_grade, 0.01)
})

test_that("full-model coefficients match the paper's odds ratios and the code comment", {
  m <- .pc_models$a1b1c1
  # Table 2; term order here is log2(PSA), age, African American, prior
  # biopsy, DRE, family history.
  expect_equal(round(exp(m$no_low[-1]), 2), c(1.29, 1.02, 1.13, 0.63, 0.96, 1.31))
  expect_equal(round(exp(m$no_high[-1]), 2), c(2.02, 1.05, 2.83, 0.81, 1.49, 1.25))
  expect_equal(round(exp(m$no_high[-1] - m$no_low[-1]), 2),
               c(1.57, 1.03, 2.51, 1.27, 1.55, 0.95))
  # Rounded S1 and S2 in the header comment of the authors' riskcalc.R.
  expect_equal(round(m$no_low, 3), c(-3.002, 0.256, 0.016, 0.122, -0.455, -0.039, 0.272))
  expect_equal(round(m$no_high, 3), c(-7.053, 0.705, 0.048, 1.042, -0.214, 0.401, 0.225))
  expect_length(.pc_models, 8)
  for (k in names(.pc_models)) {
    n <- 4 + sum(as.integer(strsplit(gsub("[abc]", "", k), "")[[1]]))
    expect_length(.pc_models[[k]]$no_low, n)
    expect_length(.pc_models[[k]]$no_high, n)
  }
})

test_that("unknown inputs select the model fitted without them", {
  r <- pcptrc_risk(6, 60, "caucasian", "unknown", "not performed or not sure", "do not know")
  expect_equal(r$inputs_used, c("psa", "age", "race"))
  m <- .pc_models$a0b0c0
  x <- c(1, log2(6), 60, 0)
  s1 <- sum(m$no_low * x); s2 <- sum(m$no_high * x)
  expect_equal(r$high_grade, exp(s2) / (1 + exp(s1) + exp(s2)))
  expect_equal(r$low_grade, exp(s1) / (1 + exp(s1) + exp(s2)))
  expect_identical(pcptrc_risk(6, 60, "caucasian", NA, NA, NA), r)
  expect_identical(pcptrc_risk(6, 60, "Caucasian", "Not sure", "Not performed or not sure",
                               "Do not know"), r)
  expect_identical(model_run(psa = 6, age = 60, race = "caucasian"), r)
  # Unknown is not the same as no.
  expect_false(isTRUE(all.equal(pcptrc_risk(6, 60, "caucasian", "no", "normal", "no"), r)))
  # Each pattern uses its own set.
  m <- .pc_models$a1b0c1
  x <- c(1, log2(4), 70, 1, 1, 0)
  s1 <- sum(m$no_low * x); s2 <- sum(m$no_high * x)
  r <- pcptrc_risk(4, 70, "african_american", "yes", "unknown", "no")
  expect_equal(r$no_cancer, 1 / (1 + exp(s1) + exp(s2)))
  expect_equal(r$inputs_used, c("psa", "age", "race", "prior_negative_biopsy", "family_history"))
})

test_that("race: African American versus all others", {
  a <- pcptrc_risk(5, 65, "caucasian", "no", "normal", "no")
  expect_identical(pcptrc_risk(5, 65, "hispanic", "no", "normal", "no"), a)
  expect_identical(pcptrc_risk(5, 65, "Other", "no", "normal", "no"), a)
  b <- pcptrc_risk(5, 65, "African American", "no", "normal", "no")
  expect_gt(b$high_grade, a$high_grade)
})

test_that("probabilities sum to 1 and displayed percentages to 100", {
  pats <- expand.grid(pb = c("yes", "no", NA), dre = c("abnormal", "normal", NA),
                      fh = c("yes", "no", NA), race = c("african_american", "caucasian"),
                      stringsAsFactors = FALSE)
  for (i in seq_len(nrow(pats))) {
    for (psa in c(0.1, 1, 4, 10, 50)) for (age in c(55, 70, 90)) {
      r <- pcptrc_risk(psa, age, pats$race[i], pats$pb[i], pats$dre[i], pats$fh[i])
      expect_equal(r$no_cancer + r$low_grade + r$high_grade, 1, tolerance = 1e-15)
      cp <- unlist(r$calculator_percent)
      expect_equal(sum(cp), 100)
      expect_true(all(cp >= 0))
    }
  }
})

test_that("inputs are checked", {
  expect_error(pcptrc_risk(0, 60, "caucasian"), "psa")
  expect_error(pcptrc_risk(-1, 60, "caucasian"), "psa")
  expect_error(pcptrc_risk(50.1, 60, "caucasian"), "psa")
  expect_error(pcptrc_risk(5, 54.9, "caucasian"), "age")
  expect_error(pcptrc_risk(5, 91, "caucasian"), "age")
  expect_error(pcptrc_risk(5, 60, "asian"), "race")
  expect_error(pcptrc_risk(5, 60, NA), "race")
  expect_error(pcptrc_risk(5, 60, "caucasian", dre = "soft"), "dre")
  expect_error(pcptrc_risk(5, 60, "caucasian", prior_negative_biopsy = "positive"),
               "prior_negative_biopsy")
  expect_error(model_run(psa = 5, age = 60), "race")
  expect_error(model_run(), "No input")
  expect_silent(pcptrc_risk(50, 90, "caucasian"))
  expect_silent(pcptrc_risk(0.01, 55, "caucasian"))
})

test_that("entry points and gateway", {
  d <- get_default_input()
  r <- do.call(pcptrc_risk, d)
  expect_identical(model_run(model_input = d), r)
  expect_identical(model_run(d), r)
  expect_identical(do.call(model_run, d), r)
  expect_identical(prism_model_run(d), r)
  expect_identical(model_run(get_sample_input(1)), r)
  expect_equal(nrow(get_sample_input()), 3)
  g <- jsonlite::fromJSON(gateway(model_input = list(psa = 3.8, age = 55, race = "caucasian",
                                                     prior_negative_biopsy = "yes",
                                                     dre = "normal", family_history = NULL)))
  expect_equal(g$high_grade, pcptrc_risk(3.8, 55, "caucasian", "yes", "normal", NA)$high_grade,
               tolerance = 1e-14)
  expect_false("family_history" %in% g$inputs_used)
  g <- jsonlite::fromJSON(gateway(func = "model_run", psa = 3.8, age = 55, race = "caucasian",
                                  prior_negative_biopsy = "yes", dre = "normal",
                                  family_history = "no", execution_id = "x",
                                  callback_url = "y"))
  expect_equal(g$calculator_percent$low_grade, 11)
  expect_equal(g$no_cancer, r$no_cancer, tolerance = 1e-14)
})

test_that("live calculator values (riskcalc.org/PCPTRC, 7 Dec 2026)", {
  # The site sends DRE "not performed or not sure" as normal and family history
  # "do not know" as no, so those rows are entered here with that substitution.
  # race, age, psa, family history, dre, prior negative biopsy; site high / low / no %
  ui <- list(
    list("caucasian", 55, 3.8, "no", "normal", "yes", c(3, 11, 86)),
    list("african_american", 73, 3.8, "yes", "normal", "no", c(22, 22, 56)),
    list("caucasian", 55, 0.4, "no", "abnormal", "no", c(0, 8, 92)),
    list("hispanic", 67, 6, "yes", "abnormal", "unknown", c(15, 21, 64)),
    list("other", 74, 8, "no", "normal", "yes", c(14, 16, 70)),
    list("caucasian", 70, 9, "no", "abnormal", "no", c(20, 20, 60)),
    list("african_american", 80, 12, "no", "normal", "yes", c(45, 14, 41)),
    list("caucasian", 65, 5, "yes", "normal", "unknown", c(8, 22, 70)),
    list("other", 75, 4.5, "no", "normal", "unknown", c(10, 19, 71)),
    list("african_american", 60, 3, "no", "normal", "unknown", c(9, 16, 75)),
    list("caucasian", 90, 50, "yes", "abnormal", "no", c(74, 14, 12)),
    list("african_american", 55, 0.1, "no", "normal", "yes", c(0, 4, 96)))
  for (u in ui) {
    r <- pcptrc_risk(psa = u[[3]], age = u[[2]], race = u[[1]], prior_negative_biopsy = u[[6]],
                     dre = u[[5]], family_history = u[[4]])$calculator_percent
    expect_identical(as.numeric(c(r$high_grade, r$low_grade, r$no_cancer)), as.numeric(u[[7]]),
                     info = paste(u[1:3], collapse = "/"))
  }
  # The same patients with DRE or family history unknown use the reduced models
  # (authors' risk()), which the website does not reach.
  r <- pcptrc_risk(psa = 12, age = 80, race = "african_american", prior_negative_biopsy = "yes",
                   dre = "unknown", family_history = "unknown")$calculator_percent
  expect_identical(as.numeric(c(r$high_grade, r$low_grade, r$no_cancer)), c(48, 13, 39))
})
