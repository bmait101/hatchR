# Predict fish phenology: basic

### Overview

This vignette demonstrates a complete and simple **hatchR** workflow. We
will use data installed with the package from Woody Island in Lake
Iliamna, Alaska (Sparks et al. 2019), to predict the hatch and emergence
timing of sockeye salmon (*Oncorhynchus nerka*).

If you have not already done so, see the vignettes on [data
checks](https://bmait101.github.io/hatchR/articles/Introduction.html)
and [model
parameterization](https://bmait101.github.io/hatchR/articles/Parameterize_models.html).

Additionally,
[`predict_phenology()`](https://bmait101.github.io/hatchR/reference/predict_phenology.md)
has a companion function,
[`predict_spawn()`](https://bmait101.github.io/hatchR/reference/predict_spawn.md),
which works in the backwards direction of
[`predict_phenology()`](https://bmait101.github.io/hatchR/reference/predict_phenology.md).
It allows users to predict spawn timing starting from known hatch or
emergence timing—you can read more about it in the [Predict
spawning](https://bmait101.github.io/hatchR/articles/Predict_spawning.html)
vignette.

First, we load needed packages:

``` r

library(hatchR)    # for phenology modeling
library(ggplot2)   # for additional plotting options
library(lubridate) # for date manipulation
library(tibble)    # for tidy tibbles and data manipulation
library(dplyr)     # for data manipulation
```

### Data checks

First, let’s check the data to make sure it’s in the right format. We’ll
print the first few rows and
[`summary()`](https://rdrr.io/r/base/summary.html) to get a sense of the
data:

``` r

woody_island
#> # A tibble: 735 × 2
#>   date       temp_c
#>   <date>      <dbl>
#> 1 1990-08-11   25.8
#> 2 1990-08-12   23.3
#> 3 1990-08-13   18.5
#> 4 1990-08-14   15.4
#> 5 1990-08-15   14.0
#> # ℹ 730 more rows
summary(woody_island)
#>       date                temp_c      
#>  Min.   :1990-08-11   Min.   :-9.900  
#>  1st Qu.:1991-02-10   1st Qu.: 1.733  
#>  Median :1991-08-13   Median : 4.442  
#>  Mean   :1991-08-13   Mean   : 5.272  
#>  3rd Qu.:1992-02-12   3rd Qu.: 7.767  
#>  Max.   :1992-08-14   Max.   :28.700
```

You can see that each day already is summarized as a mean temperature.
You can also see that the data spans multiple years. We’ll use
[`plot_check_temp()`](https://bmait101.github.io/hatchR/reference/plot_check_temp.md)
to make visually check the data:

``` r

p <- plot_check_temp(
  data = woody_island,
  dates = date,
  temperature = temp_c
  )
p
```

![](Predict_phenology_basic_files/figure-html/plot-1.png)

There appear to be outliers in the data, specifically in the very
beginning and end of the period of record, and right in the middle. The
loggers look to have been recording observations outside of the water
and then in the middle where the water level may have dropped and
exposed it to the air.

However, spawning in this system typically peaks around August 18 and
hatching and emergence are done before the start of the following
spawning season, so we can predict phenology within a subset of a year.
Because
[`plot_check_temp()`](https://bmait101.github.io/hatchR/reference/plot_check_temp.md)
is a **ggplot2** object, we can add additional plotting elements to the
graph to represent the approximate phenology window:

``` r

p +
  geom_rect(
    aes(
      xmin = ymd("1990-08-18"),
      xmax = ymd("1991-04-01"),
      ymin = -10, 
      ymax = 25
    ), 
    fill = "gray",
    alpha = 0.01
  )
```

![](Predict_phenology_basic_files/figure-html/plot-rect-1.png)

If we just apply the model within the gray polygon we’ve drawn, the
model should work just fine.

### Model select

Now that our temperature data is usable, we can select our models. We’ll
predict both hatch and emergence, so we will obtain a model expression
for each using
[`model_select()`](https://bmait101.github.io/hatchR/reference/model_select.md).
The only argument in
[`model_select()`](https://bmait101.github.io/hatchR/reference/model_select.md)
that must be changed in this case is `development_type`, which can be
either “hatch” or “emerge”.

``` r

sockeye_hatch_mod <- model_select(
  author = "Beacham and Murray 1990",
  species = "sockeye",
  model = 2,
  development_type = "hatch"
)

sockeye_emerge_mod <- model_select(
  author = "Beacham and Murray 1990",
  species = "sockeye",
  model = 2,
  development_type = "emerge"
)
```

Let’s look at the model specifications for the two different
parameterizations we’ve selected:

``` r

sockeye_hatch_mod
#> # A tibble: 1 × 5
#>   author                  species model_id development_type expression          
#>   <chr>                   <chr>   <chr>    <chr>            <chr>               
#> 1 Beacham and Murray 1990 sockeye 2        hatch            1 /exp(6.727 - log(…
sockeye_emerge_mod
#> # A tibble: 1 × 5
#>   author                  species model_id development_type expression          
#>   <chr>                   <chr>   <chr>    <chr>            <chr>               
#> 1 Beacham and Murray 1990 sockeye 2        emerge           1 / exp(7.227 - log…
```

You can see they are parameterized slightly different to account for the
differences between hatch and emergence timing.

### Predict phenology

We can now use our model expressions to predict when sockeye would hatch
and emerge at Woody Island in 1990. First we predict hatch timing using
[`predict_phenology()`](https://bmait101.github.io/hatchR/reference/predict_phenology.md):

``` r

WI_hatch <- predict_phenology(
  data = woody_island,
  dates = date,
  temperature = temp_c,
  spawn.date = "1990-08-18",
  model = sockeye_hatch_mod
)
#> Warning: ! Fish developed, but negative temperature values resulted in NaNs after
#>   development.
#> ℹ Check date(s): 1991-08-12
#> ℹ Fish spawn date was: 1990-08-18
```

> Note the warning message that appears when you run this code for
> `woody_island`. It reveals that while the fish developed, negative
> temperature values resulted in `NaN`s after development. More on this
> in the Negative Temperature section.

Next, look inside the returned object to see days to hatch and
development period (more on this in the [Understanding your
results](#results) section)

``` r

WI_hatch$days_to_develop
#> [1] 74
WI_hatch$dev_period
#>        start       stop
#> 1 1990-08-18 1990-10-30
```

We can also do the same with emergence:

``` r

WI_emerge <- predict_phenology(
  data = woody_island,
  dates = date,
  temperature = temp_c,
  spawn.date = "1990-08-18",
  model = sockeye_emerge_mod # notice we're using emerge model expression here
)
#> Warning: ! Fish developed, but negative temperature values resulted in NaNs after
#>   development.
#> ℹ Check date(s): 1991-08-12
#> ℹ Fish spawn date was: 1990-08-18

WI_emerge$days_to_develop
#> [1] 204
WI_emerge$dev_period
#>        start       stop
#> 1 1990-08-18 1991-03-09
```

### Understanding your results

The output from
[`predict_phenology()`](https://bmait101.github.io/hatchR/reference/predict_phenology.md)
includes a lot of information. Here is a summary of the elements in the
output list.

``` r

summary(WI_hatch)
#>                 Length Class       Mode   
#> days_to_develop 1      -none-      numeric
#> dev_period      2      data.frame  list   
#> ef_table        5      tbl_df      list   
#> model_specs     5      spec_tbl_df list
```

We can access each element using the `$` operator:

- `WI_hatch$days_to_develop` outputs the predicted days to hatch or
  emerge.

- `WI_hatch$dev_period` is a 1x2 dataframe with the dates corresponding
  to when your fish’s parent spawned (which you input with
  `predict_phenology(spawn.date = ...)`) and the date when the fish is
  predicted to hatch or emerge.

- `WI_hatch$ef_table` is a *n* x 5 tibble (*n* = number of days to hatch
  or emerge) and the columns are a row index, the date, each day’s
  temperature, effective value, and the cumulative sum of the effective
  values to that date. The `ef_table` object is meant to serve as the
  basis for users to make custom figures for their data beyond the
  functionality we discuss below.

- `WI_hatch$model_specs` is a tibble showing the model specifications
  used to predict the phenology.

### Visualizing phenology

**hatchR** has a built in function,
[`plot_phenology()`](https://bmait101.github.io/hatchR/reference/plot_phenology.md),
that allows users to visualize their phenology results. The plot
visualizes three specific components:

1.  the temperature regime over which you are predicting
2.  the cumulative sum of effective values
3.  the effective value for each day in your prediction span

The function allows you to output various figures based on your
interests, but defaults to a figure with all information and lots of
labeling.

In the output of
[`plot_phenology()`](https://bmait101.github.io/hatchR/reference/plot_phenology.md)
the *cumulative effective values* are scaled by the warmest temperature
in `ef_table` and the *daily effective values* are scaled by multiplying
by 100 so everything is visibly congruent in the figure.

Let’s look at the basic call, which gives you all the information:

``` r

plot_phenology(WI_hatch)
```

![](Predict_phenology_basic_files/figure-html/plot-pheno-1.png)

You can turn of labeling or plot specific values using the function
arguments `style` and `labels`, for example (plots not rendered):

``` r

 # shows a plot with just the ef cumulative sum values
plot_phenology(WI_hatch, style = "ef_cumsum")
# shows a plot with just the ef daily values
plot_phenology(WI_hatch, style = "ef_daily") 
# turns off the labeling for a cleaner figure
plot_phenology(WI_hatch, labels = FALSE) 
```

### A note about negative temperatures

Occasionally, temperature data sets will have a few negative values or
values very close to 0. Negative numbers below a certain threshold will
output “not a number” (`NaN`) effective values because they are
undefined in the model expression and will break the function.
Similarly, even negative values above that threshold will produce very
small effective values. Because these values are so small, we allow the
model to accumulate them even though development below 0 is biologically
unlikely. We **assume** your data set has been checked for these values
and doesn’t include long periods of freezing, however the model allows
for the occasional dip below freezing because the effect is so
negligible toward development over incubation.

A toy example of this phenomenon is shown below.

``` r

# vector of temps from -5 to 15 by 0.5
x <- seq(from = -5, to = 15, by = 0.5)
x
#>  [1] -5.0 -4.5 -4.0 -3.5 -3.0 -2.5 -2.0 -1.5 -1.0 -0.5  0.0  0.5  1.0  1.5  2.0
#> [16]  2.5  3.0  3.5  4.0  4.5  5.0  5.5  6.0  6.5  7.0  7.5  8.0  8.5  9.0  9.5
#> [31] 10.0 10.5 11.0 11.5 12.0 12.5 13.0 13.5 14.0 14.5 15.0

# get effective values for those temperatures
# You can see the NaN warning that shows up in our past applications
demo_ef_vals <- eval(parse(text = sockeye_hatch_mod$expression))
demo_ef_vals
#>  [1]         NaN         NaN         NaN         NaN         NaN         NaN
#>  [7] 0.000472060 0.001071121 0.001670182 0.002269243 0.002868304 0.003467365
#> [13] 0.004066426 0.004665487 0.005264548 0.005863609 0.006462670 0.007061731
#> [19] 0.007660792 0.008259853 0.008858914 0.009457975 0.010057036 0.010656097
#> [25] 0.011255157 0.011854218 0.012453279 0.013052340 0.013651401 0.014250462
#> [31] 0.014849523 0.015448584 0.016047645 0.016646706 0.017245767 0.017844828
#> [37] 0.018443889 0.019042950 0.019642011 0.020241072 0.020840133

# bring together as a tibble
demo <- tibble(x, demo_ef_vals)
demo
#> # A tibble: 41 × 2
#>       x demo_ef_vals
#>   <dbl>        <dbl>
#> 1  -5            NaN
#> 2  -4.5          NaN
#> 3  -4            NaN
#> 4  -3.5          NaN
#> 5  -3            NaN
#> # ℹ 36 more rows

# plot (note NaNs are removed from figure)
# rectangle added to highlight the approximate temperatures of interest
demo |>
  ggplot(aes(x = x, y = demo_ef_vals)) +
  geom_rect(
    aes(
      ymin = 0, ymax = 0.005,
      xmin = -5, xmax = 2
    ),
    fill = "dodgerblue", alpha = 0.25
  ) +
  geom_point() +
  geom_line() +
  labs(x = "Temperature (C)", y = "Effective Value") +
  theme_classic()
```

![](Predict_phenology_basic_files/figure-html/temp-example-1.png)

## References

Sparks, Morgan M., Jeffrey A. Falke, Thomas P. Quinn, et al. 2019.
“Influences of Spawning Timing, Water Temperature, and Climatic Warming
on Early Life History Phenology in Western Alaska Sockeye Salmon.”
*Canadian Journal of Fisheries and Aquatic Sciences* 76 (1): 123–35.
<https://doi.org/10.1139/cjfas-2017-0468>.
