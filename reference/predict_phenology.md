# Predict phenology of fish

Predict the phenology of fish using the effective value framework.

## Usage

``` r
predict_phenology(data, dates, temperature, spawn.date, model)
```

## Arguments

- data:

  Data frame with one row per day, holding dates and mean daily
  temperature. Use
  [`summarize_temp()`](https://bmait101.github.io/hatchR/reference/summarize_temp.md)
  first if you have sub-daily data.

- dates:

  Column of dates for the temperature measurements. Must be of class
  date or date-time.

- temperature:

  Column of temperature measurements.

- spawn.date:

  Date of spawning, as a `Date` or as a character string in
  year-month-day form (e.g., "1990-08-18"). It must be present in
  `data`.

- model:

  A one-row data.frame with a column named "expression", or a character
  string giving the model expression. Can be obtained using
  [`model_select()`](https://bmait101.github.io/hatchR/reference/model_select.md)
  or from your own data with
  [`fit_model()`](https://bmait101.github.io/hatchR/reference/fit_model.md).

## Value

A list with the following elements:

- `days_to_develop`: A numeric vector of length 1; number of predicted
  days to hatch or emerge, or `NA` if the fish did not develop within
  the data.

- `dev_period`: A 1x2 data.frame with `start` (`spawn.date`) and `stop`
  (the predicted hatch or emergence date, `NA` if the fish did not
  develop).

- `ef_table`: A tibble with the index, dates, temperature, effective
  values, and cumulative sum of the effective values, from `spawn.date`
  to development (or to the end of the data if the fish did not
  develop).

- `model_specs`: The model specification that was supplied.

## Details

Starting at `spawn.date`, daily effective values are summed forward in
time until they reach 1. The day on which that happens is the predicted
hatch or emergence date. `days_to_develop` counts both `spawn.date` and
the development date as days of development.

Models that depend on spawn timing (those using the variable `S`, such
as model 5 of Beacham and Murray 1990) receive `S` as the day of the
year of `spawn.date`.

## References

Sparks, M.M., Falke, J.A., Quinn, T.A., Adkinson, M.D., Schindler, D.E.,
Bartz, K., Young, D., Westley, P.A.H. (2019). Influences of spawning
timing, water temperature,and climatic warming on early life history
phenology in western Alaska sockeye salmon. *Canadian Journal of
Fisheries and Aquatic Sciences*, **76(1)**, 123–135.

## Examples

``` r
library(hatchR)
# get model parameterization
sockeye_hatch_mod <- model_select(
  author = "Beacham and Murray 1990",
  species = "sockeye",
  model_id = 2,
  development_type = "hatch"
)

# predict phenology
sockeye_hatch <- predict_phenology(
  data = woody_island,
  dates = date,
  temperature = temp_c,
  spawn.date = "1990-08-18",
  model = sockeye_hatch_mod
)
```
