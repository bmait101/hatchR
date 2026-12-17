#' Predict phenology of fish
#'
#' @description
#' Predict the phenology of fish using the effective value framework.
#'
#' @details
#' Starting at `spawn.date`, daily effective values are summed forward in time
#' until they reach 1. The day on which that happens is the predicted hatch or
#' emergence date. `days_to_develop` counts both `spawn.date` and the
#' development date as days of development.
#'
#' Models that depend on spawn timing (those using the variable `S`, such as
#' model 5 of Beacham and Murray 1990) receive `S` as the day of the year of
#' `spawn.date`.
#'
#' @param data Data frame with one row per day, holding dates and mean daily
#'   temperature. Use [summarize_temp()] first if you have sub-daily data.
#' @param dates Column of dates for the temperature measurements. Must be of
#'   class date or date-time.
#' @param temperature Column of temperature measurements.
#' @param spawn.date Date of spawning, as a `Date` or as a character string in
#'   year-month-day form (e.g., "1990-08-18"). It must be present in `data`.
#' @param model A one-row data.frame with a column named "expression", or a
#'   character string giving the model expression. Can be obtained using
#'   [model_select()] or from your own data with [fit_model()].
#'
#' @return
#' A list with the following elements:
#' * `days_to_develop`: A numeric vector of length 1; number of predicted
#'    days to hatch or emerge, or `NA` if the fish did not develop within the
#'    data.
#' * `dev_period`: A 1x2 data.frame with `start` (`spawn.date`) and `stop`
#'    (the predicted hatch or emergence date, `NA` if the fish did not
#'    develop).
#' * `ef_table`: A tibble with the index, dates, temperature, effective values,
#'    and cumulative sum of the effective values, from `spawn.date` to
#'    development (or to the end of the data if the fish did not develop).
#' * `model_specs`: The model specification that was supplied.
#'
#' @export
#'
#' @examples
#' library(hatchR)
#' # get model parameterization
#' sockeye_hatch_mod <- model_select(
#'   author = "Beacham and Murray 1990",
#'   species = "sockeye",
#'   model_id = 2,
#'   development_type = "hatch"
#' )
#'
#' # predict phenology
#' sockeye_hatch <- predict_phenology(
#'   data = woody_island,
#'   dates = date,
#'   temperature = temp_c,
#'   spawn.date = "1990-08-18",
#'   model = sockeye_hatch_mod
#' )
#' @references
#' Sparks, M.M., Falke, J.A., Quinn, T.A., Adkinson, M.D., Schindler, D.E.,
#' Bartz, K., Young, D., Westley, P.A.H. (2019). Influences of spawning
#' timing, water temperature,and climatic warming on early life history
#' phenology in western Alaska sockeye salmon.
#'   \emph{Canadian Journal of Fisheries and Aquatic Sciences},
#'   \bold{76(1)}, 123--135.
predict_phenology <- function(data, dates, temperature, spawn.date, model) {
  # 1. Validate inputs -------------------------------------------------------
  mod.exp <- get_model_expression(model)
  s.d <- parse_target_date(spawn.date, "spawn.date")

  # one row per day, sorted, with columns: index, day, dates, temperature
  dat <- prep_series(data, {{ dates }}, {{ temperature }})

  start <- which(dat$day == s.d)
  if (length(start) == 0) {
    cli::cli_abort(
      "{.arg spawn.date} {s.d} is not in the data ({min(dat$day)} to {max(dat$day)})."
    )
  }

  # 2. Walk forward from spawn.date ------------------------------------------
  dat_spawn <- dat[start:nrow(dat), ] # spawn.date first, then each later day
  x <- dat_spawn$temperature

  # S (spawn timing) is used only by models that include it, e.g. B&M model 5
  Ef.vals <- eval_ef(mod.exp, x, S = lubridate::yday(s.d))  #  #69
  Ef.cumsum <- cumsum(Ef.vals)  # develops when this reaches 1
  Ef.days <- suppressWarnings(min(which(Ef.cumsum >= 1)))  # Inf if never reached
  developed <- is.finite(Ef.days)

  dat_out <- tibble::tibble(
    index = dat_spawn$index,
    dates = dat_spawn$dates,
    temperature = x,
    ef_vals = Ef.vals,
    ef_cumsum = Ef.cumsum
  )

  # 3. Build result -----------------------------------------------------------
  window <- if (developed) seq_len(Ef.days) else seq_len(nrow(dat_out))
  ef_table <- dat_out[window, ]

  # keep the same class as the input dates (Date or POSIXct)
  dev_period <- data.frame(
    start = dat_spawn$dates[1],
    stop = if (developed) max(ef_table$dates) else dat_spawn$dates[NA_integer_]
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
      "i" = "Missing days add no development, so the predicted date is later than it should be.",
      "i" = "Missing: {shown}",
      "i" = "Fill the gaps first; see {.code vignette(\"Missing_data\", package = \"hatchR\")}."
    ))
  }

  if (length(na_dates) > 0) {
    cli::cli_warn(c(
      "!" = "Missing temperatures during development stopped the calculation.",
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
      "!" = "Fish did not accrue enough effective units to develop.",
      "i" = "Did your fish spawn too close to the end of your data?",
      "i" = "Spawn date {s.d}; data end {max(dat$day)}."
    ))
  }

  result
}
