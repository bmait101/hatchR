test_that("predict spawn works", {
  m <- model_select(
    author = "Beacham and Murray 1990", species = "sockeye",
    model_id = 2, development_type = "hatch"
  )
  expect_message(predict_spawn(
    data = woody_island, dates = date, temperature = temp_c,
    develop.date = "1990-10-01", model = m
  ), "Not enough data")
  p <- suppressWarnings(predict_spawn(data = crooked_river,
                                      dates = date,
                                      temperature = temp_c,
                                      develop.date = "2015-03-21",
                                      model = m
  ))
  expect_type(p, "list")
  expect_length(p, 4)
  expect_s3_class(p$ef_table, "data.frame")
  expect_s3_class(p$dev_period, "data.frame")
  expect_equal(ncol(p$dev_period), 2)
})


test_that("missing days before develop.date are reported", {
  m <- model_select("Austin et al. 2019", "bull trout", "MM", "emerge")
  cr <- crooked_river[!(crooked_river$date >= as.POSIXct("2015-01-01", tz = "UTC") &
    crooked_river$date <= as.POSIXct("2015-01-05", tz = "UTC")), ]
  expect_warning(
    predict_spawn(cr, date, temp_c, "2015-03-21", m),
    "5 days are missing"
  )
})
