# Example study-level risk of bias and indirectness assessments

Study-level judgements of risk of bias and indirectness for the 17
studies in
[`dat_d`](https://meta2020.github.io/net.meta/reference/dat_d.md), used
to build the GRADE (CINeMA-type) assessment with
[`GRADE_table`](https://meta2020.github.io/net.meta/reference/GRADE_table.md)
and
[`RoB_plot`](https://meta2020.github.io/net.meta/reference/RoB_plot.md).

## Usage

``` r
data(assess)
```

## Format

A data frame with 17 rows (one row per study) and 4 variables:

- order:

  integer, study order (1 to 17)

- study:

  character, study label, in the same order as the studies in
  `dat_d$ldt1`

- ROB:

  integer, risk of bias: 1 = low, 2 = some concerns, 3 = high

- IND:

  integer, indirectness: 1 = no concerns, 2 = some concerns, 3 = major
  concerns

## See also

[`dat_d`](https://meta2020.github.io/net.meta/reference/dat_d.md),
[`GRADE_table`](https://meta2020.github.io/net.meta/reference/GRADE_table.md),
[`RoB_plot`](https://meta2020.github.io/net.meta/reference/RoB_plot.md)

## Examples

``` r
data(assess)
head(assess)
#>   order study ROB IND
#> 1     1 Ful20   3   1
#> 2     2 Ras20   2   1
#> 3     3 Rat20   2   1
#> 4     4 Rus20   2   1
#> 5     5 Bar20   2   1
#> 6     6 Hel20   3   1
```
