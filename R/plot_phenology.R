#' Visualize fish phenology
#'
#' @description
#' The function takes the output from `predict_phenology()` and creates a
#' basic ggplot2 plot object to visualize the predicted phenology.
#'
#' @details
#' When displayed, scaled daily effective temperature (EF) values plot to the
#' primary y-axis. Cumulative EF values plot to the secondary y-axis.
#'
#'
#' @param plot A list containing the output from `predict_phenology()`
#' @param style The style of the plot. A vector with possible values "all",
#'  "ef_cumsum", "ef_daily". The default is "all".
#' @param labels Logical. If TRUE (default), labels are added to the plot.
#'
#' @return
#' A object of class "gg" and "ggplot".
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
#' # predict phenology
#' sockeye_hatch <- predict_phenology(
#'   data = woody_island,
#'   dates = date,
#'   temperature = temp_c,
#'   spawn.date = "1990-08-18",
#'   model = sockeye_hatch_mod
#' )
#' plot_phenology(sockeye_hatch)
#' plot_phenology(sockeye_hatch, style = "ef_cumsum")
#' plot_phenology(sockeye_hatch, style = "ef_daily")
#' plot_phenology(sockeye_hatch, labels = FALSE)
plot_phenology <- function(plot, style = "all", labels = TRUE) {
  dat <- plot
  x_lab <- "Date"
  y_lab <- "Mean daily temperature"
  cols <- c("#0072B2", "#E69F00", "#009E73")
  size.pts <- 1.0
  size.line <- 0.75

  lab <- if (labels) {
    ggplot2::labs(
      x = "Date",
      y = "Mean daily temperature",
      color = NULL,
      title = paste(dat$days_to_develop, "days to develop"),
      subtitle = paste0("Spawned: ", dat$dev_period$start, "; developed: ", dat$dev_period$stop)
    )
  } else {
    ggplot2::labs(x = "Date", y = "Mean daily temperature", color = NULL)
  }

  style <- match.arg(style, c("all", "ef_cumsum", "ef_daily")) # also fixes the "object 'p' not found" error
  et <- dat$ef_table
  sc <- max(et$temperature, na.rm = TRUE)
  series <- list(
    Temperature = et$temperature,
    `Cumulative EF value` = et$ef_cumsum * sc,
    `Daily EF value (x100)` = et$ef_vals * 100
  )
  keep <- switch(style,
    all = 1:3,
    ef_cumsum = 1:2,
    ef_daily = c(1, 3)
  )
  long <- dplyr::bind_rows(lapply(names(series)[keep], \(n)
  tibble::tibble(dates = et$dates, value = series[[n]], series = n)))
  long$series <- factor(long$series, levels = names(series)[keep])

  p <- ggplot2::ggplot(long, ggplot2::aes(.data$dates, .data$value, color = .data$series)) +
    ggplot2::geom_line(linewidth = 0.75) +
    ggplot2::geom_point(size = 1) +
    ggplot2::scale_color_manual(values = stats::setNames(cols[keep], names(series)[keep])) +
    lab +
    ggplot2::theme_classic() +
    ggplot2::theme(legend.position = "top")
  if (style != "ef_daily") {
    p <- p + ggplot2::scale_y_continuous(
      sec.axis = ggplot2::sec_axis(~ . / sc, name = "Cumulative EF Value")
    )
  }
  p
}
