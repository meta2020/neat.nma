# Use a netmeta object fitted elsewhere

Turns a network meta-analysis fitted with
[`netmeta::netmeta()`](https://rdrr.io/pkg/netmeta/man/netmeta.html)
into the same object that
[`model_netmeta`](https://meta2020.github.io/neat.nma/reference/model_netmeta.md)
returns, so it can be used with the plot and table functions of this
package
([`forest_table_plot`](https://meta2020.github.io/neat.nma/reference/forest_table_plot.md),
[`studyCM_matrix`](https://meta2020.github.io/neat.nma/reference/studyCM_matrix.md),
[`funnel_plot`](https://meta2020.github.io/neat.nma/reference/funnel_plot.md),
[`net_score_plot`](https://meta2020.github.io/neat.nma/reference/net_score_plot.md),
...).

## Usage

``` r
from_netmeta(x, id.treatments = NULL, reference = NULL, outcome = NULL)
```

## Arguments

- x:

  a fitted `netmeta` object.

- id.treatments:

  optional data.frame with columns `id` and `description`. If NULL, the
  treatment names of `x` are used for both.

- reference:

  optional reference treatment. If it differs from the one in `x`, the
  model is refitted with it (`update(x, reference.group = ...)`).

- outcome:

  optional; `"MD"`, `"OR"`, `"RR"` or `"HR"`. If NULL, taken from the
  summary measure of `x` (`IRR` is treated as HR).

## Value

The `netmeta` object, with the extra elements added by
[`model_netmeta`](https://meta2020.github.io/neat.nma/reference/model_netmeta.md):
`outcome`, `id.treatment`, `ref.treatment`, `comp.order` and `pairwise`
(NULL here).

## See also

[`model_netmeta`](https://meta2020.github.io/neat.nma/reference/model_netmeta.md),
[`from_gemtc`](https://meta2020.github.io/neat.nma/reference/from_gemtc.md)

## Examples

``` r
data(Senn2013, package = "netmeta")
nm <- netmeta::netmeta(TE, seTE, treat1, treat2, studlab,
  data = Senn2013, sm = "MD", reference.group = "plac", common = FALSE
)
nmt <- from_netmeta(nm)
nmt$outcome
#> [1] "MD"
nmt$ref.treatment
#>     id description
#> 6 plac        plac

forest_table_plot(
  type = "netmeta", nmt = nmt,
  x.lab = "MD", x1 = -2, x2 = 1, title.size = 12, text.size = 4
)

```
