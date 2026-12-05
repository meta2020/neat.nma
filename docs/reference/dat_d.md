# Example network meta-analysis data with a hazard-ratio outcome

An example data set used throughout the package examples. It contains a
long-format arm-level data set of 17 two-arm studies comparing 9
treatments (labelled A to I), with the number of events and the exposure
time in each arm, and a table describing the treatments.

## Usage

``` r
data(dat_d)
```

## Format

A list with two data frames:

- ldt1:

  A data frame with 34 rows (one row per study arm) and 4 variables:

  study

  : character, study label (17 studies, e.g. "Ful20")

  treatment

  : character, treatment id, matching `trt1$id`

  responders

  : integer, number of events in the arm

  exposure

  : integer, exposure time (person-time) in the arm

- trt1:

  A data frame with 9 rows (one row per treatment) and 2 variables:

  id

  : character, treatment id ("A" to "I")

  description

  : character, treatment name or label ("AA" to "II")

## Details

`ldt1` is in the long format required by
[`model_gemtc`](https://meta2020.github.io/neat.nma/reference/model_gemtc.md)
and
[`model_netmeta`](https://meta2020.github.io/neat.nma/reference/model_netmeta.md)
with `outcome = "HR"`; `trt1` is passed to their `id.treatments`
argument.

## See also

[`assess`](https://meta2020.github.io/neat.nma/reference/assess.md),
[`model_gemtc`](https://meta2020.github.io/neat.nma/reference/model_gemtc.md),
[`model_netmeta`](https://meta2020.github.io/neat.nma/reference/model_netmeta.md)

## Examples

``` r
data(dat_d)
head(dat_d$ldt1)
#>   study treatment responders exposure
#> 1 Ful20         E        114       35
#> 2 Ful20         H        131       35
#> 3 Ras20         E         29       94
#> 4 Ras20         I         20       94
#> 5 Rat20         E         10      121
#> 6 Rat20         I         21      124
dat_d$trt1
#>   id description
#> 1  A          AA
#> 2  B          BB
#> 3  C          CC
#> 4  D          DD
#> 5  E          EE
#> 6  F          FF
#> 7  G          GG
#> 8  H          HH
#> 9  I          II
```
