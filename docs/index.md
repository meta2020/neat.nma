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
effect tables, forest plots with SUCRA, a network graph coloured by
SUCRA, comparison-adjusted funnel plots, study-contribution matrices,
risk-of-bias bar charts, and a CINeMA/GRADE-type certainty table and
plot.

| Step | Function |
|----|----|
| Frequentist NMA | [`model_netmeta()`](https://meta2020.github.io/neat.nma/reference/model_netmeta.md) |
| Bayesian NMA | [`model_gemtc()`](https://meta2020.github.io/neat.nma/reference/model_gemtc.md) |
| Ranking (Bayesian) | [`SUCRA()`](https://meta2020.github.io/neat.nma/reference/SUCRA.md) |
| Forest plot + effect table | [`forest_table_plot()`](https://meta2020.github.io/neat.nma/reference/forest_table_plot.md) |
| Forest plot + SUCRA | [`forest_SUCRA_plot()`](https://meta2020.github.io/neat.nma/reference/forest_SUCRA_plot.md) |
| Network graph + SUCRA | [`net_score_plot()`](https://meta2020.github.io/neat.nma/reference/net_score_plot.md) |
| Comparison-adjusted funnel plot | [`funnel_plot()`](https://meta2020.github.io/neat.nma/reference/funnel_plot.md) |
| Study contribution matrix | [`studyCM_matrix()`](https://meta2020.github.io/neat.nma/reference/studyCM_matrix.md) |
| Risk of bias / indirectness by comparison | [`RoB_plot()`](https://meta2020.github.io/neat.nma/reference/RoB_plot.md) |
| Certainty of evidence | [`GRADE_table()`](https://meta2020.github.io/neat.nma/reference/GRADE_table.md), [`GRADE_plot()`](https://meta2020.github.io/neat.nma/reference/GRADE_plot.md) |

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

The outcome is analysed as a hazard ratio (`outcome = "HR"`); the
reference treatment is `A`. For mean differences use `outcome = "MD"`
(columns `n`, `mean`, `sd`), and for risk ratios `outcome = "RR"`
(columns `responders`, `n`).

## 1. Frequentist network meta-analysis

``` r

nmt1 <- model_netmeta(
  long.data     = ldt1,
  treatment     = ldt1$treatment,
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

All eight treatments have a hazard ratio above 1 compared with A,
i.e. more events than A; the 95% confidence interval excludes 1 only for
C and I. Between-study heterogeneity is substantial (I² = 78%, τ² =
0.25), so the random-effects estimates are used throughout.

## 2. Bayesian network meta-analysis

``` r

set.seed(1)
bmt1 <- model_gemtc(
  long.data     = ldt1,
  id.treatments = trt1,
  reference     = "A",
  outcome       = "HR",
  mtc.n.adapt = 5000, mtc.n.iter = 10000, mtc.thin = 20
)
```

``` r

## posterior HR (95% credible interval) vs the reference
re <- bmt1$relative.effect$summaries
round(exp(cbind(
  HR    = re$statistics[, "Mean"],
  lower = re$quantiles[, "2.5%"],
  upper = re$quantiles[, "97.5%"]
)), 2)
#>         HR lower upper
#> d.A.B 1.11  0.61  2.05
#> d.A.C 5.06  0.93 30.53
#> d.A.D 2.97  0.59 15.98
#> d.A.E 2.78  0.64 11.85
#> d.A.F 2.70  0.53 15.24
#> d.A.G 3.43  0.34 39.01
#> d.A.H 3.14  0.48 23.64
#> d.A.I 4.74  0.87 24.69

## treatment ranking (SUCRA)
sucra1 <- SUCRA(bmt1)
sucra1
#>   id treatment sucra
#> 1  A        AA 0.887
#> 2  B        BB 0.843
#> 3  C        CC 0.189
#> 4  D        DD 0.478
#> 5  E        EE 0.523
#> 6  F        FF 0.538
#> 7  G        GG 0.400
#> 8  H        HH 0.442
#> 9  I        II 0.199
```

The Bayesian posterior estimates are close to the frequentist ones (MCMC
results vary slightly from run to run). With lower hazard being better,
AA ranks first (SUCRA = 0.887), followed by BB, while CC and II rank
last.

## 3. Forest plots

Bayesian (B.HR, 95% credible interval) and frequentist (F.HR, 95%
confidence interval; 95% prediction interval in blue) estimates side by
side:

``` r

forest_table_plot(
  type  = "all",
  bmt   = bmt1,
  nmt   = nmt1,
  x.lab = "Hazard ratio vs AA",
  x1 = 0, x2 = 50,
  title.size = 12, text.size = 4, digits = 2
)
```

![](reference/figures/README-forest-all-1.png)

Bayesian estimates with SUCRA:

``` r

forest_SUCRA_plot(
  bmt   = bmt1,
  sucra = sucra1,
  x.lab = "Hazard ratio vs AA",
  x1 = 0, x2 = 40,
  digits = 2,
  title.size = 12, table.text.size = 4, sucra.text.size = 4,
  labels = NULL,
  plot.scale = 0.9
)
```

![](reference/figures/README-forest-sucra-1.png)

## 4. Network graph with SUCRA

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

## 5. Comparison-adjusted funnel plot

``` r

trt1$label <- paste0(trt1$id, "-", trt1$description)
ldt1$label <- factor(ldt1$treatment, labels = trt1$label)

nmt.lab1 <- model_netmeta(
  long.data     = ldt1[, -2],
  treatment     = ldt1$label,
  id.treatments = trt1,
  reference     = trt1$label[1],
  outcome       = "HR"
)

funnel_plot(
  nmt.lab1,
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
evidence of small-study effects.

## 6. Study contributions, risk of bias and indirectness

The contribution matrix gives the percentage contribution of each study
to each network estimate.

``` r

comps1 <- NULL
for (i in 1:(length(trt1$id) - 1)) {
  comps1 <- c(comps1, paste0(trt1$id[i], ":", trt1$id[-(1:i)]))
}

study.CM1 <- studyCM_matrix(comps1, nmt1)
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

## 7. Certainty of evidence (GRADE / CINeMA)

[`GRADE_table()`](https://meta2020.github.io/neat.nma/reference/GRADE_table.md)
rates each comparison on within-study bias, reporting bias,
indirectness, imprecision, heterogeneity and incoherence. Here no
comparison is suspected of reporting bias, and a hazard ratio of 1.25 is
taken as the clinically important effect.

``` r

RB.comp1 <- rep(0, nrow(study.CM1))  # reporting bias: 1 = suspected, 0 = not

RESULT.F1 <- GRADE_table(
  study.CM1, bmt = bmt1, nmt = nmt1,
  rob = assess$ROB, ind = assess$IND,
  report.bias = RB.comp1,
  effect.size = "ratio", clinical.effect.size = 1.25,
  model = "Freq"
)

RESULT.B1 <- GRADE_table(
  study.CM1, bmt = bmt1, nmt = nmt1,
  rob = assess$ROB, ind = assess$IND,
  report.bias = RB.comp1,
  effect.size = "ratio", clinical.effect.size = 1.25,
  model = "Bayes"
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
rbind(
  Freq  = table(factor(RESULT.F1$GRADE[, "Confidence rating"],
                       levels = c("High", "Moderate", "Low", "Very low"))),
  Bayes = table(factor(RESULT.B1$GRADE[, "Confidence rating"],
                       levels = c("High", "Moderate", "Low", "Very low")))
)
#>       High Moderate Low Very low
#> Freq     1       12  23        0
#> Bayes    0       12  24        0

head(RESULT.F1$GRADE)
#>     Within-study bias Reporting bias Indirectness    Imprecision Heterogeneity
#> A:B    Major concerns     Undetected  No concerns    No concerns Some concerns
#> A:C     Some concerns     Undetected  No concerns    No concerns   No concerns
#> A:D     Some concerns     Undetected  No concerns    No concerns   No concerns
#> A:E     Some concerns     Undetected  No concerns    No concerns Some concerns
#> A:F     Some concerns     Undetected  No concerns    No concerns Some concerns
#> A:G     Some concerns     Undetected  No concerns Major concerns   No concerns
#>        Incoherence Confidence rating
#> A:B Not applicable               Low
#> A:C Not applicable          Moderate
#> A:D Not applicable          Moderate
#> A:E Not applicable          Moderate
#> A:F Not applicable          Moderate
#> A:G Not applicable               Low
```

Most of the 36 comparisons are rated low or moderate confidence, mainly
because of within-study bias, imprecision and heterogeneity.

``` r

GRADE_plot(RESULT.F1, font.size = 4, lab.size = 12, font.family = "sans")
```

![](reference/figures/README-grade-plot-freq-1.png)

``` r

GRADE_plot(RESULT.B1, font.size = 4, lab.size = 12, font.family = "sans")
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
- Nikolakopoulou A, et al. CINeMA: An approach for assessing confidence
  in the results of a network meta-analysis. *PLoS Med*
  2020;17:e1003082.
