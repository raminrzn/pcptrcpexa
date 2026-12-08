.pc_vars <- c("psa", "age", "race", "prior_negative_biopsy", "dre", "family_history")
.pc_required <- c("psa", "age", "race")
.pc_alias <- c(prior_biopsy = "prior_negative_biopsy", priorbiopsy = "prior_negative_biopsy",
               priobiop = "prior_negative_biopsy", famhistory = "family_history",
               famhist = "family_history", family = "family_history")

#' PCPTRC 2.0 (ModelsCloud entry point)
#' @param ... The input fields as named arguments, or one unnamed list.
#' @param model_input Named list of inputs; see [pcptrc_risk()].
#' @return See [pcptrc_risk()].
#' @export
model_run <- function(..., model_input = NULL) {
  dots <- list(...)
  if (is.null(model_input) && length(dots) == 1L && is.null(names(dots)) && is.list(dots[[1]])) {
    model_input <- dots[[1]]
    dots <- list()
  }
  args <- .pc_normalize(model_input, dots, .pc_vars, .pc_alias)
  if (is.null(args)) stop("No input supplied.", call. = FALSE)
  missing <- setdiff(.pc_required, names(args))
  if (length(missing)) {
    stop("Missing input(s): ", paste(missing, collapse = ", "),
         ". Required: psa (ng/mL, >0 to 50), age (55-90), race (african_american, ",
         "caucasian, hispanic or other). Optional (yes/no/unknown): ",
         "prior_negative_biopsy, dre (abnormal/normal/unknown), family_history.",
         call. = FALSE)
  }
  do.call(pcptrc_risk, args)
}

#' Example PCPTRC 2.0 inputs: the paper's three worked examples
#'
#' Ankerst et al. 2014, Comment section. The paper does not state DRE for the
#' first two; a normal DRE reproduces the published figures.
#' @param n Optional number of rows.
#' @param ... Ignored.
#' @export
get_sample_input <- function(n = NULL, ...) {
  df <- data.frame(psa = c(3.8, 3.8, 0.4), age = c(55, 73, 55),
                   race = c("caucasian", "african_american", "caucasian"),
                   prior_negative_biopsy = c("yes", "no", "no"),
                   dre = c("normal", "normal", "abnormal"),
                   family_history = c("no", "yes", "no"), stringsAsFactors = FALSE)
  if (!is.null(n)) df <- utils::head(df, n)
  df
}

#' Default PCPTRC 2.0 input: the paper's first worked example
#' @param ... Ignored.
#' @export
get_default_input <- function(...) {
  list(psa = 3.8, age = 55, race = "caucasian", prior_negative_biopsy = "yes",
       dre = "normal", family_history = "no")
}
