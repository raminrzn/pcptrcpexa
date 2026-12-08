# PCPTRC 2.0 multinomial logistic coefficients, transcribed by
# data-raw/extract_coefficients.py from the authors' R function `risk()`
# (ClevelandClinicQHS/riskcalc-website, commit
# eab09c0b9730a72ed34d9de708864a39768ce336). PolyForm Noncommercial 1.0.0.
# PCPTRC/riskcalc_20180105.r, the file the web calculator loads, SHA-256
# 0afb600a3668c6d02a09188add0c78fc73d22fca8d55d8871c2ad7f1af1e1dd2;
# PCPTRC/riskcalc.R holds the same eight sets, SHA-256
# 8d27e65b4aa0b3757267831e4d3afe9ffc3598bf472aec2daa12046afbc28df0.
#
# Each model was fitted for one pattern of known optional inputs (a = prior
# negative biopsy, b = DRE, c = family history known). Terms, in order:
# intercept, log2(PSA), age, African American race, then the known optional
# inputs in the order prior biopsy, DRE, family history.
.pc_models <- list(
  # PSA, age, race, priorbiopsy, DRE, familyhistory
  a1b1c1 = list(
    no_low = c(-3.00215469, 0.25613390, 0.01643637, 0.12172599, -0.45533257, -0.03864628, 0.27197219),
    no_high = c(-7.05304534, 0.70489441, 0.04753804, 1.04174529, -0.21409933, 0.40068434, 0.22467348)),
  # PSA, age, race, priorbiopsy, DRE
  a1b1c0 = list(
    no_low = c(-2.89648245, 0.25904098, 0.01559192, 0.11996693, -0.45444000, -0.03729244),
    no_high = c(-6.96119633, 0.70674359, 0.04676393, 1.03937720, -0.21100921, 0.40319606)),
  # PSA, age, race, priorbiopsy, familyhistory
  a1b0c1 = list(
    no_low = c(-3.01529063, 0.25578861, 0.01654912, 0.12327661, -0.45825158, 0.27183869),
    no_high = c(-6.94522156, 0.70637260, 0.04697087, 1.02065099, -0.18320006, 0.23044734)),
  # PSA, age, race, priorbiopsy
  a1b0c0 = list(
    no_low = c(-2.90917471, 0.25872451, 0.01570165, 0.12141077, -0.45729181),
    no_high = c(-6.85264083, 0.70797314, 0.04621214, 1.01887797, -0.17972927)),
  # PSA, age, race, DRE, familyhistory
  a0b1c1 = list(
    no_low = c(-2.90933651, 0.23803667, 0.01447269, 0.11443251, -0.06592322, 0.27128248),
    no_high = c(-6.99449483, 0.69530025, 0.04637911, 1.03847001, 0.38651649, 0.22287791)),
  # PSA, age, race, DRE
  a0b1c0 = list(
    no_low = c(-2.80429793, 0.24127801, 0.01363705, 0.11165777, -0.06487585),
    no_high = c(-6.90681925, 0.69720305, 0.04566552, 1.03622425, 0.38925765)),
  # PSA, age, race, familyhistory
  a0b0c1 = list(
    no_low = c(-2.92983751, 0.23714373, 0.01463232, 0.11765430, 0.27095959),
    no_high = c(-6.90439295, 0.69799874, 0.04608130, 1.01787561, 0.22913998)),
  # PSA, age, race
  a0b0c0 = list(
    no_low = c(-2.81814489, 0.24044370, 0.01370219, 0.12000825),
    no_high = c(-6.84249970, 0.70043815, 0.04574460, 1.01699029))
)
