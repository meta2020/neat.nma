# Package index

## Models

Fit frequentist and Bayesian network meta-analyses.

- [`model_netmeta()`](https://meta2020.github.io/neat.nma/reference/model_netmeta.md)
  : Frequentist net-meta model
- [`model_gemtc()`](https://meta2020.github.io/neat.nma/reference/model_gemtc.md)
  : Bayesian net-meta model
- [`from_netmeta()`](https://meta2020.github.io/neat.nma/reference/from_netmeta.md)
  : Use a netmeta object fitted elsewhere
- [`from_gemtc()`](https://meta2020.github.io/neat.nma/reference/from_gemtc.md)
  : Use a gemtc model run elsewhere
- [`SUCRA()`](https://meta2020.github.io/neat.nma/reference/SUCRA.md) :
  SUCRA from Bayesian or frequentist models

## Contribution matrix and GRADE

Study contributions to each network estimate and confidence ratings.

- [`studyCM_matrix()`](https://meta2020.github.io/neat.nma/reference/studyCM_matrix.md)
  : Contribution matrix of a network meta-analysis
- [`GRADE_table()`](https://meta2020.github.io/neat.nma/reference/GRADE_table.md)
  [`print(`*`<GRADE_table>`*`)`](https://meta2020.github.io/neat.nma/reference/GRADE_table.md)
  : GRADE table (CINeMA)

## Plots

- [`forest_table_plot()`](https://meta2020.github.io/neat.nma/reference/forest_table_plot.md)
  : Forest-table plot of net-meta model for MD, HR, RR, and OR
- [`forest_SUCRA_plot()`](https://meta2020.github.io/neat.nma/reference/forest_SUCRA_plot.md)
  : Forest-SUCRA plot of net-meta model
- [`net_score_plot()`](https://meta2020.github.io/neat.nma/reference/net_score_plot.md)
  : Network and SUCRA plots
- [`funnel_plot()`](https://meta2020.github.io/neat.nma/reference/funnel_plot.md)
  : Funnel plot from frequentist net-meta
- [`RoB_plot()`](https://meta2020.github.io/neat.nma/reference/RoB_plot.md)
  : Risk of bias bar plot
- [`GRADE_plot()`](https://meta2020.github.io/neat.nma/reference/GRADE_plot.md)
  : GRADE plot

## Data

- [`dat_d`](https://meta2020.github.io/neat.nma/reference/dat_d.md) :
  Example network meta-analysis data with a hazard-ratio outcome
- [`assess`](https://meta2020.github.io/neat.nma/reference/assess.md) :
  Example study-level risk of bias and indirectness assessments
