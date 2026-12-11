# Changelog

## hatchR (development version)

- Fixed `ggtext` and other dependency declarations
  ([\#71](https://github.com/bmait101/hatchR/issues/71))
- Fixed `model_tabel` lookup when `hatchR` not attached
  ([\#72](https://github.com/bmait101/hatchR/issues/72))
- [`predict_phenology()`](https://bmait101.github.io/hatchR/reference/predict_phenology.md)
  supports Beacham & Murray model 5 by passing spawn day of year as `S`
  ([\#69](https://github.com/bmait101/hatchR/issues/69)).
- [`predict_phenology()`](https://bmait101.github.io/hatchR/reference/predict_phenology.md)
  and
  [`predict_spawn()`](https://bmait101.github.io/hatchR/reference/predict_spawn.md)
  work with any date column name, accept `Date` objects, and give clear
  errors for sub-daily data, dates outside the data, and missing or
  misspelled models
  ([\#63](https://github.com/bmait101/hatchR/issues/63)).
- [`predict_spawn()`](https://bmait101.github.io/hatchR/reference/predict_spawn.md)
  no longer crashes when spawning can’t be predicted, and errors when
  `develop.date` is outside the data.
- `dev_period$stop`
  ([`predict_phenology()`](https://bmait101.github.io/hatchR/reference/predict_phenology.md))
  and `dev_period$start`
  ([`predict_spawn()`](https://bmait101.github.io/hatchR/reference/predict_spawn.md))
  are `NA` when development isn’t reached, and `days_to_develop` is `NA`
  rather than `Inf`.

## hatchR 1.0.1

CRAN release: 2025-07-29

### Minor updates

- Fix url with mark up elements.

## hatchR 1.0.0

### Major updates

- New article on how to parameterize for non-fish organisms
  ([\#65](https://github.com/bmait101/hatchR/issues/65)).
- New article with examples of using
  [`predict_spawn()`](https://bmait101.github.io/hatchR/reference/predict_spawn.md).
- New
  [`predict_spawn()`](https://bmait101.github.io/hatchR/reference/predict_spawn.md)
  takes event and back calculates spawn time
  ([\#46](https://github.com/bmait101/hatchR/issues/46)).
- New article for launching Shiny app
  ([\#45](https://github.com/bmait101/hatchR/issues/45)).

### Minor updates

- Fix tests for ggplot object class
  ([\#61](https://github.com/bmait101/hatchR/issues/61)).
- Fix output labels in
  [`predict_phenology()`](https://bmait101.github.io/hatchR/reference/predict_phenology.md)
  ([\#58](https://github.com/bmait101/hatchR/issues/58)).
- In
  [`predict_phenology()`](https://bmait101.github.io/hatchR/reference/predict_phenology.md)
  output, changed `dev.period` to `dev_period`
  ([\#50](https://github.com/bmait101/hatchR/issues/50)).
- Fix secondary y-axis in
  [`plot_phenology()`](https://bmait101.github.io/hatchR/reference/plot_phenology.md)
  ([\#43](https://github.com/bmait101/hatchR/issues/43)).
- Fix Austin et al ref in Shiny app deployment
  ([\#42](https://github.com/bmait101/hatchR/issues/42)).
- Add [@pfrater](https://github.com/pfrater) and
  [@allisonswartz](https://github.com/allisonswartz) as a contributors.

## hatchR 0.3.2

CRAN release: 2025-03-05

### Minor updates

- Omitted “+ file LICENSE” from DESCRIPTION and the file itself.
- Ommited the email address from README.

## hatchR 0.3.1

### Minor updates

- Added a missing dependency on R \>= 4.1.0.

## hatchR 0.3.0

### Minor updates

- Fix `model_table` bug
  ([\#11](https://github.com/bmait101/hatchR/issues/11)) and add link to
  Shiny app ([\#12](https://github.com/bmait101/hatchR/issues/12)), (PR
  [\#13](https://github.com/bmait101/hatchR/issues/13)).
- `fit_model` axis labels more intuitive
  ([\#26](https://github.com/bmait101/hatchR/issues/26)).  
- [`plot_phenology()`](https://bmait101.github.io/hatchR/reference/plot_phenology.md)
  gains second axis
  ([\#26](https://github.com/bmait101/hatchR/issues/26)).
- `model_table` citations fixed, and throughout package
  ([\#11](https://github.com/bmait101/hatchR/issues/11)).
- Added minimum versions for all dependencies
  ([\#16](https://github.com/bmait101/hatchR/issues/16)).

## hatchR 0.2.0

### Minor updates

- `model_select` and `predict_phenology` tweaks
  ([\#1](https://github.com/bmait101/hatchR/issues/1)).
- Fix `predict_phenology` `NaN` problem
  ([\#3](https://github.com/bmait101/hatchR/issues/3)).
- Fix Isaak data ([\#5](https://github.com/bmait101/hatchR/issues/5)).
- Function cleaning
  ([\#6](https://github.com/bmait101/hatchR/issues/6)).
- Adding unit tests
  ([\#7](https://github.com/bmait101/hatchR/issues/7)).

## hatchR 0.1.0

- Initial package version.
