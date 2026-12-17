# hatchR (development version)

* Fixed `ggtext` and other dependency declarations (#71)
* Fixed `model_tabel` lookup when `hatchR` not attached (#72)
* `predict_phenology()` supports Beacham & Murray model 5 by passing spawn
  day of year as `S` (#69).
* `predict_phenology()` and `predict_spawn()` work with any date column name,
  accept `Date` objects, and give clear errors for sub-daily data, dates
  outside the data, and missing or misspelled models (#63).
* `predict_spawn()` no longer crashes when spawning can't be predicted, and
  errors when `develop.date` is outside the data.
* `dev_period$stop` (`predict_phenology()`) and `dev_period$start`
  (`predict_spawn()`) are `NA` when development isn't reached, and
  `days_to_develop` is `NA` rather than `Inf`.
* `check_continuous()` now reports missing days (as dates, not row numbers),
  repeated days and, with the new `temperature` argument, missing temperature
  values. It works on unsorted data and invisibly returns the problem dates
  (#63).
* `plot_check_temp()` marks days with missing data with red ticks and breaks
  the line across them (#70).
* `predict_phenology()` and `predict_spawn()` warn when days are missing from
  the data during development (#63).
* New article, "Missing data", on finding and filling gaps in temperature
  records (#63, #70).

# hatchR 1.0.1

## Minor updates

* Fix url with mark up elements. 

# hatchR 1.0.0

## Major updates

* New article on how to parameterize for non-fish organisms (#65). 
* New article with examples of using `predict_spawn()`.
* New `predict_spawn()` takes event and back calculates spawn time (#46). 
* New article for launching Shiny app (#45). 

## Minor updates

* Fix tests for ggplot object class (#61).
* Fix output labels in `predict_phenology()` (#58).
* In `predict_phenology()` output, changed `dev.period` to `dev_period` (#50).
* Fix secondary y-axis in `plot_phenology()` (#43). 
* Fix Austin et al ref in Shiny app deployment (#42). 
* Add @pfrater and @allisonswartz as a contributors. 

# hatchR 0.3.2

## Minor updates

* Omitted "+ file LICENSE" from DESCRIPTION and the file itself.
* Ommited the email address from README.

# hatchR 0.3.1

## Minor updates

* Added a missing dependency on R \>= 4.1.0. 

# hatchR 0.3.0

## Minor updates

* Fix `model_table` bug (#11) and add link to Shiny app (#12), (PR #13). 
* `fit_model` axis labels more intuitive (#26).  
* `plot_phenology()` gains second axis (#26). 
* `model_table` citations fixed, and throughout package (#11). 
* Added minimum versions for all dependencies (#16). 

# hatchR 0.2.0

## Minor updates

* `model_select` and `predict_phenology` tweaks (#1). 
* Fix `predict_phenology` `NaN` problem (#3). 
* Fix Isaak data (#5). 
* Function cleaning (#6). 
* Adding unit tests (#7). 

# hatchR 0.1.0

* Initial package version.
