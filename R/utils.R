get_model_expression <- function(model, call = rlang::caller_env()) {
  if (is.null(model)) cli::cli_abort("You must provide a model specification.", call = call)
  if (is.data.frame(model)) {
    if (!"expression" %in% names(model)) {
      cli::cli_abort("Model object must have a column named {.field expression}.", call = call)
    }
    if (nrow(model) != 1) {
      cli::cli_abort("{.arg model} must have exactly 1 row, not {nrow(model)}.", call = call)
    }
    return(model$expression)
  }
  if (is.character(model) && length(model) == 1) {
    return(model)
  }
  cli::cli_abort("{.arg model} must be a one-row data frame or a single string.", call = call)
}

parse_target_date <- function(x, arg, call = rlang::caller_env()) {
  d <- if (inherits(x, c("Date", "POSIXt"))) lubridate::as_date(x) else suppressWarnings(lubridate::ymd(x))
  if (length(d) != 1 || is.na(d)) {
    cli::cli_abort("{.arg {arg}} must be a single date in year-month-day form, e.g. {.val 1990-08-18}.", call = call)
  }
  d
}

prep_series <- function(data, dates, temperature, call = rlang::caller_env()) {
  dat <- tibble::tibble(
    dates = dplyr::pull(data, {{ dates }}),
    temperature = dplyr::pull(data, {{ temperature }})
  )
  if (is.character(dat$dates)) {
    cli::cli_abort(c(
      "`dates` must be a vector of class {.cls date} or {.cls dttm}, not a {.cls character} vector.",
      "i" = "Use {.fn lubridate::ymd} to convert."
    ), call = call)
  }
  dat <- dplyr::arrange(dat, .data$dates)
  day <- lubridate::as_date(dat$dates)
  if (anyDuplicated(day)) {
    cli::cli_abort(c(
      "Data must have one row per day; found repeated dates (e.g. {day[anyDuplicated(day)]}).",
      "i" = "Use {.fn summarize_temp} to get daily means."
    ), call = call)
  }
  dplyr::mutate(dat, index = dplyr::row_number(), day = day, .before = 1)
}

eval_ef <- function(expr_text, x, S = NULL, call = rlang::caller_env()) {
  ef <- parse(text = expr_text)[[1]]
  vars <- list(x = x)
  if (!is.null(S)) vars$S <- S
  unknown <- setdiff(all.vars(ef), names(vars))
  if (length(unknown)) cli::cli_abort("Model expression uses unknown variable{?s}: {.val {unknown}}.", call = call)
  suppressWarnings(eval(ef, vars, baseenv()))
}

# Find problems in a daily (or sub-daily) temperature series.
# Returns a list of Date vectors plus a count of NA dates.
find_date_gaps <- function(dates, temperature = NULL) {
  day <- lubridate::as_date(dates)
  ok <- !is.na(day)
  days <- sort(unique(day[ok]))

  missing_dates <- lubridate::as_date(character())
  if (length(days) > 1) {
    full <- seq(min(days), max(days), by = "day")
    missing_dates <- full[!full %in% days]
  }

  na_temperature_dates <- lubridate::as_date(character())
  if (!is.null(temperature)) {
    na_temperature_dates <- sort(unique(day[ok & is.na(temperature)]))
  }

  list(
    missing_dates = missing_dates,
    duplicated_dates = sort(unique(day[ok][duplicated(day[ok])])),
    na_temperature_dates = na_temperature_dates,
    n_na_dates = sum(!ok)
  )
}
