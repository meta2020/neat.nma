#' @title Frequentist net-meta model
#'
#' @description A wrapper of \code{netmeta::netmeta()} (and \code{meta::pairwise()})
#' that returns the netmeta object with a few extra elements used by the plot and
#' table functions of this package. The data can be given in any of the forms
#' netmeta itself accepts:
#' \enumerate{
#'   \item long (arm-level) data, one row per study arm, converted with
#'     \code{meta::pairwise()} (see \code{data} for the column names);
#'   \item the output of \code{meta::pairwise()};
#'   \item contrast-level data with columns \code{TE}, \code{seTE},
#'     \code{treat1}, \code{treat2} and \code{studlab}, as used by
#'     \code{netmeta(TE, seTE, treat1, treat2, studlab)};
#'   \item a fitted \code{netmeta} object.
#' }
#'
#' @return The \code{netmeta} object, with these extra elements:
#' \code{outcome}, \code{id.treatment} (treatment table), \code{ref.treatment}
#' (its row for the reference), \code{comp.order} (direct comparisons first,
#' then indirect ones) and \code{pairwise} (the pairwise data, when built here).
#'
#' @importFrom netmeta netmeta
#' @importFrom meta pairwise
#' @importFrom stats update
#'
#' @param data the data, in one of the four forms above. Long data must have a
#' column \code{study} and, by outcome: \code{"MD"} \code{sampleSize},
#' \code{mean}, \code{std.dev}; \code{"OR"}/\code{"RR"} \code{responders},
#' \code{sampleSize}; \code{"HR"} \code{responders}, \code{exposure}.
#' @param id.treatments optional data.frame with columns \code{id} and
#' \code{description} describing the treatments. If NULL, the treatment names
#' in the network are used for both.
#' @param treatment for long data: the treatment of each row, as a vector or as
#' the name of a column of \code{data} (default \code{"treatment"}). Ignored for
#' the other forms.
#' @param reference the reference treatment (an id, or a treatment name used in
#' the network). If NULL, netmeta's default (the first treatment) is used.
#' @param outcome \code{"MD"} mean difference, \code{"OR"} odds ratio,
#' \code{"RR"} risk ratio or \code{"HR"} hazard ratio. Needed for long data; for
#' the other forms it is taken from their summary measure (\code{sm}) if not
#' given.
#' @param long.data deprecated name of \code{data}, kept for old code.
#' @param ... further arguments passed to \code{netmeta::netmeta()}, e.g.
#' \code{method.tau}, \code{small.values} or \code{seq}. They override the
#' defaults used here: \code{common = FALSE, random = TRUE, prediction = TRUE,
#' all.treatments = TRUE, warn = FALSE}.
#'
#' @export
#' @examples
#'
#' ## 1. long (arm-level) data
#' data(dat_d)
#' trt1 <- dat_d$trt1
#' ldt1 <- dat_d$ldt1
#' trt1$description <- factor(trt1$description, trt1$description)
#' ldt1$study <- factor(ldt1$study, unique(ldt1$study))
#'
#' nmt1 <- model_netmeta(
#'   data = ldt1,
#'   treatment = "treatment",
#'   id.treatments = trt1,
#'   reference = "A",
#'   outcome = "HR"
#' )
#'
#' ## 2. a pairwise object, with your own pairwise() options
#' p1 <- meta::pairwise(
#'   treat = treatment, event = responders, time = exposure,
#'   studlab = study, data = ldt1, sm = "IRR"
#' )
#' nmt2 <- model_netmeta(p1, id.treatments = trt1, reference = "A", outcome = "HR")
#'
#' ## 3. contrast-level data, as for netmeta(TE, seTE, treat1, treat2, studlab),
#' ##    with extra netmeta() arguments
#' data(Senn2013, package = "netmeta")
#' nmt3 <- model_netmeta(Senn2013, reference = "plac", outcome = "MD",
#'                       method.tau = "REML")
#'
#' ## 4. a fitted netmeta object
#' nm <- netmeta::netmeta(TE, seTE, treat1, treat2, studlab,
#'                        data = Senn2013, sm = "MD", reference.group = "plac")
#' nmt4 <- model_netmeta(nm)
#'
model_netmeta <- function(
  data = NULL,
  id.treatments = NULL,
  treatment = "treatment",
  reference = NULL,
  outcome = NULL,
  long.data = NULL,
  ...
) {
  if (is.null(data)) data <- long.data
  if (is.null(data)) stop("`data` is missing.", call. = FALSE)
  dots <- list(...)

  ## netmeta defaults used by this package; anything in ... overrides them
  nm.args <- utils::modifyList(
    list(
      common = FALSE, random = TRUE, prediction = TRUE,
      all.treatments = TRUE, warn = FALSE
    ),
    dots
  )
  if (!is.null(reference)) nm.args$reference.group <- reference

  ## summary measure <-> outcome
  sm_of <- function(outcome) switch(outcome, MD = "MD", OR = "OR", RR = "RR", HR = "HR", outcome)
  outcome_of <- function(sm) switch(sm, IRR = "HR", sm)

  p <- NULL

  if (inherits(data, "netmeta")) {
    ## 4. fitted netmeta object
    nmt <- data
    if (!is.null(reference) && !identical(reference, nmt$reference.group)) {
      nmt <- update(nmt, reference.group = reference)
    }
    if (is.null(outcome)) outcome <- outcome_of(nmt$sm)
  } else if (inherits(data, "pairwise")) {
    ## 2. pairwise object
    if (is.null(outcome)) outcome <- outcome_of(attr(data, "sm"))
    p <- data
    nmt <- do.call(netmeta::netmeta, c(list(TE = p, sm = sm_of(outcome)), nm.args))
  } else if (is.data.frame(data) && all(c("TE", "seTE", "treat1", "treat2", "studlab") %in% names(data))) {
    ## 3. contrast-level data
    if (is.null(outcome)) {
      outcome <- if (!is.null(data$sm)) outcome_of(as.character(data$sm[1])) else
        stop("`outcome` is needed for contrast-level data without an `sm` column.", call. = FALSE)
    }
    nmt <- do.call(netmeta::netmeta, c(
      list(
        TE = data$TE, seTE = data$seTE,
        treat1 = data$treat1, treat2 = data$treat2, studlab = data$studlab,
        sm = sm_of(outcome)
      ),
      nm.args
    ))
  } else if (is.data.frame(data)) {
    ## 1. long (arm-level) data
    if (is.null(outcome)) stop("`outcome` is needed for long data: \"MD\", \"OR\", \"RR\" or \"HR\".", call. = FALSE)
    outcome <- match.arg(outcome, c("MD", "OR", "RR", "HR"))

    if (is.character(treatment) && length(treatment) == 1 && treatment %in% names(data)) {
      treatment <- data[[treatment]]
    }
    if (length(treatment) != nrow(data)) {
      stop("`treatment` must be a column name of `data` or a vector with one value per row.", call. = FALSE)
    }

    need <- switch(outcome,
      MD = c("study", "sampleSize", "mean", "std.dev"),
      OR = c("study", "responders", "sampleSize"),
      RR = c("study", "responders", "sampleSize"),
      HR = c("study", "responders", "exposure")
    )
    miss <- setdiff(need, names(data))
    if (length(miss)) {
      stop("Long data for outcome \"", outcome, "\" needs column(s): ", paste(miss, collapse = ", "),
        ". Or build the data yourself with meta::pairwise() and pass that.", call. = FALSE)
    }

    ## pairwise() with `data =` keeps the studies in the order of the data
    ## (with plain vectors it sorts them), so rob/ind vectors in data order
    ## stay matched to the columns of studyCM_matrix()
    d <- data
    d$.trt <- treatment
    p <- switch(outcome,
      MD = pairwise(treat = .trt, n = sampleSize, mean = mean, sd = std.dev, studlab = study, data = d, sm = "MD"),
      OR = pairwise(treat = .trt, event = responders, n = sampleSize, studlab = study, data = d, sm = "OR"),
      RR = pairwise(treat = .trt, event = responders, n = sampleSize, studlab = study, data = d, sm = "RR"),
      HR = pairwise(treat = .trt, event = responders, time = exposure, studlab = study, data = d, sm = "IRR")
    )
    nmt <- do.call(netmeta::netmeta, c(list(TE = p, sm = sm_of(outcome)), nm.args))
  } else {
    stop("`data` must be long data, a pairwise object, contrast-level data or a netmeta object.", call. = FALSE)
  }

  ## treatment table and reference ---------------------------------------------
  if (is.null(id.treatments)) {
    id.treatments <- data.frame(id = nmt$trts, description = nmt$trts)
  }
  ref.name <- nmt$reference.group
  if (is.null(ref.name) || identical(ref.name, "")) ref.name <- nmt$trts[1]
  ## the reference may be given as an id or as any other label column
  ref.row <- which(vapply(
    seq_len(nrow(id.treatments)),
    function(i) any(as.character(unlist(id.treatments[i, ])) %in% c(ref.name, reference)),
    logical(1)
  ))
  if (length(ref.row) == 0) ref.row <- which(id.treatments$id == ref.name)

  ## comparisons: direct first, then indirect -----------------------------------
  pd <- if (!is.null(nmt$prop.direct.random)) nmt$prop.direct.random else nmt$prop.direct.common
  comp.all <- names(pd)
  comp.dir <- nmt$designs
  comp.ind <- comp.all[!(comp.all %in% comp.dir)]

  nmt[["pairwise"]] <- p
  nmt[["paiwise"]] <- p ## old (misspelled) name, kept for old code
  nmt[["comp.order"]] <- c(comp.dir, comp.ind)
  nmt$outcome <- outcome
  nmt$id.treatment <- id.treatments
  nmt$ref.treatment <- id.treatments[ref.row[1], , drop = FALSE]

  return(nmt)
}
