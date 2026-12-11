# Predict spawning of fish

Predict the spawning date of fish by walking the effective value
framework backwards from a known development date (hatch or emergence).

## Usage

``` r
predict_spawn(data, dates, temperature, develop.date, model)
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

- develop.date:

  Date of development (hatch or emergence), as a `Date` or as a
  character string in year-month-day form (e.g., "2015-03-21"). It must
  be present in `data`.

- model:

  A one-row data.frame with a column named "expression", or a character
  string giving the model expression. Can be obtained using
  [`model_select()`](https://bmait101.github.io/hatchR/reference/model_select.md)
  or from your own data with
  [`fit_model()`](https://bmait101.github.io/hatchR/reference/fit_model.md).

## Value

A list with the following elements:

- `days_to_develop`: A numeric vector of length 1; number of days
  between the predicted spawn date and `develop.date`, or `NA` if there
  is not enough data before `develop.date`.

- `dev_period`: A 1x2 data.frame with `start` (the predicted spawn date,
  `NA` if it could not be predicted) and `stop` (`develop.date`).

- `ef_table`: A tibble with the index, dates, temperature, effective
  values, and the remaining effective value (1 minus the backwards
  cumulative sum), in descending date order from `develop.date`
  backward.

- `model_specs`: The model specification that was supplied.

## Details

Starting at `develop.date`, daily effective values are summed backwards
in time until they reach 1. The day on which that happens is the
predicted spawn date. `days_to_develop` counts both the spawn date and
`develop.date` as days of development.

Models that depend on spawn timing (those using the variable `S`, such
as model 5 of Beacham and Murray 1990) cannot be used, because spawn
timing is the unknown being estimated.

## References

Sparks, M.M., Falke, J.A., Quinn, T.A., Adkinson, M.D., Schindler, D.E.
(2019). Influences of spawning timing, water temperature, and climatic
warming on early life history phenology in western Alaska sockeye
salmon. *Canadian Journal of Fisheries and Aquatic Sciences*, **76(1)**,
123–135.

## Examples

``` r
library(hatchR)
# get emergence mod for bull trout
bull_trout_emerge_mod <- model_select(author = "Austin et al. 2019",
                                      species = "bull trout",
                                      model = "MM",
                                      development_type = "emerge"
)

# predict spawn date using emergence date
predict_spawn(data = crooked_river,
              dates = date,
              temperature = temp_c,
              develop.date = "2015-03-21",
              model = bull_trout_emerge_mod
)
#> $days_to_develop
#> [1] 188
#> 
#> $dev_period
#>        start       stop
#> 1 2014-09-15 2015-03-21
#> 
#> $ef_table
#> # A tibble: 188 × 5
#>    index dates               temperature ef_vals ef_cumsum
#>    <int> <dttm>                    <dbl>   <dbl>     <dbl>
#>  1  1572 2015-03-21 00:00:00        2.25 0.00496     0.995
#>  2  1571 2015-03-20 00:00:00        1.97 0.00479     0.990
#>  3  1570 2015-03-19 00:00:00        1.78 0.00467     0.986
#>  4  1569 2015-03-18 00:00:00        2    0.00481     0.981
#>  5  1568 2015-03-17 00:00:00        2.02 0.00482     0.976
#>  6  1567 2015-03-16 00:00:00        2.06 0.00484     0.971
#>  7  1566 2015-03-15 00:00:00        1.97 0.00479     0.966
#>  8  1565 2015-03-14 00:00:00        1.93 0.00476     0.962
#>  9  1564 2015-03-13 00:00:00        1.64 0.00459     0.957
#> 10  1563 2015-03-12 00:00:00        1.79 0.00468     0.952
#> # ℹ 178 more rows
#> 
#> $model_specs
#> # A tibble: 1 × 5
#>   author             species    model_id development_type expression            
#>   <chr>              <chr>      <chr>    <chr>            <chr>                 
#> 1 Austin et al. 2019 bull trout MM       emerge           1/exp(5.590 - (x  * 0…
#> 
```
