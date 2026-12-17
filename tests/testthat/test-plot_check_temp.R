test_that("basic usage of plot_check_temp()", {
  p <- plot_check_temp(crooked_river, date, temp_c)
  expect_true(ggplot2::is_ggplot(p))
  expect_s3_class(p$data, "data.frame")
})

test_that("plot_check_temp() marks missing days", {
  geoms <- function(p) vapply(p$layers, function(l) class(l$geom)[1], character(1))

  p_full <- plot_check_temp(woody_island, date, temp_c)
  expect_false("GeomRug" %in% geoms(p_full))

  p_gap <- plot_check_temp(crooked_river[-c(5, 6), ], date, temp_c)
  expect_true("GeomRug" %in% geoms(p_gap))
  expect_no_error(ggplot2::ggplot_build(p_gap))
})

test_that("plot_check_temp() still accepts added layers", {
  p <- plot_check_temp(woody_island, date, temp_c) +
    ggplot2::geom_rect(
      ggplot2::aes(xmin = as.Date("1990-08-18"), xmax = as.Date("1991-04-01"), ymin = -10, ymax = 25),
      fill = "grey", alpha = 0.01
    )
  expect_no_error(ggplot2::ggplot_build(p))
})
