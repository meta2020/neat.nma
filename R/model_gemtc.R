#' @title Bayesian net-meta model
#'
#' @description A wrapper of \code{mtc.network()}, \code{mtc.model()},
#' \code{mtc.run()} and \code{relative.effect()} from the gemtc package
#' (which needs JAGS and the rjags package). The data can be given as:
#' \enumerate{
#'   \item long (arm-level) data, one row per study arm (gemtc's \code{data.ab});
#'   \item wide data, one row per comparison with columns \code{treat1},
#'     \code{treat2} and arm-level columns ending in 1 and 2 (e.g.
#'     \code{event1}, \code{n1}, \code{event2}, \code{n2}), such as the output of
#'     \code{meta::pairwise()}; it is turned back into arm-level data;
#'   \item contrast-level data with columns \code{TE}, \code{seTE},
#'     \code{treat1}, \code{treat2} and \code{studlab} (as for
#'     \code{netmeta()}); it is turned into gemtc's relative-effect format
#'     (\code{data.re}), including multi-arm studies;
#'   \item an \code{mtc.network} object.
#' }
#'
#' @return A list with \code{mtc.net}, \code{mtc.model}, \code{mtc.run},
#' \code{relative.effect} (summary of the effects against the reference),
#' \code{outcome}, \code{treatment} (treatment table) and \code{ref.treatment}.
#' Effects of ratio outcomes (OR, RR, HR) are on the log scale.
#'
#' @importFrom gemtc mtc.model mtc.network mtc.run relative.effect
#'
#' @param data the data, in one of the four forms above. Long data must have a
#' column \code{study}, a treatment column (see \code{treatment}) and, by
#' outcome: \code{"MD"} \code{sampleSize}, \code{mean}, \code{std.dev};
#' \code{"OR"}/\code{"RR"} \code{responders}, \code{sampleSize};
#' \code{"HR"} \code{responders}, \code{exposure}. Wide data uses the
#' \code{pairwise()} names: \code{event}, \code{n}, \code{mean}, \code{sd},
#' \code{time}, each with suffix 1 and 2, and \code{studlab} (or \code{study}).
#'
#' @param id.treatments optional data.frame with columns \code{id} and
#' \code{description}. If NULL, the treatment names in the data are used for
#' both. gemtc allows only letters, digits and underscores in ids.
#'
#' @param reference the reference treatment: an id, or a description in
#' \code{id.treatments}. If NULL, the first treatment.
#'
#' @param outcome \code{"MD"} mean difference, \code{"OR"} odds ratio,
#' \code{"RR"} risk ratio or \code{"HR"} hazard ratio. Needed for long and wide
#' data; for contrast-level data it is taken from an \code{sm} column or the
#' \code{pairwise()} attribute if not given.
#'
#' @param mtc.n.adapt the number of adaptation (burn-in) iterations, default 500.
#'
#' @param mtc.n.iter the number of iterations after burn-in, default 100.
#'
#' @param mtc.thin thinning interval, default 2 (keep every 2nd draw);
#' details in \code{mtc.run()} from gemtc.
#'
#' @param treatment for long data: the name of the treatment column (default
#' \code{"treatment"}) or a vector with one treatment per row.
#'
#' @param long.data deprecated name of \code{data}, kept for old code.
#'
#' @param ... further arguments passed to \code{gemtc::mtc.model()}, e.g.
#' \code{linearModel = "fixed"}, \code{n.chain}, \code{hy.prior} or
#' \code{om.scale}. They override the defaults \code{type = "consistency"},
#' \code{linearModel = "random"}.
#'
#' @export
#' @examples
#' data(dat_d)
#' trt1 <- dat_d$trt1
#' ldt1 <- dat_d$ldt1
#' trt1$description <- factor(trt1$description, trt1$description)
#' ldt1$study <- factor(ldt1$study, unique(ldt1$study))
#'
#' ## 1. long (arm-level) data
#' set.seed(1)
#' bmt1 <- model_gemtc(
#'   data = ldt1,
#'   id.treatments = trt1,
#'   reference = "A",
#'   outcome = "HR",
#'   mtc.n.adapt = 5000, mtc.n.iter = 10000, mtc.thin = 20
#' )
#'
#'
#' ## 2. wide data, e.g. from meta::pairwise()
#' p1 <- meta::pairwise(
#'   treat = treatment, event = responders, time = exposure,
#'   studlab = study, data = ldt1, sm = "IRR"
#' )
#' bmt2 <- model_gemtc(p1, trt1, reference = "A", outcome = "HR")
#'
#' ## 3. contrast-level data (as for netmeta), with a fixed-effect model
#' data(Senn2013, package = "netmeta")
#' bmt3 <- model_gemtc(Senn2013,
#'   reference = "plac", outcome = "MD",
#'   linearModel = "fixed"
#' )
#'
model_gemtc <- function(
  data = NULL,
  id.treatments = NULL,
  reference = NULL,
  outcome = NULL,
  mtc.n.adapt = 500,
  mtc.n.iter = 100,
  mtc.thin = 2,
  treatment = "treatment",
  long.data = NULL,
  ...
) {
  if (is.null(data)) data <- long.data
  if (is.null(data)) stop("`data` is missing.", call. = FALSE)
  if (!is.null(outcome)) outcome <- match.arg(outcome, c("MD", "OR", "RR", "HR"))

  ## build the gemtc network ----------------------------------------------------
  if (inherits(data, "mtc.network")) {
    ## 4. a network made by the user
    net <- data
    if (is.null(outcome)) {
      stop("`outcome` is needed with an mtc.network: \"MD\", \"OR\", \"RR\" or \"HR\".", call. = FALSE)
    }
    data.type <- if (!is.null(net$data.ab)) "ab" else "re"
    if (is.null(id.treatments)) id.treatments <- net$treatments
  } else if (!is.data.frame(data)) {
    stop("`data` must be long, wide or contrast-level data (a data.frame), or an mtc.network.", call. = FALSE)
  } else {
    is.wide <- all(c("treat1", "treat2") %in% names(data))
    has.arms <- is.wide && any(c("n1", "event1", "time1") %in% names(data))
    is.contrast <- is.wide && all(c("TE", "seTE") %in% names(data))

    if (is.wide && has.arms) {
      ## 2. wide arm-level data -> long arm-level data
      if (is.null(outcome)) outcome <- .gemtc_outcome(data)
      ab <- .gemtc_wide_to_long(data, outcome)
      data.type <- "ab"
    } else if (is.contrast) {
      ## 3. contrast-level data -> relative effects
      if (is.null(outcome)) outcome <- .gemtc_outcome(data)
      ab <- .gemtc_contrast_to_re(data)
      data.type <- "re"
    } else {
      ## 1. long arm-level data
      if (is.null(outcome)) {
        stop("`outcome` is needed for long data: \"MD\", \"OR\", \"RR\" or \"HR\".", call. = FALSE)
      }
      if (is.character(treatment) && length(treatment) == 1 && treatment %in% names(data)) {
        treatment <- data[[treatment]]
      }
      if (length(treatment) != nrow(data)) {
        stop("`treatment` must be a column name of `data` or a vector with one value per row.", call. = FALSE)
      }
      need <- .gemtc_columns(outcome)
      miss <- setdiff(c("study", need), names(data))
      if (length(miss)) {
        stop("Long data for outcome \"", outcome, "\" needs column(s): ", paste(miss, collapse = ", "), ".", call. = FALSE)
      }
      ab <- data.frame(study = as.character(data$study), treatment = as.character(treatment))
      ab[need] <- data[need]
      data.type <- "ab"
    }

    trts <- sort(unique(as.character(ab$treatment))) ## sorted, as netmeta does
    if (is.null(id.treatments)) {
      id.treatments <- data.frame(id = trts, description = trts)
    }
    gemtc.trt <- data.frame(id = as.character(id.treatments$id), description = as.character(id.treatments$description))
    net <- if (data.type == "ab") {
      mtc.network(data.ab = ab, treatments = gemtc.trt, description = "")
    } else {
      mtc.network(data.re = ab, treatments = gemtc.trt, description = "")
    }
  }

  ## check the reference now, before the (slow) MCMC
  reference <- .resolve_ref(id.treatments, reference)

  ## model: likelihood and link from the outcome (relative effects: normal) ---------
  lik <- if (data.type == "re") {
    list(likelihood = "normal", link = "identity")
  } else {
    switch(outcome,
      MD = list(likelihood = "normal", link = "identity"),
      OR = list(likelihood = "binom", link = "logit"),
      RR = list(likelihood = "binom", link = "log"),
      HR = list(likelihood = "poisson", link = "log")
    )
  }
  mod.args <- utils::modifyList(
    c(list(type = "consistency", linearModel = "random"), lik),
    list(...)
  )
  model <- do.call(mtc.model, c(list(net), mod.args))

  mcmc <- mtc.run(model, n.adapt = mtc.n.adapt, n.iter = mtc.n.iter, thin = mtc.thin)

  .finish_bmt(net, model, mcmc, outcome, id.treatments, reference)
}


## helpers (not exported) -------------------------------------------------------

## reference as an id: given as an id or a description; NULL = first treatment
.resolve_ref <- function(id.treatments, reference) {
  ids <- as.character(id.treatments$id)
  if (is.null(reference)) return(ids[1])
  if (reference %in% ids) return(reference)
  hit <- which(as.character(id.treatments$description) == reference)
  if (length(hit) == 0) {
    stop("Reference \"", reference, "\" is not a treatment id or description.", call. = FALSE)
  }
  ids[hit[1]]
}

## common last step of model_gemtc() and from_gemtc(): resolve the reference
## (an id or a description), summarise the effects against it, and return the
## list used by the plot and table functions
.finish_bmt <- function(net, model, mcmc, outcome, id.treatments, reference) {
  reference <- .resolve_ref(id.treatments, reference)
  ids <- as.character(id.treatments$id)

  RE <- relative.effect(mcmc, reference, preserve.extra = FALSE)
  RET <- summary(RE)

  list(
    mtc.net = net,
    mtc.model = model,
    mtc.run = mcmc,
    relative.effect = RET,
    outcome = outcome,
    treatment = id.treatments,
    ref.treatment = id.treatments[ids == reference, , drop = FALSE]
  )
}

## arm-level columns gemtc needs for each outcome
.gemtc_columns <- function(outcome) {
  switch(outcome,
    MD = c("mean", "std.dev", "sampleSize"),
    OR = c("responders", "sampleSize"),
    RR = c("responders", "sampleSize"),
    HR = c("responders", "exposure")
  )
}

## outcome from a pairwise() attribute or an sm column
.gemtc_outcome <- function(data) {
  sm <- attr(data, "sm")
  if (is.null(sm) && !is.null(data$sm)) sm <- as.character(data$sm[1])
  if (is.null(sm)) {
    stop("`outcome` is needed: \"MD\", \"OR\", \"RR\" or \"HR\".", call. = FALSE)
  }
  out <- switch(sm,
    MD = "MD",
    OR = "OR",
    RR = "RR",
    HR = "HR",
    IRR = "HR",
    NA
  )
  if (is.na(out)) stop("Summary measure \"", sm, "\" is not supported; set `outcome`.", call. = FALSE)
  out
}

## wide (one row per comparison) -> long (one row per study arm)
.gemtc_wide_to_long <- function(data, outcome) {
  study <- if (!is.null(data$studlab)) data$studlab else data$study
  if (is.null(study)) stop("Wide data needs a `studlab` (or `study`) column.", call. = FALSE)
  ## pairwise() name -> gemtc name
  map <- c(mean = "mean", sd = "std.dev", n = "sampleSize", event = "responders", time = "exposure")
  need <- .gemtc_columns(outcome)
  src <- names(map)[match(need, map)]
  miss <- setdiff(c(paste0(src, 1), paste0(src, 2)), names(data))
  if (length(miss)) {
    stop("Wide data for outcome \"", outcome, "\" needs column(s): ", paste(miss, collapse = ", "), ".", call. = FALSE)
  }
  arm <- function(k) {
    d <- data.frame(study = as.character(study), treatment = as.character(data[[paste0("treat", k)]]))
    for (j in seq_along(need)) d[[need[j]]] <- data[[paste0(src[j], k)]]
    d
  }
  ab <- rbind(arm(1), arm(2))
  ## a multi-arm study appears in several comparisons: keep each arm once
  ab <- ab[!duplicated(ab[c("study", "treatment")]), , drop = FALSE]
  ab <- ab[order(match(ab$study, unique(as.character(study)))), , drop = FALSE]
  rownames(ab) <- NULL
  ab
}

## contrast level (TE, seTE per comparison) -> gemtc relative effects (data.re):
## per study, a baseline arm (diff NA) and one row per other arm with
## diff = effect of that arm minus the baseline, std.err = its standard error.
## Multi-arm studies also need the baseline arm's standard error, recovered from
## the pairwise variances: var(b) = (V_bt + V_bu - V_tu) / 2, averaged over pairs.
.gemtc_contrast_to_re <- function(data) {
  study <- if (!is.null(data$studlab)) data$studlab else data$study
  if (is.null(study)) stop("Contrast-level data needs a `studlab` (or `study`) column.", call. = FALSE)
  d <- data.frame(
    study = as.character(study), t1 = as.character(data$treat1), t2 = as.character(data$treat2),
    TE = data$TE, V = data$seTE^2
  )
  out <- lapply(split(d, factor(d$study, levels = unique(d$study))), function(s) {
    arms <- unique(c(s$t1, s$t2))
    b <- arms[1]
    ## effect of `to` minus `from`, and its variance (TE is treat1 minus treat2)
    get <- function(from, to) {
      i <- which(s$t1 == to & s$t2 == from)
      if (length(i)) {
        return(c(s$TE[i[1]], s$V[i[1]]))
      }
      i <- which(s$t1 == from & s$t2 == to)
      if (length(i)) {
        return(c(-s$TE[i[1]], s$V[i[1]]))
      }
      c(NA, NA)
    }
    others <- arms[-1]
    est <- t(vapply(others, function(t) get(b, t), numeric(2)))
    if (anyNA(est)) {
      stop("Study ", s$study[1], ": every arm needs a comparison with its first arm (", b, ").", call. = FALSE)
    }
    se.b <- NA_real_
    if (length(others) > 1) {
      pairs <- utils::combn(others, 2)
      vb <- apply(pairs, 2, function(p) {
        Vtu <- get(p[1], p[2])[2]
        if (is.na(Vtu)) {
          return(NA_real_)
        }
        (get(b, p[1])[2] + get(b, p[2])[2] - Vtu) / 2
      })
      vb <- mean(vb, na.rm = TRUE)
      if (!is.finite(vb) || vb <= 0) {
        stop("Study ", s$study[1], ": the variances of its comparisons do not give a positive ",
          "variance for the baseline arm; give arm-level data for this multi-arm study.",
          call. = FALSE
        )
      }
      se.b <- sqrt(vb)
    }
    data.frame(
      study = s$study[1],
      treatment = c(b, others),
      diff = c(NA, est[, 1]),
      std.err = c(se.b, sqrt(est[, 2]))
    )
  })
  re <- do.call(rbind, out)
  rownames(re) <- NULL
  re
}
