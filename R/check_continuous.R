#' Check that temperature data are continuous and complete
#'
#' @description
#' Checks a daily temperature series for the problems that stop
#' [predict_phenology()] and [predict_spawn()] from working: missing days,
#' repeated days (more than one row per day), missing dates and, if
#' `temperature` is given, missing temperature values. The data do not need
#' to be sorted.
#'
#' @param data A data.frame, or data frame extension (e.g. a tibble).
#' @param dates Column representing the date of the temperature measurements.
#'   Must be of class date or date-time.
#' @param temperature Optional column of temperature values. If supplied,
#'   days with missing (`NA`) temperatures are also reported.
#'
#' @return
#' Called mainly for its messages: a warning for each kind of problem found,
#' listing the affected dates, or a message that no problems were found.
#' Invisibly returns a list with elements `missing_dates`, `duplicated_dates`
#' and `na_temperature_dates` (each a `Date` vector, empty if there are no
#' problems of that kind) and `n_na_dates` (the number of rows with a missing
#' date).
#'
#' @seealso [plot_check_temp()] to see gaps on a plot, and
#'   `vignette("Missing_data", package = "hatchR")` for ways to handle them.
#'
#' @export
#'
#' @examples
#' library(hatchR)
#' check_continuous(crooked_river, date)
#'
#' # remove two days to see the warning
#' gaps <- check_continuous(crooked_river[-c(5, 6), ], date, temp_c)
#' gaps$missing_dates
check_continuous <- function(data, dates, temperature = NULL) {
  check_dates <- data |> dplyr::pull({{ dates }})
  if (is.character(check_dates)) {
    cli::cli_abort(c(
      "`dates` must be a vector of class {.cls date} or {.cls dttm}, not a {.cls character} vector.",
      "i" = "Use {.fn lubridate::ymd} to convert to {.cls date} or {.cls dttm} vector."
    ))
  }

  temps <- NULL
  if (!rlang::quo_is_null(rlang::enquo(temperature))) {
    temps <- data |> dplyr::pull({{ temperature }})
  }

  gaps <- find_date_gaps(check_dates, temps)
  show <- function(x) cli::cli_vec(as.character(x), list("vec-trunc" = 10))

  if (length(gaps$missing_dates) > 0) {
    missing <- show(gaps$missing_dates)
    cli::cli_warn(c(
      "!" = "Data not continuous: {length(gaps$missing_dates)} missing day{?s}.",
      "i" = "Missing: {missing}"
    ))
  }
  if (length(gaps$duplicated_dates) > 0) {
    dups <- show(gaps$duplicated_dates)
    cli::cli_warn(c(
      "!" = "{length(gaps$duplicated_dates)} day{?s} {?has/have} more than one row.",
      "i" = "Repeated: {dups}",
      "i" = "Use {.fn summarize_temp} to get one mean temperature per day."
    ))
  }
  if (length(gaps$na_temperature_dates) > 0) {
    nas <- show(gaps$na_temperature_dates)
    cli::cli_warn(c(
      "!" = "{length(gaps$na_temperature_dates)} day{?s} {?has/have} missing temperature values.",
      "i" = "Date{?s}: {nas}"
    ))
  }
  if (gaps$n_na_dates > 0) {
    cli::cli_warn("{gaps$n_na_dates} row{?s} {?has a/have} missing date{?s}.")
  }

  all_clear <- length(gaps$missing_dates) == 0 && length(gaps$duplicated_dates) == 0 &&
    length(gaps$na_temperature_dates) == 0 && gaps$n_na_dates == 0
  if (all_clear) {
    cli::cli_inform(c("i" = "No breaks were found. All clear!"))
  }

  invisible(gaps)
}
