# GRADE table (CINeMA)

Rates each comparison on the six CINeMA domains with the rules
programmed in the CINeMA web application
(<https://github.com/tpapak/cinema>; Nikolakopoulou et al. 2020, PLoS
Med 17:e1003082; Papakonstantinou et al. 2020, Campbell Syst Rev
16:e1080), and gives an overall confidence rating:

- Within-study bias, indirectness:

  the study judgements summarised with the contribution matrix
  `study.CM`: `"average"` (scores 1, 2, 3 weighted by the percentage
  contributions, rounded), `"majority"` (the level with the largest
  contribution) or `"highest"` (the highest level that contributes).

- Reporting bias:

  as given in `report.bias`.

- Imprecision:

  the 95% CI (CrI) against the clinically important effects: no concerns
  if it stays on the side of the estimate or within the range of
  equivalence, some concerns if it crosses the null, major concerns if
  it also reaches the clinically important effect on the other side.

- Heterogeneity:

  the 95% prediction interval compared with the CI: concerns when the PI
  crosses more of these limits than the CI does (see `heter()`). For the
  Bayesian model the PI comes from the posterior draws, adding the
  between-study SD.

- Incoherence:

  comparisons with direct and indirect evidence: no concerns if the
  node-splitting p \>= 0.10, otherwise the direct and indirect CIs
  compared over three regions (below, within, above the range of
  equivalence). Other comparisons: the design-by-treatment test, p \>
  0.10 no, 0.05-0.10 some, \<= 0.05 major concerns; "Not assessed" if it
  cannot be estimated (no closed loops).

For ratio outcomes (HR, RR, OR) everything is compared on the log scale,
i.e. against `log(clinical.effect.size)`, as CINeMA's bounds `1/x` and
`x`.

CINeMA itself leaves the overall rating to the reviewer. With
`rating = "cinema"` the rating follows the guidance of the CINeMA paper:
start at High, go down one level for each "Some concerns" or
"Suspected", two levels for each "Major concerns", not below Very low.
The paper stresses the domains are not strictly additive (e.g.
indirectness and incoherence are related), so review the ratings; they
can be changed in `$GRADE`. `rating = "legacy"` keeps the score of
earlier versions of this package.

## Usage

``` r
GRADE_table(
  study.CM,
  bmt = NULL,
  nmt = NULL,
  rob,
  ind,
  report.bias,
  effect.size = NULL,
  clinical.effect.size,
  model = NULL,
  bias.rule = c("average", "majority", "highest"),
  ind.rule = bias.rule,
  rating = c("cinema", "legacy"),
  imput.global.p = TRUE,
  netsplit.method = "Back-calculation",
  nodesplit = NULL,
  nodesplit.args = list()
)

# S3 method for class 'GRADE_table'
print(x, ...)
```

## Arguments

- study.CM:

  contribution matrix from
  [`studyCM_matrix()`](https://meta2020.github.io/neat.nma/reference/studyCM_matrix.md);
  its row names are the comparisons, written `"t1:t2"` with treatment
  ids.

- bmt:

  result of
  [`model_gemtc()`](https://meta2020.github.io/neat.nma/reference/model_gemtc.md)
  or
  [`from_gemtc()`](https://meta2020.github.io/neat.nma/reference/from_gemtc.md);
  needed for `model = "Bayes"`

- nmt:

  result of
  [`model_netmeta()`](https://meta2020.github.io/neat.nma/reference/model_netmeta.md)
  or
  [`from_netmeta()`](https://meta2020.github.io/neat.nma/reference/from_netmeta.md);
  needed for `model = "Freq"`. With `model = "Bayes"` it is used, if
  given, for the design-by-treatment test.

- rob:

  (required) risk of bias of each study, in the order of the columns of
  `study.CM`: 1 low, 2 some concerns, 3 high (the labels `"low"`,
  `"some concerns"`, `"high"` also work). No missing values.

- ind:

  (required) indirectness of each study, coded as `rob`, in the same
  order

- report.bias:

  (required) reporting bias of each comparison (rows of `study.CM`): 0
  (or `FALSE`, `"undetected"`) or 1 (`TRUE`, `"suspected"`); a single
  value is used for all comparisons

- effect.size:

  `"diff"` (MD) or `"ratio"` (HR, RR, OR); if NULL, taken from the
  outcome of the model

- clinical.effect.size:

  (required) the clinically important effect, one number on the natural
  scale: a ratio \> 0 and not 1 (e.g. 1.25; 0.8 gives the same
  thresholds), or a mean difference other than 0 (e.g. 0.5; its size is
  used)

- model:

  `"Bayes"` or `"Freq"`; if NULL, `"Bayes"` when `bmt` is given,
  otherwise `"Freq"`

- bias.rule:

  how study risk of bias is summarised per comparison: `"average"`
  (default), `"majority"` or `"highest"`

- ind.rule:

  the same for indirectness; default `bias.rule`

- rating:

  overall confidence rating: `"cinema"` (default) or `"legacy"`; see
  Details

- imput.global.p:

  use the design-by-treatment test for comparisons without both direct
  and indirect evidence, as CINeMA (default TRUE); FALSE leaves them
  "Not assessed"

- netsplit.method:

  for `model = "Freq"`: the node-splitting method of
  [`netmeta::netsplit()`](https://rdrr.io/pkg/netmeta/man/netsplit.html);
  default `"Back-calculation"` (SIDE), as CINeMA; `"SIDDE"` is the
  alternative

- nodesplit:

  for `model = "Bayes"`: a result of
  [`gemtc::mtc.nodesplit()`](https://rdrr.io/pkg/gemtc/man/mtc.nodesplit.html)
  to use, so it is not run again. If NULL, it is run with the
  likelihood, link and linear model of `bmt`.

- nodesplit.args:

  for `model = "Bayes"` when `nodesplit` is NULL: a list of further
  arguments to
  [`gemtc::mtc.nodesplit()`](https://rdrr.io/pkg/gemtc/man/mtc.nodesplit.html),
  e.g. `list(n.adapt = 5000, n.iter = 20000, thin = 10)`.

- x:

  a `GRADE_table` object

- ...:

  not used

## Value

An object of class `"GRADE_table"` (a list; plot it with
[`GRADE_plot`](https://meta2020.github.io/neat.nma/reference/GRADE_plot.md)):
`GRADE` (the table, one row per comparison of `study.CM`), the numeric
ratings `within.bias`, `report.bias`, `indirectness`, `imprecision`,
`heterogeneity`, `incoherence` (1 no, 2 some, 3 major concerns),
`downgrade` (levels down from High), the node-splitting result
`inconsist`, `global.p` (design-by-treatment test), `CIs`: the estimates
and intervals used, on the effect scale (ratios for HR, RR, OR), and the
settings `model`, `rules`.

## Details

To calculate the GRADE table of a network meta-analysis with the CINeMA
rules, from a frequentist (netmeta) or a Bayesian (gemtc) model.

## Examples

``` r
data(dat_d)
trt1 <- dat_d$trt1
ldt1 <- dat_d$ldt1

trt1$description <- factor(trt1$description, trt1$description)
ldt1$study <- factor(ldt1$study, unique(ldt1$study))

nmt1 <- model_netmeta(ldt1, trt1, reference = "A", outcome = "HR")

study.CM1 <- studyCM_matrix(nmt1)

data(assess)
RB.comp1 <- rep(0, nrow(study.CM1)) # 1 Yes, 0 no

## frequentist: only nmt is needed
RESULT.F1 <- GRADE_table(
  study.CM1,
  nmt = nmt1,
  rob = assess$ROB,
  ind = assess$IND,
  report.bias = RB.comp1,
  clinical.effect.size = 1.25
)
RESULT.F1
#> GRADE table, CINeMA rules (frequentist, netmeta); plot with GRADE_plot()
#> 
#>     Within-study bias Reporting bias Indirectness    Imprecision  Heterogeneity
#> A:B    Major concerns     Undetected  No concerns Major concerns    No concerns
#> A:C     Some concerns     Undetected  No concerns    No concerns Major concerns
#> A:D     Some concerns     Undetected  No concerns Major concerns    No concerns
#> A:E     Some concerns     Undetected  No concerns Major concerns    No concerns
#> A:F     Some concerns     Undetected  No concerns Major concerns    No concerns
#> A:G     Some concerns     Undetected  No concerns Major concerns    No concerns
#> A:H    Major concerns     Undetected  No concerns Major concerns    No concerns
#> A:I     Some concerns     Undetected  No concerns    No concerns Major concerns
#> B:C     Some concerns     Undetected  No concerns    No concerns Major concerns
#> B:D     Some concerns     Undetected  No concerns Major concerns    No concerns
#> B:E     Some concerns     Undetected  No concerns Major concerns    No concerns
#> B:F     Some concerns     Undetected  No concerns Major concerns    No concerns
#> B:G     Some concerns     Undetected  No concerns Major concerns    No concerns
#> B:H    Major concerns     Undetected  No concerns Major concerns    No concerns
#> B:I     Some concerns     Undetected  No concerns    No concerns Major concerns
#> C:D     Some concerns     Undetected  No concerns Major concerns    No concerns
#> C:E     Some concerns     Undetected  No concerns  Some concerns  Some concerns
#> C:F     Some concerns     Undetected  No concerns Major concerns    No concerns
#> C:G     Some concerns     Undetected  No concerns Major concerns    No concerns
#> C:H     Some concerns     Undetected  No concerns Major concerns    No concerns
#> C:I     Some concerns     Undetected  No concerns Major concerns    No concerns
#> D:E     Some concerns     Undetected  No concerns Major concerns    No concerns
#> D:F     Some concerns     Undetected  No concerns Major concerns    No concerns
#> D:G     Some concerns     Undetected  No concerns Major concerns    No concerns
#> D:H    Major concerns     Undetected  No concerns Major concerns    No concerns
#> D:I     Some concerns     Undetected  No concerns Major concerns    No concerns
#> E:F     Some concerns     Undetected  No concerns Major concerns    No concerns
#> E:G    Major concerns     Undetected  No concerns Major concerns    No concerns
#> E:H    Major concerns     Undetected  No concerns Major concerns    No concerns
#> E:I     Some concerns     Undetected  No concerns  Some concerns  Some concerns
#> F:G     Some concerns     Undetected  No concerns Major concerns    No concerns
#> F:H    Major concerns     Undetected  No concerns Major concerns    No concerns
#> F:I     Some concerns     Undetected  No concerns  Some concerns  Some concerns
#> G:H     Some concerns     Undetected  No concerns Major concerns    No concerns
#> G:I     Some concerns     Undetected  No concerns Major concerns    No concerns
#> H:I    Major concerns     Undetected  No concerns Major concerns    No concerns
#>        Incoherence Confidence rating
#> A:B Major concerns          Very low
#> A:C Major concerns          Very low
#> A:D Major concerns          Very low
#> A:E Major concerns          Very low
#> A:F Major concerns          Very low
#> A:G Major concerns          Very low
#> A:H Major concerns          Very low
#> A:I Major concerns          Very low
#> B:C Major concerns          Very low
#> B:D Major concerns          Very low
#> B:E Major concerns          Very low
#> B:F Major concerns          Very low
#> B:G Major concerns          Very low
#> B:H Major concerns          Very low
#> B:I Major concerns          Very low
#> C:D Major concerns          Very low
#> C:E Major concerns          Very low
#> C:F Major concerns          Very low
#> C:G Major concerns          Very low
#> C:H Major concerns          Very low
#> C:I Major concerns          Very low
#> D:E    No concerns          Very low
#> D:F    No concerns          Very low
#> D:G Major concerns          Very low
#> D:H Major concerns          Very low
#> D:I Major concerns          Very low
#> E:F    No concerns          Very low
#> E:G Major concerns          Very low
#> E:H Major concerns          Very low
#> E:I  Some concerns          Very low
#> F:G Major concerns          Very low
#> F:H Major concerns          Very low
#> F:I  Some concerns          Very low
#> G:H Major concerns          Very low
#> G:I Major concerns          Very low
#> H:I Major concerns          Very low

## other CINeMA rules for within-study bias
RESULT.F2 <- GRADE_table(
  study.CM1,
  nmt = nmt1,
  rob = assess$ROB,
  ind = assess$IND,
  report.bias = 0,
  clinical.effect.size = 1.25,
  bias.rule = "majority"
)

## Bayesian: only bmt is needed (study.CM still comes from netmeta)
set.seed(1)
bmt1 <- model_gemtc(
  data = ldt1,
  id.treatments = trt1,
  reference = "A",
  outcome = "HR",
  mtc.n.adapt = 500, mtc.n.iter = 100, mtc.thin = 2
)
#> Compiling model graph
#>    Resolving undeclared variables
#>    Allocating nodes
#> Graph information:
#>    Fully observed stochastic nodes: 34
#>    Unobserved stochastic nodes: 43
#>    Total graph size: 642
#> 
#> Initializing model
#> 

RESULT.B1 <- GRADE_table(
  study.CM1,
  bmt = bmt1,
  rob = assess$ROB,
  ind = assess$IND,
  report.bias = RB.comp1,
  clinical.effect.size = 1.25,
  nodesplit.args = list(n.adapt = 500, n.iter = 1000, thin = 2)
)
#> Compiling model graph
#>    Resolving undeclared variables
#>    Allocating nodes
#> Graph information:
#>    Fully observed stochastic nodes: 34
#>    Unobserved stochastic nodes: 44
#>    Total graph size: 856
#> 
#> Initializing model
#> 
#> Compiling model graph
#>    Resolving undeclared variables
#>    Allocating nodes
#> Graph information:
#>    Fully observed stochastic nodes: 34
#>    Unobserved stochastic nodes: 44
#>    Total graph size: 856
#> 
#> Initializing model
#> 
#> Compiling model graph
#>    Resolving undeclared variables
#>    Allocating nodes
#> Graph information:
#>    Fully observed stochastic nodes: 34
#>    Unobserved stochastic nodes: 44
#>    Total graph size: 856
#> 
#> Initializing model
#> 
#> Compiling model graph
#>    Resolving undeclared variables
#>    Allocating nodes
#> Graph information:
#>    Fully observed stochastic nodes: 34
#>    Unobserved stochastic nodes: 44
#>    Total graph size: 856
#> 
#> Initializing model
#> 
#> Compiling model graph
#>    Resolving undeclared variables
#>    Allocating nodes
#> Graph information:
#>    Fully observed stochastic nodes: 34
#>    Unobserved stochastic nodes: 44
#>    Total graph size: 856
#> 
#> Initializing model
#> 
#> Compiling model graph
#>    Resolving undeclared variables
#>    Allocating nodes
#> Graph information:
#>    Fully observed stochastic nodes: 34
#>    Unobserved stochastic nodes: 43
#>    Total graph size: 642
#> 
#> Initializing model
#> 
```
