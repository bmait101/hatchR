#' Visual check of imported temperature data
#'
#' @description
#' The `plot_check_temp` function is used to plot imported data to check
#' temperature values. The function takes a data frame with dates and
#' temperature values, and plots the temperature values over time. The
#' function also allows users to specify the visual thresholds for minimum and maximum temperature
#' values to be plotted.
#'
#' Days with no data, and days with missing temperature values, are marked
#' with red ticks along the bottom of the plot, and the line is broken where
#' at least one full day is missing. Use [check_continuous()] to list those
#' dates.
#'
#' @param data A data.frame, or data frame extension (e.g. a tibble).
#' @param dates Vector of dates for temperature measurements. Must be date or date-time class.
#' @param temperature Vector of temperature values.
#' @param temp_min Threshold for lower range of expected temperature. Default is 0.
#' @param temp_max Threshold for upper range of expected temperature. Default is 25.
#'
#' @return
#' A object of class "gg" and "ggplot" that can be printed to the console
#' or saved as an image.
#'
#' @export
#'
#' @examples
#' library(hatchR)
#' plot_check_temp(
#'   data = crooked_river,
#'   dates = date,
#'   temperature = temp_c
#' )
plot_check_temp <- function(data,
                            dates,
                            temperature,
                            temp_min = 0,
                            temp_max = 25) {
  check_dates <- data |> dplyr::pull({{ dates }})
  if (is.character(check_dates) == TRUE) {
    cli::cli_abort(c(
      "`dates` must be a vector of class {.cls date} or {.cls dttm}, not a {.cls character} vector.",
      "i" = "Use {.fn lubridate::ymd} to convert to {.cls date} or {.cls dttm} vector."
    ))
  }

  # sort so the line is drawn in date order
  data <- dplyr::arrange(data, {{ dates }})
  d <- dplyr::pull(data, {{ dates }})
  temps <- dplyr::pull(data, {{ temperature }})

  # break the line wherever at least one full day is missing
  step <- c(0, as.numeric(difftime(d[-1], d[-length(d)], units = "days")))
  run <- cumsum(!is.na(step) & step > 1)

  # days with no rows, or with missing temperatures, for the red ticks
  gaps <- find_date_gaps(d, temps)
  flag_days <- sort(unique(c(gaps$missing_dates, gaps$na_temperature_dates)))
  flag_x <- if (inherits(d, "POSIXct")) {
    lubridate::force_tz(lubridate::as_datetime(flag_days), lubridate::tz(d))
  } else {
    flag_days
  }

  # plotting parameters
  title <- "Temperature Check"
  label_x <- "Date"
  label_y <- "Temperature"
  col_min <- "dodgerblue"
  col_max <- "red"
  caption <- NULL
  if (length(flag_days) > 0) {
    caption <- paste0(
      "Red ticks: ", length(flag_days), " day", if (length(flag_days) > 1) "s",
      " with missing data (see check_continuous())"
    )
  }

  # plot
  p <- data |>
    ggplot2::ggplot(ggplot2::aes(x = {{ dates }}, y = {{ temperature }})) +
    ggplot2::geom_point(size = 0.5, na.rm = TRUE) +
    ggplot2::geom_line(ggplot2::aes(group = !!run), linewidth = 0.5, na.rm = TRUE) +
    ggplot2::geom_hline(
      yintercept = c(temp_min), linetype = "dashed", color = col_min
    ) +
    ggplot2::geom_hline(
      yintercept = c(temp_max), linetype = "dashed", color = col_max
    ) +
    ggplot2::labs(title = title, x = label_x, y = label_y, caption = caption) +
    ggplot2::theme_classic()

  if (length(flag_days) > 0) {
    p <- p + ggplot2::geom_rug(
      data = data.frame(flag_x = flag_x),
      ggplot2::aes(x = .data$flag_x),
      inherit.aes = FALSE, sides = "b", color = "red"
    )
  }

  return(p)
}
