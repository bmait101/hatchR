#' Predict spawning of fish
#'
#' @description
#' Predict the spawning date of fish by walking the effective value framework
#' backwards from a known development date (hatch or emergence).
#'
#' @details
#' Starting at `develop.date`, daily effective values are summed backwards in
#' time until they reach 1. The day on which that happens is the predicted
#' spawn date. `days_to_develop` counts both the spawn date and
#' `develop.date` as days of development.
#'
#' Models that depend on spawn timing (those using the variable `S`, such as
#' model 5 of Beacham and Murray 1990) cannot be used, because spawn timing is
#' the unknown being estimated.
#'
#' @param data Data frame with one row per day, holding dates and mean daily
#'   temperature. Use [summarize_temp()] first if you have sub-daily data.
#' @param dates Column of dates for the temperature measurements. Must be of
#'   class date or date-time.
#' @param temperature Column of temperature measurements.
#' @param develop.date Date of development (hatch or emergence), as a `Date`
#'   or as a character string in year-month-day form (e.g., "2015-03-21"). It
#'   must be present in `data`.
#' @param model A one-row data.frame with a column named "expression", or a
#'   character string giving the model expression. Can be obtained using
#'   [model_select()] or from your own data with [fit_model()].
#'
#' @return
#' A list with the following elements:
#' * `days_to_develop`: A numeric vector of length 1; number of days between
#'    the predicted spawn date and `develop.date`, or `NA` if there is not
#'    enough data before `develop.date`.
#' * `dev_period`: A 1x2 data.frame with `start` (the predicted spawn date,
#'    `NA` if it could not be predicted) and `stop` (`develop.date`).
#' * `ef_table`: A tibble with the index, dates, temperature, effective values,
#'    and the remaining effective value (1 minus the backwards cumulative sum),
#'    in descending date order from `develop.date` backward.
#' * `model_specs`: The model specification that was supplied.
#'
#' @export
#'
#' @examples
#' library(hatchR)
#' # get emergence mod for bull trout
#' bull_trout_emerge_mod <- model_select(author = "Austin et al. 2019",
#'                                       species = "bull trout",
#'                                       model_id = "MM",
#'                                       development_type = "emerge"
#' )
#'
#' # predict spawn date using emergence date
#' predict_spawn(data = crooked_river,
#'               dates = date,
#'               temperature = temp_c,
#'               develop.date = "2015-03-21",
#'               model = bull_trout_emerge_mod
#' )
#' @references
#' Sparks, M.M., Falke, J.A., Quinn, T.A., Adkinson, M.D.,
#' Schindler, D.E. (2019). Influences of spawning timing, water temperature,
#' and climatic warming on early life history phenology in western
#' Alaska sockeye salmon.
#'   \emph{Canadian Journal of Fisheries and Aquatic Sciences},
#'   \bold{76(1)}, 123--135.


predict_spawn <- function(data, dates, temperature, develop.date, model) {
  # 1. Validate inputs -------------------------------------------------------
 mod.exp <- get_model_expression(model)
 if ("S" %in% all.vars(parse(text = mod.exp)[[1]])) {
   cli::cli_abort(c(
     "This model depends on spawn timing (`S`), so it can't be used to back-calculate spawning.",
     "i" = "Choose a model without `S`, e.g. Beacham and Murray 1990 model 2 or 4."
   ))
 }
 d.d <- parse_target_date(develop.date, "develop.date")

 # one row per day, sorted, with columns: index, day, dates, temperature
 dat <- prep_series(data, {{ dates }}, {{ temperature }})

 end <- which(dat$day == d.d)
 if (length(end) == 0) {
   cli::cli_abort(
     "{.arg develop.date} {d.d} is not in the data ({min(dat$day)} to {max(dat$day)})."
   )
 }

 # 2. Walk backwards from develop.date --------------------------------------
 dat_develop <- dat[end:1, ] # develop.date first, then each earlier day
 x <- dat_develop$temperature

 Ef.vals <- eval_ef(mod.exp, x)
 Ef.cumsum <- 1 - cumsum(Ef.vals) # remaining effective value; spawn when <= 0
 Ef.days <- suppressWarnings(min(which(Ef.cumsum <= 0))) # Inf if never reached
 developed <- is.finite(Ef.days)

 dat_out <- tibble::tibble(
   index = dat_develop$index,
   dates = dat_develop$dates,
   temperature = x,
   ef_vals = Ef.vals,
   ef_cumsum = Ef.cumsum
 )

 # 3. Build result -----------------------------------------------------------
 window <- if (developed) seq_len(Ef.days) else seq_len(nrow(dat_out))
 ef_table <- dat_out[window, ]

 dev_period <- data.frame(
   start = if (developed) min(ef_table$dates) else dat_develop$dates[NA_integer_],
   stop = dat_develop$dates[1]
 )

 result <- list(
   days_to_develop = if (developed) Ef.days else NA_real_,
   dev_period = dev_period,
   ef_table = ef_table,
   model_specs = model
 )

 # 4. Warnings and messages --------------------------------------------------
 na_dates <- ef_table$dates[is.na(ef_table$temperature)]
 nan_dates <- ef_table$dates[is.nan(ef_table$ef_vals) & !is.na(ef_table$temperature)]
 skipped <- find_date_gaps(ef_table$dates)$missing_dates

 if (length(skipped) > 0) {
   shown <- cli::cli_vec(as.character(skipped), list("vec-trunc" = 10))
   cli::cli_warn(c(
     "!" = "{length(skipped)} day{?s} {?is/are} missing from the data during development.",
     "i" = "Missing days add no development, so the predicted spawn date is earlier than it should be.",
     "i" = "Missing: {shown}",
     "i" = "Fill the gaps first; see {.code vignette(\"Missing_data\", package = \"hatchR\")}."
   ))
 }

 if (length(na_dates) > 0) {
   cli::cli_warn(c(
     "!" = "Missing temperatures before {.arg develop.date} stopped the backwards calculation.",
     "i" = "Date(s): {as.character(na_dates)}"
   ))
 }
 if (length(nan_dates) > 0) {
   cli::cli_warn(c(
     "!" = "Temperatures outside the model's valid range gave NaN effective values.",
     "i" = "Date(s): {as.character(nan_dates)}"
   ))
 }
 if (!developed && length(na_dates) == 0 && length(nan_dates) == 0) {
   cli::cli_inform(c(
     "!" = "Not enough data before {.arg develop.date} to back-calculate spawning.",
     "i" = "Develop date {d.d}; data start {min(dat$day)}."
   ))
 }

 result
}
