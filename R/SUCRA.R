#' To calculate SUCRA from a Bayesian (gemtc) or frequentist (netmeta) network
#' meta-analysis.
#'
#' @title SUCRA from Bayesian or frequentist models
#'
#' @description The surface under the cumulative ranking curve (SUCRA) of each
#' treatment: 1 if it is surely the best, 0 if it is surely the worst.
#' \itemize{
#'   \item Bayesian models (\code{\link{model_gemtc}}, \code{\link{from_gemtc}}
#'     or a result of \code{gemtc::mtc.run()}): from the posterior rank
#'     probabilities, \code{gemtc::rank.probability()}.
#'   \item Frequentist models (\code{\link{model_netmeta}},
#'     \code{\link{from_netmeta}} or a \code{netmeta} object): by default from
#'     rank probabilities simulated with \code{netmeta::rankogram()}; with
#'     \code{method = "P-score"}, the P-scores of \code{netmeta::netrank()}, the
#'     frequentist analogue of SUCRA, computed without simulation.
#' }
#'
#' @return A data.frame with columns \code{id}, \code{treatment} (the
#' description) and \code{sucra}, one row per treatment, as used by
#' \code{\link{forest_SUCRA_plot}} and \code{\link{net_score_plot}}.
#'
#' @importFrom gemtc rank.probability
#' @importFrom netmeta rankogram netrank
#'
#' @param x the model: the result of \code{model_gemtc()}, \code{from_gemtc()},
#' \code{model_netmeta()} or \code{from_netmeta()}, or a \code{netmeta} or
#' \code{mtc.result} object.
#' @param digits digits of the result.
#' @param lower.better logical; TRUE (default) if lower values of the effect
#' are better (e.g. a hazard ratio for death), FALSE if higher values are better.
#' @param method for frequentist models: \code{"SUCRA"} (default) or
#' \code{"P-score"}. Ignored for Bayesian models.
#' @param nsim for frequentist SUCRA: the number of simulations, default 1000.
#' Use \code{set.seed()} before for reproducible values.
#' @param bmt old name of \code{x}, kept for old code.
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
#' ## frequentist
#' nmt1 <- model_netmeta(ldt1, trt1, reference = "A", outcome = "HR")
#' set.seed(1)
#' SUCRA(nmt1)
#' SUCRA(nmt1, method = "P-score")
#'
#' ## Bayesian
#' bmt1 <- model_gemtc(
#'   data = ldt1,
#'   id.treatments = trt1,
#'   reference = "A",
#'   outcome = "HR",
#'   mtc.n.adapt = 5000, mtc.n.iter = 10000, mtc.thin = 20
#' )
#' SUCRA(bmt1)
#'
SUCRA <- function(
  x,
  digits = 3,
  lower.better = TRUE,
  method = c("SUCRA", "P-score"),
  nsim = 1000,
  bmt = NULL
) {
  if (missing(x)) x <- bmt
  if (is.null(x)) stop("`x` is missing.", call. = FALSE)
  method <- match.arg(method)

  if (inherits(x, "netmeta")) {
    ## frequentist --------------------------------------------------------------
    small <- if (lower.better) "desirable" else "undesirable"
    random <- isTRUE(x$random)
    if (method == "SUCRA") {
      rg <- rankogram(x, nsim = nsim, small.values = small)
      score <- if (random) rg$ranking.random else rg$ranking.common
    } else {
      nr <- netrank(x, small.values = small)
      score <- if (random) nr$ranking.random else nr$ranking.common
    }
    trt <- x$id.treatment
  } else if (inherits(x, "mtc.result") || inherits(x$mtc.run, "mtc.result")) {
    ## Bayesian -----------------------------------------------------------------
    run <- if (inherits(x, "mtc.result")) x else x$mtc.run
    rank.prob <- rank.probability(run, preferredDirection = if (lower.better) -1 else 1)
    rank.prob <- unclass(rank.prob)[, , drop = FALSE]
    n <- ncol(rank.prob)
    ## SUCRA = mean of the cumulative rank probabilities over ranks 1 .. n-1
    score <- apply(rank.prob, 1, function(p) sum(cumsum(p)[-n]) / (n - 1))
    trt <- if (inherits(x, "mtc.result")) x$model$network$treatments else x$treatment
  } else {
    stop("`x` must come from model_gemtc(), model_netmeta(), from_gemtc() or from_netmeta(), ",
      "or be a netmeta or mtc.result object.", call. = FALSE)
  }

  ## one row per treatment, in the order of the treatment table ------------------
  if (is.null(trt)) trt <- data.frame(id = names(score), description = names(score))
  ids <- as.character(trt$id)
  if (!all(ids %in% names(score))) ids <- names(score) ## treatment table does not match: use the model's names
  desc <- trt$description[match(ids, as.character(trt$id))]
  if (anyNA(desc)) desc <- ids

  data.frame(
    id = ids,
    treatment = desc,
    sucra = round(unname(score[ids]), digits)
  )
}
