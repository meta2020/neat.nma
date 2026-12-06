#' @title Use a netmeta object fitted elsewhere
#'
#' @description Turns a network meta-analysis fitted with
#' \code{netmeta::netmeta()} into the same object that \code{\link{model_netmeta}}
#' returns, so it can be used with the plot and table functions of this
#' package (\code{\link{forest_table_plot}}, \code{\link{studyCM_matrix}},
#' \code{\link{funnel_plot}}, \code{\link{net_score_plot}}, ...).
#'
#' @return The \code{netmeta} object, with the extra elements added by
#' \code{\link{model_netmeta}}: \code{outcome}, \code{id.treatment},
#' \code{ref.treatment}, \code{comp.order} and \code{pairwise} (NULL here).
#'
#' @param x a fitted \code{netmeta} object.
#' @param id.treatments optional data.frame with columns \code{id} and
#' \code{description}. If NULL, the treatment names of \code{x} are used for both.
#' @param reference optional reference treatment. If it differs from the one in
#' \code{x}, the model is refitted with it (\code{update(x, reference.group = ...)}).
#' @param outcome optional; \code{"MD"}, \code{"OR"}, \code{"RR"} or \code{"HR"}.
#' If NULL, taken from the summary measure of \code{x} (\code{IRR} is treated as HR).
#'
#' @seealso \code{\link{model_netmeta}}, \code{\link{from_gemtc}}
#'
#' @export
#' @examples
#' data(Senn2013, package = "netmeta")
#' nm <- netmeta::netmeta(TE, seTE, treat1, treat2, studlab,
#'   data = Senn2013, sm = "MD", reference.group = "plac", common = FALSE
#' )
#' nmt <- from_netmeta(nm)
#' nmt$outcome
#' nmt$ref.treatment
#'
#' forest_table_plot(
#'   type = "netmeta", nmt = nmt,
#'   x.lab = "MD", x1 = -2, x2 = 1, title.size = 12, text.size = 4
#' )
#'
from_netmeta <- function(x, id.treatments = NULL, reference = NULL, outcome = NULL) {
  if (!inherits(x, "netmeta")) {
    stop("`x` must be a netmeta object, from netmeta::netmeta().", call. = FALSE)
  }
  model_netmeta(x, id.treatments = id.treatments, reference = reference, outcome = outcome)
}


#' @title Use a gemtc model run elsewhere
#'
#' @description Turns a Bayesian network meta-analysis run with
#' \code{gemtc::mtc.run()} into the same list that \code{\link{model_gemtc}}
#' returns, so it can be used with the plot and table functions of this
#' package (\code{\link{forest_table_plot}}, \code{\link{SUCRA}},
#' \code{\link{forest_SUCRA_plot}}, ...).
#'
#' @return A list with \code{mtc.net}, \code{mtc.model}, \code{mtc.run},
#' \code{relative.effect}, \code{outcome}, \code{treatment} and
#' \code{ref.treatment}, as from \code{\link{model_gemtc}}.
#'
#' @param x the result of \code{gemtc::mtc.run()} for a consistency model.
#' @param id.treatments optional data.frame with columns \code{id} and
#' \code{description}. If NULL, the treatment table of the network is used.
#' @param reference optional reference treatment (an id or a description).
#' If NULL, the first treatment.
#' @param outcome optional; \code{"MD"}, \code{"OR"}, \code{"RR"} or \code{"HR"}.
#' If NULL, taken from the model's likelihood and link (normal/identity = MD,
#' binom/logit = OR, binom/log = RR, poisson/log or binom/cloglog = HR). Needed
#' for a network of relative effects (\code{data.re}), whose scale cannot be
#' told from the model.
#'
#' @seealso \code{\link{model_gemtc}}, \code{\link{from_netmeta}}
#'
#' @export
#' @examples
#' data(dat_d)
#' trt1 <- dat_d$trt1
#' ldt1 <- dat_d$ldt1
#'
#' net <- gemtc::mtc.network(data.ab = ldt1, treatments = trt1)
#' mod <- gemtc::mtc.model(net, likelihood = "poisson", link = "log", linearModel = "random")
#' set.seed(1)
#' res <- gemtc::mtc.run(mod, n.adapt = 500, n.iter = 100, thin = 2)
#'
#' bmt <- from_gemtc(res, reference = "A")
#' bmt$outcome
#' SUCRA(bmt)
#'
from_gemtc <- function(x, id.treatments = NULL, reference = NULL, outcome = NULL) {
  if (inherits(x, "mtc.model")) {
    stop("`x` is a model that has not been run yet: use gemtc::mtc.run() on it first.", call. = FALSE)
  }
  if (!inherits(x, "mtc.result")) {
    stop("`x` must be the result of gemtc::mtc.run().", call. = FALSE)
  }
  model <- x$model
  net <- model$network
  if (!identical(model$type, "consistency")) {
    stop("Only consistency models are supported (this one is \"", model$type, "\").", call. = FALSE)
  }

  if (is.null(outcome)) {
    lik <- paste(model$likelihood, model$link, sep = "/")
    re.only <- is.null(net$data.ab) && !is.null(net$data.re)
    if (lik == "normal/identity" && re.only) {
      stop("The network holds relative effects (data.re), whose scale cannot be told from the model: ",
        "set `outcome` (\"MD\", \"OR\", \"RR\" or \"HR\").",
        call. = FALSE
      )
    }
    outcome <- switch(lik,
      "normal/identity" = "MD",
      "binom/logit" = "OR",
      "binom/log" = "RR",
      "binom/cloglog" = "HR",
      "poisson/log" = "HR",
      stop("Cannot tell the outcome from likelihood/link \"", lik, "\": set `outcome`.", call. = FALSE)
    )
  } else {
    outcome <- match.arg(outcome, c("MD", "OR", "RR", "HR"))
  }

  net.trt <- data.frame(
    id = as.character(net$treatments$id),
    description = as.character(net$treatments$description)
  )
  if (is.null(id.treatments)) {
    id.treatments <- net.trt
  } else {
    miss <- setdiff(net.trt$id, as.character(id.treatments$id))
    if (length(miss)) {
      stop("`id.treatments` lacks treatment id(s) of the network: ", paste(miss, collapse = ", "), ".", call. = FALSE)
    }
  }

  .finish_bmt(net, model, x, outcome, id.treatments, reference)
}
