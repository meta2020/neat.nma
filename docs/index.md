# neat.nma

**neat.nma** is a set of wrappers and plotting tools for network
meta-analysis (NMA). It fits the same network with

- a **frequentist** model (wrapper of
  [`netmeta::netmeta()`](https://rdrr.io/pkg/netmeta/man/netmeta.html)),
  and
- a **Bayesian** model (wrapper of
  [`gemtc::mtc.run()`](https://rdrr.io/pkg/gemtc/man/mtc.run.html), via
  JAGS),

and turns the results into publication-ready output: forest plots with
effect tables and SUCRA, a network graph coloured by SUCRA,
comparison-adjusted funnel plots, study-contribution matrices,
risk-of-bias bar charts, and a certainty-of-evidence table and plot with
the CINeMA rules. Every function after the model step accepts either
model, or both.

| Step | Function |
|----|----|
| Frequentist NMA | [`model_netmeta()`](https://meta2020.github.io/neat.nma/reference/model_netmeta.md), or [`from_netmeta()`](https://meta2020.github.io/neat.nma/reference/from_netmeta.md) for a fitted `netmeta` object |
| Bayesian NMA | [`model_gemtc()`](https://meta2020.github.io/neat.nma/reference/model_gemtc.md), or [`from_gemtc()`](https://meta2020.github.io/neat.nma/reference/from_gemtc.md) for a fitted `gemtc` result |
| Ranking (SUCRA, P-score) | [`SUCRA()`](https://meta2020.github.io/neat.nma/reference/SUCRA.md) |
| Forest plot + effect table (+ SUCRA) | [`forest_table_plot()`](https://meta2020.github.io/neat.nma/reference/forest_table_plot.md), [`forest_SUCRA_plot()`](https://meta2020.github.io/neat.nma/reference/forest_SUCRA_plot.md) |
| Network graph + SUCRA | [`net_score_plot()`](https://meta2020.github.io/neat.nma/reference/net_score_plot.md) |
| Comparison-adjusted funnel plot | [`funnel_plot()`](https://meta2020.github.io/neat.nma/reference/funnel_plot.md) |
| Study contribution matrix | [`studyCM_matrix()`](https://meta2020.github.io/neat.nma/reference/studyCM_matrix.md) |
| Risk of bias / indirectness by comparison | [`RoB_plot()`](https://meta2020.github.io/neat.nma/reference/RoB_plot.md) |
| Certainty of evidence (CINeMA) | [`GRADE_table()`](https://meta2020.github.io/neat.nma/reference/GRADE_table.md), [`GRADE_plot()`](https://meta2020.github.io/neat.nma/reference/GRADE_plot.md) |

## Installation

The package is not on CRAN. Install the development version from GitHub:

``` r

# install.packages("remotes")
remotes::install_github("meta2020/neat.nma", upgrade = FALSE)
```

The Bayesian model needs [JAGS](https://mcmc-jags.sourceforge.io/) (\>=
4.0) installed on your computer; the R packages `gemtc` and `rjags` are
installed automatically.

## Example data

The package ships with an example network, `dat_d`, of 17 two-arm
studies comparing 9 treatments (A–I) on a time-to-event outcome (number
of events and exposure time per arm), and `assess`, the study-level
risk-of-bias (`ROB`) and indirectness (`IND`) judgements for the same 17
studies (1 = low / no concerns, 2 = some concerns, 3 = high / major
concerns).

``` r

library(neat.nma)

data(dat_d)
ldt1 <- dat_d$ldt1   # arm-level data, long format
trt1 <- dat_d$trt1   # treatment ids and labels

head(ldt1)
#>   study treatment responders exposure
#> 1 Ful20         E        114       35
#> 2 Ful20         H        131       35
#> 3 Ras20         E         29       94
#> 4 Ras20         I         20       94
#> 5 Rat20         E         10      121
#> 6 Rat20         I         21      124
trt1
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

## keep the treatment and study order as given
trt1$description <- factor(trt1$description, trt1$description)
ldt1$study <- factor(ldt1$study, unique(ldt1$study))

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

The outcome is analysed as a hazard ratio (`outcome = "HR"`, columns
`responders` and `exposure`); the reference treatment is `A`. For mean
differences use `outcome = "MD"` (columns `sampleSize`, `mean`,
`std.dev`), and for odds or risk ratios `outcome = "OR"` or `"RR"`
(columns `responders`, `sampleSize`).

## 1. Frequentist network meta-analysis

``` r

nmt1 <- model_netmeta(
  data          = ldt1,
  id.treatments = trt1,
  reference     = "A",
  outcome       = "HR"
)

## random-effects estimates vs the reference (HR, 95% CI)
round(exp(cbind(
  HR    = nmt1$TE.random[, "A"],
  lower = nmt1$lower.random[, "A"],
  upper = nmt1$upper.random[, "A"]
)), 2)
#>     HR lower upper
#> A 1.00  1.00  1.00
#> B 1.11  0.66  1.87
#> C 4.87  1.05 22.70
#> D 2.87  0.63 13.00
#> E 2.72  0.72 10.26
#> F 2.60  0.58 11.62
#> G 3.45  0.48 24.87
#> H 3.13  0.59 16.54
#> I 4.62  1.03 20.71

## heterogeneity and inconsistency
c(tau2 = nmt1$tau2, I2 = nmt1$I2, Q = nmt1$Q, p.Q = nmt1$pval.Q)
#>         tau2           I2            Q          p.Q 
#> 2.468372e-01 7.772396e-01 4.040216e+01 6.423927e-06
```

[`model_netmeta()`](https://meta2020.github.io/neat.nma/reference/model_netmeta.md)
also takes the output of
[`meta::pairwise()`](https://rdrr.io/pkg/meta/man/pairwise.html),
contrast-level data (`TE`, `seTE`, `treat1`, `treat2`, `studlab`), or a
fitted `netmeta` object; further arguments go to
[`netmeta::netmeta()`](https://rdrr.io/pkg/netmeta/man/netmeta.html). A
model fitted with `netmeta()` yourself can be used with
[`from_netmeta()`](https://meta2020.github.io/neat.nma/reference/from_netmeta.md).

All eight treatments have a hazard ratio above 1 compared with A,
i.e. more events than A; the 95% confidence interval excludes 1 only for
C and I. Between-study heterogeneity is substantial (I² = 78%, τ² =
0.25), so the random-effects estimates are used throughout.

## 2. Bayesian network meta-analysis

``` r

set.seed(1)
bmt1 <- model_gemtc(
  data          = ldt1,
  id.treatments = trt1,
  reference     = "A",
  outcome       = "HR",
  mtc.n.adapt = 5000, mtc.n.iter = 10000, mtc.thin = 20
)
```

[`model_gemtc()`](https://meta2020.github.io/neat.nma/reference/model_gemtc.md)
takes long (arm-level), wide (`pairwise()` output) or contrast-level
data; further arguments go to
[`gemtc::mtc.model()`](https://rdrr.io/pkg/gemtc/man/mtc.model.html),
e.g. `linearModel = "fixed"`. A result of
[`gemtc::mtc.run()`](https://rdrr.io/pkg/gemtc/man/mtc.run.html) can be
used with
[`from_gemtc()`](https://meta2020.github.io/neat.nma/reference/from_gemtc.md).

``` r

## posterior HR (95% credible interval) vs the reference
re <- bmt1$relative.effect$summaries
round(exp(cbind(
  HR    = re$statistics[, "Mean"],
  lower = re$quantiles[, "2.5%"],
  upper = re$quantiles[, "97.5%"]
)), 2)
#>         HR lower upper
#> d.A.B 1.11  0.64  2.09
#> d.A.C 5.08  0.95 31.38
#> d.A.D 3.02  0.55 16.79
#> d.A.E 2.81  0.64 12.41
#> d.A.F 2.66  0.50 15.87
#> d.A.G 3.76  0.34 38.04
#> d.A.H 3.28  0.48 23.09
#> d.A.I 4.82  0.86 25.48
```

## 3. Treatment ranking

[`SUCRA()`](https://meta2020.github.io/neat.nma/reference/SUCRA.md)
works with either model: from the posterior rank probabilities
(Bayesian), or from simulated rank probabilities or P-scores
(frequentist).

``` r

sucra1 <- SUCRA(bmt1)                       # Bayesian SUCRA
pscore1 <- SUCRA(nmt1, method = "P-score")  # frequentist P-score

merge(sucra1, pscore1, by = c("id", "treatment"), suffixes = c(".bayes", ".pscore"))
#>   id treatment sucra.bayes sucra.pscore
#> 1  A        AA       0.882        0.894
#> 2  B        BB       0.840        0.848
#> 3  C        CC       0.192        0.181
#> 4  D        DD       0.479        0.482
#> 5  E        EE       0.534        0.530
#> 6  F        FF       0.559        0.554
#> 7  G        GG       0.376        0.388
#> 8  H        HH       0.438        0.434
#> 9  I        II       0.200        0.188
```

The Bayesian posterior estimates are close to the frequentist ones (MCMC
results vary slightly from run to run). With lower hazard being better,
AA ranks first (SUCRA = 0.882), followed by BB, while CC and II rank
last.

## 4. Forest plots

Bayesian (95% credible interval, grey) and frequentist (95% confidence
interval, black; 95% prediction interval, light grey) estimates side by
side:

``` r

forest_table_plot(
  bmt   = bmt1,
  nmt   = nmt1,
  x.lab = "Hazard ratio vs AA",
  x1 = 0, x2 = 50,
  title.size = 12, text.size = 4, digits = 2
)
```

![](reference/figures/README-forest-all-1.png)

Give only `bmt` or only `nmt` for one model, `prediction = FALSE` to
drop the prediction interval, and `show.sucra = TRUE` to add the SUCRA
column. Titles, colours, line widths and point shapes and sizes can be
changed (see
[`?forest_table_plot`](https://meta2020.github.io/neat.nma/reference/forest_table_plot.md)).
Bayesian estimates with SUCRA:

``` r

forest_table_plot(
  bmt   = bmt1,
  sucra = sucra1,
  show.sucra = TRUE,
  x.lab = "Hazard ratio vs AA",
  x1 = 0, x2 = 40,
  digits = 2,
  title.size = 12, text.size = 4
)
```

![](reference/figures/README-forest-sucra-1.png)

[`forest_SUCRA_plot()`](https://meta2020.github.io/neat.nma/reference/forest_SUCRA_plot.md)
is a shortcut for the same plot.

## 5. Network graph with SUCRA

Node colour shows the SUCRA of each treatment; edge width is
proportional to the number of studies.

``` r

net_score_plot(
  nmt1, sucra1,
  lab = trt1$description,
  scl = 1.1, ofs = 0,
  font.size = 1, pos = 0.5,
  title.size = 10, sucra.text.size = 4,
  font.family = "sans",
  labels = ""
)
```

![](reference/figures/README-net-score-1.png)

## 6. Comparison-adjusted funnel plot

``` r

funnel_plot(
  nmt1,
  font.size = 10, text.size = 4,
  text.x.position = 0,
  x1 = -1, x2 = 3,
  cap = "HR"
)
```

![](reference/figures/README-funnel-1.png)

The points are each study’s effect centred at its comparison-specific
estimate; the shaded areas are the 95% and 99% pseudo-confidence
regions. The funnel is roughly symmetric and Egger’s test shows no
evidence of small-study effects. The points can be changed with
`point.size`, `point.shape` and `point.color`, e.g.
`funnel_plot(..., point.size = 2, point.shape = 16, point.color = "black")`.

## 7. Study contributions, risk of bias and indirectness

The contribution matrix gives the percentage contribution of each study
to each network estimate, for all pairs of treatments. For a Bayesian
model use `studyCM_matrix(bmt1)`.

``` r

study.CM1 <- studyCM_matrix(nmt1)
round(study.CM1[1:6, 1:8], 1)
#>     Ful20 Ras20 Rat20 Rus20 Bar20 Hel20 Pie20 Her20
#> A:B     0   0.0   0.0     0   0.0   0.0   0.0  23.9
#> A:C     0   0.0   0.0     0   0.0   0.0  33.3   8.0
#> A:D     0   1.2   1.0     0   2.3   4.5  30.3   7.2
#> A:E     0   0.0   0.0     0   0.0   0.0  50.0  11.9
#> A:F     0   3.9   3.3     0   7.1  15.3  28.8   6.9
#> A:G    25   0.0   0.0    25   0.0   0.0  25.0   6.0
```

Risk of bias (top) and indirectness (bottom) of each network estimate:
each bar is split by the contributing studies, coloured by their
judgement (green = low, yellow = some concerns, red = high).

``` r

RoB_plot(study.CM1, assess$ROB, lab.size = 10)
```

![](reference/figures/README-rob-1.png)

``` r

RoB_plot(study.CM1, assess$IND, lab.size = 10)
```

![](reference/figures/README-ind-1.png)

## 8. Certainty of evidence (CINeMA)

[`GRADE_table()`](https://meta2020.github.io/neat.nma/reference/GRADE_table.md)
rates each comparison on the six CINeMA domains with the rules of the
[CINeMA](https://cinema.ispm.unibe.ch/) web application: within-study
bias and indirectness (study judgements weighted by the contribution
matrix; `bias.rule = "average"`, `"majority"` or `"highest"`), reporting
bias, imprecision, heterogeneity and incoherence (judged against the
clinically important effect; node-splitting and the design-by-treatment
test). The overall rating starts at High and goes down one level for
each “Some concerns” or “Suspected” and two for each “Major concerns”
(the CINeMA paper’s guidance; review it, the domains are not strictly
additive).

Here no comparison is suspected of reporting bias, and a hazard ratio of
1.25 is taken as the clinically important effect.

``` r

RESULT.F1 <- GRADE_table(
  study.CM1, nmt = nmt1,
  rob = assess$ROB, ind = assess$IND,
  report.bias = 0,                 # 1 = suspected, 0 = undetected; one value or one per comparison
  clinical.effect.size = 1.25
)

RESULT.B1 <- GRADE_table(
  study.CM1, bmt = bmt1,
  rob = assess$ROB, ind = assess$IND,
  report.bias = 0,
  clinical.effect.size = 1.25,
  nodesplit.args = list(n.adapt = 5000, n.iter = 10000, thin = 20)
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

## confidence ratings, frequentist and Bayesian
lv <- c("High", "Moderate", "Low", "Very low")
rbind(
  Freq  = table(factor(RESULT.F1$GRADE[, "Confidence rating"], levels = lv)),
  Bayes = table(factor(RESULT.B1$GRADE[, "Confidence rating"], levels = lv))
)
#>       High Moderate Low Very low
#> Freq     0        0   0       36
#> Bayes    0        0   0       36

head(RESULT.F1$GRADE)
#>     Within-study bias Reporting bias Indirectness    Imprecision  Heterogeneity
#> A:B    Major concerns     Undetected  No concerns Major concerns    No concerns
#> A:C     Some concerns     Undetected  No concerns    No concerns Major concerns
#> A:D     Some concerns     Undetected  No concerns Major concerns    No concerns
#> A:E     Some concerns     Undetected  No concerns Major concerns    No concerns
#> A:F     Some concerns     Undetected  No concerns Major concerns    No concerns
#> A:G     Some concerns     Undetected  No concerns Major concerns    No concerns
#>        Incoherence Confidence rating
#> A:B Major concerns          Very low
#> A:C Major concerns          Very low
#> A:D Major concerns          Very low
#> A:E Major concerns          Very low
#> A:F Major concerns          Very low
#> A:G Major concerns          Very low
```

``` r

GRADE_plot(RESULT.F1, treatments = trt1, title = "Frequentist NMA", font.family = "sans")
```

![](reference/figures/README-grade-plot-freq-1.png)

``` r

GRADE_plot(RESULT.B1, treatments = trt1, title = "Bayesian NMA", font.family = "sans")
```

![](reference/figures/README-grade-plot-bayes-1.png)

## References

- Rücker G, et al. netmeta: Network meta-analysis using frequentist
  methods. R package. <https://CRAN.R-project.org/package=netmeta>
- van Valkenhoef G, Kuiper J. gemtc: Network meta-analysis using
  Bayesian methods. R package.
  <https://CRAN.R-project.org/package=gemtc>
- Salanti G, Ades AE, Ioannidis JPA. Graphical methods and numerical
  summaries for presenting results from multiple-treatment
  meta-analysis. *J Clin Epidemiol* 2011;64:163–171.
- Rücker G, Schwarzer G. Ranking treatments in frequentist network
  meta-analysis works without resampling methods. *BMC Med Res Methodol*
  2015;15:58.
- Nikolakopoulou A, et al. CINeMA: An approach for assessing confidence
  in the results of a network meta-analysis. *PLoS Med*
  2020;17:e1003082.
- Papakonstantinou T, et al. CINeMA: Software for semiautomated
  assessment of the confidence in the results of network meta-analysis.
  *Campbell Syst Rev* 2020;16:e1080.
