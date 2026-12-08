# pcptrcpexa

The **Prostate Cancer Prevention Trial Risk Calculator 2.0 (PCPTRC 2.0)**,
core model. It gives the probabilities of no cancer, low-grade cancer
(Gleason grade < 7) and high-grade cancer (Gleason grade ≥ 7) if a prostate
biopsy were performed. It is meant for men aged 55 or older with no previous
diagnosis of prostate cancer.

Ankerst DP, et al. Prostate Cancer Prevention Trial risk calculator 2.0 for
the prediction of low- vs high-grade prostate cancer. *Urology.*
2014;83(6):1362–1367.
[doi:10.1016/j.urology.2014.02.035](https://doi.org/10.1016/j.urology.2014.02.035)

This is the core 2.0 model only. The calculator's extensions (percent free
PSA, PCA3, T2:ERG, detailed family history, SNPs) are not included. It is not
the original 2006 PCPTRC or the PBCG calculator.

## Model

The model is a multinomial logistic regression. Its predictors are:

- log2(PSA);
- age;
- African American race;
- prior negative biopsy, abnormal DRE and first-degree family history.

The coefficients are from the authors' R function `risk()` in the
riskcalc.org source:
[ClevelandClinicQHS/riskcalc-website](https://github.com/ClevelandClinicQHS/riskcalc-website),
commit `eab09c0` (27 October 2026). The web calculator loads
`PCPTRC/riskcalc_20180105.r`; `PCPTRC/riskcalc.R` has the same core
coefficients. A script extracts them unchanged (`data-raw/`). The full model
matches the paper's odds ratios (Table 2).

Prior biopsy, DRE and family history may be unknown. As in the authors'
`risk()`, the model then uses one of eight **separately fitted models**
without the unknown inputs; it does not just drop terms from the full model.

**The riskcalc.org web form differs here.** Its `server.R` sends DRE "Not
performed or not sure" as normal and family history "Do not know" as no. Only
prior biopsy "Not sure" reaches a separate model on the website. For an
unknown DRE or family history, the website therefore shows the result for a
normal DRE or no family history, and this package does not.

## Inputs

| Field | Meaning |
|---|---|
| `psa` | PSA, ng/mL, greater than 0 and at most 50 |
| `age` | years, 55–90 |
| `race` | `african_american`, `caucasian`, `hispanic` or `other` (required) |
| `prior_negative_biopsy` | one or more prior biopsies, all negative: yes/no (never had one)/unknown |
| `dre` | digital rectal exam: abnormal/normal/unknown (not performed or not sure) |
| `family_history` | father, brother or son with prostate cancer: yes/no/unknown |

The ranges are the calculator's (`server.R`). The model uses African American
versus all other races.

## Outputs

- **`no_cancer`, `low_grade`, `high_grade`, `any_cancer`:** the model's
  unrounded probabilities.
- **`calculator_percent`:** the figures as the calculator rounds them. No
  cancer and low grade are rounded to whole percentages, and high grade is the
  remainder to 100. The rounded high-grade figure can therefore differ from
  the rounded model value by 1 point.
- **`inputs_used`:** the inputs in the model that was used.

## Validation

- **The paper's three worked examples** (Comment section) reproduce, with a
  normal DRE where the paper does not state it: 11% and 3%; 22% and 22% (the
  calculator's figures; unrounded 22.45% and 21.49%); 8% and under 1%.
- **The full model's coefficients** give the paper's Table 2 odds ratios to
  two decimals, for all three comparisons.
- **The live calculator** (riskcalc.org/PCPTRC, 7 December 2026) showed the
  expected figures in 12 of 12 cases. They cover all four race groups, ages
  55 and 90, PSA 0.1 to 50, and every unknown-input option. Six of them had
  an unknown DRE or family history. For those the site showed the figures
  for a normal DRE or no family history, which confirms how the website
  handles them; this package uses the reduced models instead (above). The
  site rejects age under 55 and PSA outside 0–50, and gives an R error at
  age 91.

## Limitations

- The model was fitted on 6,664 biopsies from the placebo arm of the PCPT,
  mostly 6-core biopsies, in men with PSA ≤ 10 ng/mL. The calculator accepts
  PSA up to 50.
- Most men in the trial were white; the calculator says results may differ in
  other groups.
- PSA and DRE results should be less than 1 year old.
- It does not use MRI findings. The calculator itself points to the newer
  PBCG calculator.

## Licence

The coefficients and model code are from riskcalc-website, under the PolyForm
Noncommercial License 1.0.0 (Cleveland Clinic Quantitative Health Sciences).
This package is distributed under the same terms; see `LICENSE`. Its terms of
use say the software is for research, educational and noncommercial purposes
and not for direct clinical use unless separately validated and authorised.
The calculator's pages carry the notice "Copyright © 2006 - 2018 UT Health
San Antonio".
