test_that("complete data gives the all-clear message", {
  expect_message(check_continuous(crooked_river, date), "All clear")
  expect_no_warning(suppressMessages(check_continuous(woody_island, date, temp_c)))
})

test_that("missing days are reported and returned", {
  expect_warning(
    res <- check_continuous(crooked_river[-c(5, 6), ], date),
    "2 missing days"
  )
  expect_equal(
    res$missing_dates,
    lubridate::as_date(c("2010-12-05", "2010-12-06"))
  )
})

test_that("unsorted data is not reported as broken", {
  shuffled <- woody_island[rev(seq_len(nrow(woody_island))), ]
  expect_message(check_continuous(shuffled, date), "All clear")
})

test_that("repeated days and missing temperatures are reported", {
  dup <- rbind(woody_island[1:3, ], woody_island[3, ])
  expect_warning(
    res <- check_continuous(dup, date),
    "more than one row"
  )
  expect_equal(res$duplicated_dates, woody_island$date[3])

  wi <- woody_island
  wi$temp_c[10] <- NA
  expect_warning(
    res <- check_continuous(wi, date, temp_c),
    "missing temperature"
  )
  expect_equal(res$na_temperature_dates, wi$date[10])
})

test_that("character dates are rejected", {
  wi <- dplyr::mutate(woody_island, date = as.character(date))
  expect_error(check_continuous(wi, date), "must be a vector of class")
})
