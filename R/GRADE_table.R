##
## helpers (not exported)
##

## key for a comparison, the same in either orientation ("A:B" == "B:A")
.comp_key <- function(a, b) ifelse(a < b, paste(a, b, sep = ":"), paste(b, a, sep = ":"))

## the two treatments of comparisons written "t1:t2"
.comp_split <- function(comp, sep = ":") {
  parts <- strsplit(comp, sep, fixed = TRUE)
  ok <- vapply(parts, length, integer(1)) == 2
  if (!all(ok)) {
    stop("Comparisons must be written \"t1", sep, "t2\" (row names of `study.CM`); not: ",
      paste(comp[!ok], collapse = ", "),
      call. = FALSE
    )
  }
  list(t1 = vapply(parts, `[`, "", 1), t2 = vapply(parts, `[`, "", 2))
}

## input checks ------------------------------------------------------------------

## study ratings (rob, ind): 1/2/3, or the labels "low"/"some"/"high"
.check_rating <- function(x, arg, n) {
  if (is.data.frame(x)) x <- x[[1]]
  if (is.factor(x)) x <- as.character(x)
  if (is.character(x)) {
    lx <- tolower(trimws(x))
    num <- suppressWarnings(as.numeric(lx))
    num[is.na(num) & grepl("^low", lx)] <- 1
    num[is.na(num) & grepl("^some|^moderate|^unclear", lx)] <- 2
    num[is.na(num) & grepl("^high|^major|^serious", lx)] <- 3
    bad <- is.na(num) & !is.na(x)
    if (any(bad)) {
      stop("`", arg, "` has values that are not 1/2/3 or \"low\"/\"some concerns\"/\"high\": ",
        paste(unique(x[bad]), collapse = ", "),
        call. = FALSE
      )
    }
    x <- num
  }
  if (!is.numeric(x) && !is.logical(x)) stop("`", arg, "` must be numeric (1, 2, 3).", call. = FALSE)
  x <- as.numeric(x)
  if (length(x) != n) {
    stop("`", arg, "` needs one value per study: ", n, " (the columns of `study.CM`), not ", length(x), ".", call. = FALSE)
  }
  if (anyNA(x)) stop("`", arg, "` has missing values (studies ", paste(which(is.na(x)), collapse = ", "), ").", call. = FALSE)
  if (!all(x %in% 1:3)) {
    stop("`", arg, "` must be 1 (low), 2 (some concerns) or 3 (high); found: ",
      paste(sort(unique(x[!x %in% 1:3])), collapse = ", "),
      call. = FALSE
    )
  }
  x
}

## reporting bias per comparison: 0/1, TRUE/FALSE, or "undetected"/"suspected";
## a single value is used for every comparison
.check_report_bias <- function(x, n) {
  if (is.factor(x)) x <- as.character(x)
  if (is.character(x)) {
    lx <- tolower(trimws(x))
    num <- suppressWarnings(as.numeric(lx))
    num[is.na(num) & grepl("^(undetected|no|none)", lx)] <- 0
    num[is.na(num) & grepl("^(suspected|yes)", lx)] <- 1
    bad <- is.na(num) & !is.na(x)
    if (any(bad)) {
      stop("`report.bias` has values that are not 0/1 or \"undetected\"/\"suspected\": ",
        paste(unique(x[bad]), collapse = ", "),
        call. = FALSE
      )
    }
    x <- num
  }
  if (!is.numeric(x) && !is.logical(x)) stop("`report.bias` must be 0 (undetected) or 1 (suspected).", call. = FALSE)
  x <- as.numeric(x)
  if (length(x) == 1) x <- rep(x, n)
  if (length(x) != n) {
    stop("`report.bias` needs one value per comparison: ", n, " (the rows of `study.CM`), or a single value; not ",
      length(x), ".",
      call. = FALSE
    )
  }
  if (anyNA(x)) stop("`report.bias` has missing values (comparisons ", paste(which(is.na(x)), collapse = ", "), ").", call. = FALSE)
  if (!all(x %in% 0:1)) stop("`report.bias` must be 0 (undetected) or 1 (suspected).", call. = FALSE)
  x
}

##
## CINeMA rules (https://github.com/tpapak/cinema, webapp/app/scripts), on the
## analysis scale: the clinically important effects are -set and set (for
## ratios set = log(ratio), as CINeMA's bounds 1/ratio and ratio), the null is 0.
##

## number of times an interval [il, ih] crosses the zone [zl, zh]
## (numberOfCrosses in Imprecision/Rules.purs and Heterogeneity/Nodes.purs)
.n_cross <- function(il, ih, zl, zh) {
  in.zone <- il > zl & ih < zh
  t1 <- zl - ih
  t2 <- zh - il
  d1 <- zl - il
  d2 <- zh - ih
  ifelse(in.zone, 0, ifelse(t1 * t2 > 0, 0, ifelse(d1 * d2 > 0, 1, ifelse(d2 > 0, 0, 2))))
}

##
## IMPRECISION (Imprecision/Rules.purs): crosses of the CI with the zone between
## the null and the clinically important effect on the side opposite to the
## estimate; no concerns if the CI lies within (-set, set).
## 1 no concerns (0 crosses), 2 some concerns (1), 3 major concerns (2)
##
imp <- function(set, low, up, est = (low + up) / 2) {
  zl <- ifelse(est > 0, -set, 0)
  zh <- ifelse(est < 0, set, 0)
  ifelse(low > -set & up < set, 0, .n_cross(low, up, zl, zh)) + 1
}

##
## HETEROGENEITY (jointCrosses and ruleLevel in Heterogeneity/Nodes.purs): the
## crosses of the CI and of the prediction interval, then
##             PI: 0  1  2 crosses
##   CI 0 crosses   1  2  3
##   CI 1 crosses      1  2
##   CI 2 crosses         1
## A missing PI (no heterogeneity) is the CI, as in CINeMA.
##
heter <- function(set, low1, up1, low2, up2, est = (low1 + up1) / 2) {
  no.pi <- is.na(low2) | is.na(up2)
  low2[no.pi] <- low1[no.pi]
  up2[no.pi] <- up1[no.pi]
  in.zone <- low1 > -set & up1 < set
  zl <- ifelse(est < 0, 0, -set)
  zh <- ifelse(est > 0, 0, set)
  ci <- ifelse(in.zone, 0, .n_cross(low1, up1, zl, zh))
  pr <- ifelse(in.zone, .n_cross(low2, up2, -set, set), .n_cross(low2, up2, zl, zh))
  tab <- rbind(c(1, 2, 3), c(1, 1, 2), c(1, 1, 1)) ## CINeMA's 0 (impossible) cells set to 1
  out <- rep(NA_real_, length(ci))
  ok <- !is.na(ci) & !is.na(pr)
  out[ok] <- tab[cbind(ci[ok] + 1, pr[ok] + 1)]
  out
}

##
## INCOHERENCE (getRuleJudgement in inconsistency/incoherence/update.js)
## - direct and indirect evidence (node-splitting): no concerns if p >= 0.10;
##   otherwise compare the direct and indirect CIs over three regions (below
##   -set, between, above set): 3 regions agree -> no, 2 -> some, 0 or 1 -> major
## - direct-only or indirect-only evidence: the design-by-treatment test,
##   p > 0.10 no, 0.05 < p <= 0.10 some, p <= 0.05 major; NA if not estimable
##
incoh <- function(set, p, d.low, d.up, i.low, i.up, global.p = NA, no.global = NA) {
  areas <- function(l, h) cbind(l < -set, l < set & h > -set, h > set)
  mixed <- !is.na(d.low) & !is.na(d.up) & !is.na(i.low) & !is.na(i.up)
  agree <- rowSums(areas(d.low, d.up) == areas(i.low, i.up))
  by.ci <- c(3, 3, 2, 1)[agree + 1]
  glob <- if (is.na(global.p)) no.global else if (global.p > 0.1) 1 else if (global.p > 0.05) 2 else 3
  ifelse(mixed, ifelse(!is.na(p) & p >= 0.1, 1, by.ci), glob)
}

## WITHIN-STUDY BIAS and INDIRECTNESS (rob/netrob/update.js): study ratings
## (1, 2, 3) summarised per comparison by their percentage contributions
.cm_rule <- function(CM, x, rule) {
  switch(rule,
    average = floor(as.vector(CM %*% x) / 100 + 0.5), ## Math.round
    majority = apply(CM, 1, function(w) which.max(vapply(1:3, function(l) sum(w[x == l]), 0))),
    highest = apply(CM, 1, function(w) max(x[w > 1e-8]))
  )
}

## intervals per comparison (t1 vs t2, analysis scale) -------------------------

## frequentist: estimate, 95% CI and 95% PI from netmeta
.freq_intervals <- function(nmt, t1, t2) {
  get <- function(name) {
    m <- nmt[[name]]
    if (is.null(m)) {
      return(rep(NA_real_, length(t1)))
    }
    m[cbind(t1, t2)]
  }
  random <- !isFALSE(nmt$random)
  data.frame(
    est = get(if (random) "TE.random" else "TE.common"),
    low = get(if (random) "lower.random" else "lower.common"),
    up = get(if (random) "upper.random" else "upper.common"),
    pi.low = get("lower.predict"),
    pi.up = get("upper.predict")
  )
}

## Bayesian: posterior median, 95% CrI and 95% prediction interval from the
## posterior draws; the prediction for a new study adds the between-study SD
## (sd.d) to each draw
.bayes_intervals <- function(bmt, t1, t2) {
  run <- bmt$mtc.run
  ids <- as.character(bmt$treatment$id)
  re <- relative.effect(run, ids[1], preserve.extra = TRUE)
  s <- as.matrix(re$samples)
  eff <- function(t) if (t == ids[1]) rep(0, nrow(s)) else s[, paste0("d.", ids[1], ".", t)]
  sd.d <- if ("sd.d" %in% colnames(s)) s[, "sd.d"] else rep(0, nrow(s))

  ## reproducible prediction draws, without changing the user's random seed
  if (exists(".Random.seed", envir = globalenv())) {
    old.seed <- get(".Random.seed", envir = globalenv())
    on.exit(assign(".Random.seed", old.seed, envir = globalenv()))
  }
  set.seed(1)
  z <- stats::rnorm(nrow(s))

  out <- t(mapply(function(a, b) {
    d <- eff(a) - eff(b) ## a vs b, as netmeta's TE[a, b]
    q <- stats::quantile(d, c(0.5, 0.025, 0.975), names = FALSE)
    p <- stats::quantile(d + z * sd.d, c(0.025, 0.975), names = FALSE)
    c(q, p)
  }, t1, t2))
  data.frame(est = out[, 1], low = out[, 2], up = out[, 3], pi.low = out[, 4], pi.up = out[, 5])
}

## design-by-treatment test p-value, as CINeMA: Q.inc.random (random effects)
## or the between-designs Q (common effect); NA if not estimable, with
## attribute no.loops = TRUE when that is because the network has no closed
## loops (0 degrees of freedom between designs)
.dbt_p <- function(nm) {
  dd <- decomp.design(nm, warn = FALSE)
  df.between <- dd$Q.decomp["Between designs", "df"]
  q <- if (!isFALSE(nm$random)) dd$Q.inc.random else dd$Q.decomp["Between designs", , drop = FALSE]
  if (is.null(q) || nrow(q) != 1 || !is.finite(q$pval) || !is.finite(q$df) || q$df <= 0) {
    return(structure(NA_real_, no.loops = isTRUE(df.between == 0)))
  }
  q$pval
}

### GRADE function
########################################################################################################### 3
#' To calculate the GRADE table of a network meta-analysis with the CINeMA
#' rules, from a frequentist (netmeta) or a Bayesian (gemtc) model.
#'
#' @title GRADE table (CINeMA)
#'
#' @description Rates each comparison on the six CINeMA domains with the rules
#' programmed in the CINeMA web application
#' (\url{https://github.com/tpapak/cinema}; Nikolakopoulou et al. 2020,
#' PLoS Med 17:e1003082; Papakonstantinou et al. 2020, Campbell Syst Rev
#' 16:e1080), and gives an overall confidence rating:
#' \describe{
#'   \item{Within-study bias, indirectness}{the study judgements summarised
#'     with the contribution matrix \code{study.CM}: \code{"average"} (scores
#'     1, 2, 3 weighted by the percentage contributions, rounded),
#'     \code{"majority"} (the level with the largest contribution) or
#'     \code{"highest"} (the highest level that contributes).}
#'   \item{Reporting bias}{as given in \code{report.bias}.}
#'   \item{Imprecision}{the 95\% CI (CrI) against the clinically important
#'     effects: no concerns if it stays on the side of the estimate or within
#'     the range of equivalence, some concerns if it crosses the null, major
#'     concerns if it also reaches the clinically important effect on the other
#'     side.}
#'   \item{Heterogeneity}{the 95\% prediction interval compared with the CI:
#'     concerns when the PI crosses more of these limits than the CI does (see
#'     \code{heter()}). For the Bayesian model the PI comes from the posterior
#'     draws, adding the between-study SD.}
#'   \item{Incoherence}{comparisons with direct and indirect evidence: no
#'     concerns if the node-splitting p >= 0.10, otherwise the direct and
#'     indirect CIs compared over three regions (below, within, above the
#'     range of equivalence). Other comparisons: the design-by-treatment test,
#'     p > 0.10 no, 0.05-0.10 some, <= 0.05 major concerns. When the network
#'     has no closed loops the test cannot be computed: "Not assessed", as the
#'     CINeMA web application leaves it for the reviewer (no downgrade;
#'     \code{no.loops = "not assessed"}, default), "Not applicable"
#'     (\code{no.loops = "not applicable"}), or major concerns as in the
#'     CINeMA paper (\code{no.loops = "major"}).}
#' }
#' For ratio outcomes (HR, RR, OR) everything is compared on the log scale,
#' i.e. against \code{log(clinical.effect.size)}, as CINeMA's bounds
#' \code{1/x} and \code{x}.
#'
#' CINeMA itself leaves the overall rating to the reviewer. With
#' \code{rating = "cinema"} the rating follows the guidance of the CINeMA
#' paper: start at High, go down one level for each "Some concerns" or
#' "Suspected", two levels for each "Major concerns", not below Very low. The
#' paper stresses the domains are not strictly additive (e.g. indirectness
#' and incoherence are related), so review the ratings; they can be changed in
#' \code{$GRADE}. \code{rating = "legacy"} keeps the score of earlier
#' versions of this package.
#'
#' @return An object of class \code{"GRADE_table"} (a list; plot it with
#' \code{\link{GRADE_plot}}): \code{GRADE} (the table, one row per comparison
#' of \code{study.CM}), the numeric ratings \code{within.bias},
#' \code{report.bias}, \code{indirectness}, \code{imprecision},
#' \code{heterogeneity}, \code{incoherence} (1 no, 2 some, 3 major concerns),
#' \code{downgrade} (levels down from High), the node-splitting result
#' \code{inconsist}, \code{global.p} (design-by-treatment test), \code{CIs}:
#' the estimates and intervals used, on the effect scale (ratios for HR, RR,
#' OR), and the settings \code{model}, \code{rules}.
#'
#' @importFrom netmeta decomp.design netsplit
#' @importFrom gemtc relative.effect
#' @importFrom stats complete.cases
#'
#' @param study.CM contribution matrix from \code{studyCM_matrix()}; its row
#' names are the comparisons, written \code{"t1:t2"} with treatment ids.
#' @param bmt result of \code{model_gemtc()} or \code{from_gemtc()}; needed for
#' \code{model = "Bayes"}
#' @param nmt result of \code{model_netmeta()} or \code{from_netmeta()}; needed
#' for \code{model = "Freq"}. With \code{model = "Bayes"} it is used, if given,
#' for the design-by-treatment test.
#' @param rob (required) risk of bias of each study, in the order of the
#' columns of \code{study.CM}: 1 low, 2 some concerns, 3 high (the labels
#' \code{"low"}, \code{"some concerns"}, \code{"high"} also work). No missing values.
#' @param ind (required) indirectness of each study, coded as \code{rob}, in
#' the same order
#' @param report.bias (required) reporting bias of each comparison (rows of
#' \code{study.CM}): 0 (or \code{FALSE}, \code{"undetected"}) or 1 (\code{TRUE},
#' \code{"suspected"}); a single value is used for all comparisons
#' @param effect.size \code{"diff"} (MD) or \code{"ratio"} (HR, RR, OR); if NULL,
#' taken from the outcome of the model
#' @param clinical.effect.size (required) the clinically important effect, one
#' number on the natural scale: a ratio > 0 and not 1 (e.g. 1.25; 0.8 gives the
#' same thresholds), or a mean difference other than 0 (e.g. 0.5; its size is used)
#' @param model \code{"Bayes"} or \code{"Freq"}; if NULL, \code{"Bayes"} when
#' \code{bmt} is given, otherwise \code{"Freq"}
#' @param bias.rule how study risk of bias is summarised per comparison:
#' \code{"average"} (default), \code{"majority"} or \code{"highest"}
#' @param ind.rule the same for indirectness; default \code{bias.rule}
#' @param rating overall confidence rating: \code{"cinema"} (default) or
#' \code{"legacy"}; see Details
#' @param imput.global.p use the design-by-treatment test for comparisons
#' without both direct and indirect evidence, as CINeMA (default TRUE); FALSE
#' leaves them "Not assessed"
#' @param no.loops incoherence of the comparisons without both direct and
#' indirect evidence when the network has no closed loops (the
#' design-by-treatment test cannot be computed): \code{"not assessed"}
#' (default, as the CINeMA web application; "Not assessed", no downgrade),
#' \code{"not applicable"} ("Not applicable", no downgrade) or \code{"major"}
#' ("Major concerns", as the CINeMA paper).
#' @param netsplit.method for \code{model = "Freq"}: the node-splitting method
#' of \code{netmeta::netsplit()}; default \code{"Back-calculation"} (SIDE), as
#' CINeMA; \code{"SIDDE"} is the alternative
#' @param nodesplit for \code{model = "Bayes"}: a result of
#' \code{gemtc::mtc.nodesplit()} to use, so it is not run again. If NULL, it is
#' run with the likelihood, link and linear model of \code{bmt}.
#' @param nodesplit.args for \code{model = "Bayes"} when \code{nodesplit} is NULL:
#' a list of further arguments to \code{gemtc::mtc.nodesplit()}, e.g.
#' \code{list(n.adapt = 5000, n.iter = 20000, thin = 10)}.
#'
#' @export
#' @examples
#' data(dat_d)
#' trt1 <- dat_d$trt1
#' ldt1 <- dat_d$ldt1
#'
#' trt1$description <- factor(trt1$description, trt1$description)
#' ldt1$study <- factor(ldt1$study, unique(ldt1$study))
#'
#' nmt1 <- model_netmeta(ldt1, trt1, reference = "A", outcome = "HR")
#'
#' study.CM1 <- studyCM_matrix(nmt1)
#'
#' data(assess)
#' RB.comp1 <- rep(0, nrow(study.CM1)) # 1 Yes, 0 no
#'
#' ## frequentist: only nmt is needed
#' RESULT.F1 <- GRADE_table(
#'   study.CM1,
#'   nmt = nmt1,
#'   rob = assess$ROB,
#'   ind = assess$IND,
#'   report.bias = RB.comp1,
#'   clinical.effect.size = 1.25
#' )
#' RESULT.F1
#'
#' ## other CINeMA rules for within-study bias
#' RESULT.F2 <- GRADE_table(
#'   study.CM1,
#'   nmt = nmt1,
#'   rob = assess$ROB,
#'   ind = assess$IND,
#'   report.bias = 0,
#'   clinical.effect.size = 1.25,
#'   bias.rule = "majority"
#' )
#'
#' ## Bayesian: only bmt is needed (study.CM still comes from netmeta)
#' set.seed(1)
#' bmt1 <- model_gemtc(
#'   data = ldt1,
#'   id.treatments = trt1,
#'   reference = "A",
#'   outcome = "HR",
#'   mtc.n.adapt = 500, mtc.n.iter = 100, mtc.thin = 2
#' )
#'
#' RESULT.B1 <- GRADE_table(
#'   study.CM1,
#'   bmt = bmt1,
#'   rob = assess$ROB,
#'   ind = assess$IND,
#'   report.bias = RB.comp1,
#'   clinical.effect.size = 1.25,
#'   nodesplit.args = list(n.adapt = 500, n.iter = 1000, thin = 2)
#' )
#'
GRADE_table <- function(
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
  no.loops = c("not assessed", "not applicable", "major"),
  netsplit.method = "Back-calculation",
  nodesplit = NULL,
  nodesplit.args = list()
) {
  ## required inputs ----------------------------------------------------------------
  need <- c("study.CM", "rob", "ind", "report.bias", "clinical.effect.size")
  miss <- need[c(missing(study.CM), missing(rob), missing(ind), missing(report.bias), missing(clinical.effect.size))]
  if (length(miss)) {
    stop("Please give ", paste0("`", miss, "`", collapse = ", "), ". GRADE_table() needs:\n",
      "  study.CM: contribution matrix, e.g. studyCM_matrix(nmt)\n",
      "  rob, ind: one rating (1/2/3) per study, in the column order of study.CM\n",
      "  report.bias: 0/1 per comparison (or one value for all)\n",
      "  clinical.effect.size: e.g. 1.25 for HR/RR/OR, 0.5 for MD",
      call. = FALSE
    )
  }
  if (!(is.matrix(study.CM) || is.data.frame(study.CM)) || !all(vapply(as.data.frame(study.CM), is.numeric, TRUE))) {
    stop("`study.CM` must be a numeric matrix (comparisons x studies), e.g. from studyCM_matrix().", call. = FALSE)
  }
  study.CM <- as.matrix(study.CM)
  if (anyNA(study.CM)) stop("`study.CM` has missing values.", call. = FALSE)
  rs <- rowSums(study.CM)
  if (all(abs(rs - 1) < 1e-6)) {
    study.CM <- study.CM * 100 ## proportions -> percentages
  } else if (any(abs(rs - 100) > 0.5)) {
    warning("Rows of `study.CM` should sum to 100 (%); some do not (",
      paste(names(rs)[abs(rs - 100) > 0.5], collapse = ", "), ").",
      call. = FALSE
    )
  }
  if (!is.numeric(clinical.effect.size) || length(clinical.effect.size) != 1 || !is.finite(clinical.effect.size)) {
    stop("`clinical.effect.size` must be one number, e.g. 1.25 (HR/RR/OR) or 0.5 (MD).", call. = FALSE)
  }
  rob <- .check_rating(rob, "rob", ncol(study.CM))
  ind <- .check_rating(ind, "ind", ncol(study.CM))
  report.bias <- .check_report_bias(report.bias, nrow(study.CM))

  ## model ------------------------------------------------------------------------
  if (is.null(model)) model <- if (!is.null(bmt)) "Bayes" else "Freq"
  model <- match.arg(model, c("Bayes", "Freq"))
  if (model == "Bayes" && is.null(bmt)) stop("`bmt` (from model_gemtc()) is needed for model = \"Bayes\".", call. = FALSE)
  if (model == "Freq" && is.null(nmt)) stop("`nmt` (from model_netmeta()) is needed for model = \"Freq\".", call. = FALSE)
  fit <- if (model == "Bayes") bmt else nmt

  ## scale: compare on the analysis scale (log for ratios)
  if (is.null(effect.size)) {
    oc <- if (!is.null(fit$outcome)) fit$outcome else fit$sm
    effect.size <- if (isTRUE(oc %in% c("MD", "SMD", "RD", "ASD"))) "diff" else "ratio"
  }
  effect.size <- match.arg(effect.size, c("diff", "ratio"))
  if (effect.size == "ratio" && (clinical.effect.size <= 0 || clinical.effect.size == 1)) {
    stop("For a ratio outcome `clinical.effect.size` must be > 0 and not 1 (e.g. 1.25); got ",
      clinical.effect.size, ".",
      call. = FALSE
    )
  }
  if (effect.size == "diff" && clinical.effect.size == 0) {
    stop("For a mean difference `clinical.effect.size` must not be 0 (e.g. 0.5).", call. = FALSE)
  }
  ## the thresholds are -set and set, so only the size matters (1.25 and 0.8 agree)
  set <- abs(if (effect.size == "ratio") log(clinical.effect.size) else clinical.effect.size)
  back <- if (effect.size == "ratio") exp else identity

  ## comparisons of study.CM must be treatments of the model
  comps <- rownames(study.CM)
  if (is.null(comps)) stop("`study.CM` needs row names \"t1:t2\" (as from studyCM_matrix()).", call. = FALSE)
  tt <- .comp_split(comps)
  trts <- if (model == "Freq") nmt$trts else as.character(bmt$treatment$id)
  unk <- setdiff(unique(c(tt$t1, tt$t2)), trts)
  if (length(unk)) {
    stop("Treatments in `study.CM` not in the ", if (model == "Freq") "netmeta" else "gemtc", " model: ",
      paste(unk, collapse = ", "), " (model treatments: ", paste(trts, collapse = ", "), ").",
      call. = FALSE
    )
  }
  keys <- .comp_key(tt$t1, tt$t2)

  bias.rule <- match.arg(bias.rule)
  ind.rule <- match.arg(ind.rule, c("average", "majority", "highest"))
  rating <- match.arg(rating)
  no.loops <- match.arg(no.loops)

  ## 1 and 3: within-study bias and indirectness ----------------------------------------
  within.bias <- .cm_rule(study.CM, rob, bias.rule)
  indirectness <- .cm_rule(study.CM, ind, ind.rule)

  ## 4 and 5: imprecision and heterogeneity -------------------------------------------
  iv <- if (model == "Freq") .freq_intervals(nmt, tt$t1, tt$t2) else .bayes_intervals(bmt, tt$t1, tt$t2)
  imprecision <- imp(set, iv$low, iv$up, iv$est)
  heterogeneity <- heter(set, iv$low, iv$up, iv$pi.low, iv$pi.up, iv$est)

  ## 6. incoherence -------------------------------------------------------------------
  ## design-by-treatment test, for comparisons without direct and indirect evidence
  global.p <- NA_real_
  if (imput.global.p) {
    nm.dbt <- if (!is.null(nmt)) {
      nmt
    } else {
      run <- bmt$mtc.run
      tryCatch(
        .gemtc_to_netmeta(run$model$network, run, bmt$outcome,
          if (identical(run$model$linearModel, "fixed")) "common" else "random"
        ),
        error = function(e) NULL
      )
    }
    if (!is.null(nm.dbt)) global.p <- tryCatch(.dbt_p(nm.dbt), error = function(e) NA_real_)
  }

  inc <- NULL
  d.low <- d.up <- i.low <- i.up <- p <- rep(NA_real_, length(keys))
  if (model == "Freq") {
    ns <- netsplit(nmt, method = netsplit.method)
    random <- !isFALSE(nmt$random)
    cmp <- if (random) ns$compare.random else ns$compare.common
    dir <- if (random) ns$direct.random else ns$direct.common
    ind.e <- if (random) ns$indirect.random else ns$indirect.common
    nt <- .comp_split(as.character(cmp$comparison), nmt$sep.trts)
    m <- match(keys, .comp_key(nt$t1, nt$t2))
    p <- cmp$p[m]
    d.low <- dir$lower[m]
    d.up <- dir$upper[m]
    i.low <- ind.e$lower[m]
    i.up <- ind.e$upper[m]
    inc <- ns
  } else {
    if (is.null(nodesplit)) {
      mod <- bmt$mtc.model
      ns.args <- utils::modifyList(
        list(likelihood = mod$likelihood, link = mod$link, linearModel = mod$linearModel),
        nodesplit.args
      )
      nodesplit <- tryCatch(do.call(gemtc::mtc.nodesplit, c(list(bmt$mtc.net), ns.args)),
        error = function(e) {
          if (grepl("nrow\\(comparisons\\) > 0", conditionMessage(e))) NULL else stop(e)
        }
      )
    }
    if (!is.null(nodesplit)) { ## NULL: no loops in the network, nothing to split
      inc <- summary(nodesplit)
      pv <- inc$p.value
      m <- match(keys, .comp_key(as.character(pv$t1), as.character(pv$t2)))
      md <- match(keys, .comp_key(as.character(inc$dir.effect$t1), as.character(inc$dir.effect$t2)))
      mi <- match(keys, .comp_key(as.character(inc$ind.effect$t1), as.character(inc$ind.effect$t2)))
      p <- pv$p[m]
      d.low <- inc$dir.effect$ci.l[md]
      d.up <- inc$dir.effect$ci.u[md]
      i.low <- inc$ind.effect$ci.l[mi]
      i.up <- inc$ind.effect$ci.u[mi]
    }
  }
  ## the regions are symmetric around 0, so the direction of a split (t1:t2 or
  ## t2:t1) does not change the judgement
  ## no closed loops: CINeMA app, not assessed (default); not applicable;
  ## CINeMA paper, major concerns
  loopless <- isTRUE(attr(global.p, "no.loops"))
  no.global <- if (loopless && no.loops == "major") 3 else NA_real_
  incoherence <- incoh(set, p, d.low, d.up, i.low, i.up, as.numeric(global.p), no.global)
  inc.na.lab <- if (loopless && no.loops == "not applicable") "Not applicable" else "Not assessed"
  if (any(is.na(incoherence)) && inc.na.lab == "Not assessed") {
    why <- if (!imput.global.p) {
      "the design-by-treatment test not used (imput.global.p = FALSE)"
    } else if (loopless) {
      "the network has no closed loops"
    } else {
      "the design-by-treatment test cannot be estimated"
    }
    txt <- paste0(
      "Incoherence not assessed for ", sum(is.na(incoherence)), " comparison(s) ",
      "(no direct and indirect evidence; ", why, ")",
      if (loopless) "; set no.loops = \"major\" (CINeMA paper) or \"not applicable\" to rate them" else "; judge them yourself", "."
    )
    if (loopless) message(txt) else warning(txt, call. = FALSE)
  }

  ## overall confidence rating -----------------------------------------------------------
  if (rating == "cinema") {
    ## High, down 1 level per some concerns / suspected, 2 per major concerns
    down1 <- function(x) ifelse(is.na(x), 0, x - 1)
    downgrade <- down1(within.bias) + report.bias + down1(indirectness) +
      down1(imprecision) + down1(heterogeneity) + down1(incoherence)
    level <- pmax(4 - downgrade, 1)
  } else {
    ## earlier versions of this package
    inc.n <- ifelse(is.na(incoherence), if (inc.na.lab == "Not applicable") 1 else 3, incoherence)
    het.n <- ifelse(is.na(heterogeneity), 1, heterogeneity)
    level <- round(4 - (within.bias - 1) / 2 - (imprecision - 1) / 2 - (het.n - 1) / 4 - (inc.n - 1) / 4)
    downgrade <- 4 - level
  }

  ## table --------------------------------------------------------------------------
  lab3 <- function(x) ifelse(is.na(x), "Not assessed", c("No concerns", "Some concerns", "Major concerns")[x])
  RESULT <- data.frame(
    lab3(within.bias),
    ifelse(report.bias == 0, "Undetected", "Suspected"),
    lab3(indirectness),
    lab3(imprecision),
    lab3(heterogeneity),
    ifelse(is.na(incoherence), inc.na.lab, lab3(incoherence)),
    c("Very low", "Low", "Moderate", "High")[level],
    row.names = comps,
    stringsAsFactors = FALSE
  )
  colnames(RESULT) <- c(
    "Within-study bias", "Reporting bias", "Indirectness", "Imprecision",
    "Heterogeneity", "Incoherence", "Confidence rating"
  )

  CIs <- data.frame(
    est = back(iv$est), low = back(iv$low), up = back(iv$up),
    pi.low = back(iv$pi.low), pi.up = back(iv$pi.up),
    row.names = comps
  )
  names(CIs) <- if (model == "Bayes") c("median", "cr.low", "cr.up", "pi.low", "pi.up") else c("est", "ci.low", "ci.up", "pi.low", "pi.up")

  out <- list(
    GRADE = RESULT,
    within.bias = within.bias,
    report.bias = report.bias,
    indirectness = indirectness,
    imprecision = imprecision,
    heterogeneity = heterogeneity,
    incoherence = incoherence,
    incoherence.p = incoherence, ## old name
    downgrade = downgrade,
    inconsist = inc,
    global.p = as.numeric(global.p),
    CIs = CIs,
    model = model,
    rules = list(bias.rule = bias.rule, ind.rule = ind.rule, rating = rating, no.loops = no.loops, clinical.effect.size = clinical.effect.size)
  )
  class(out) <- c("GRADE_table", "list")
  out
}

#' @rdname GRADE_table
#' @param x a \code{GRADE_table} object
#' @param ... not used
#' @export
print.GRADE_table <- function(x, ...) {
  cat("GRADE table, CINeMA rules (", if (identical(x$model, "Bayes")) "Bayesian, gemtc" else "frequentist, netmeta",
    "); plot with GRADE_plot()\n\n",
    sep = ""
  )
  print(x$GRADE)
  invisible(x)
}
