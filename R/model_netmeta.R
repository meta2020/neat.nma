#' @title Frequentist net-meta model
#'
#' @description This function is the warpper of netmeta and pairwise functions from netmeta package. \cr
#' R packgae netmeta is required.
#'
#' @return Summary list of the results
#'
#' @importFrom netmeta netmeta
#' @importFrom meta pairwise
#'
#' @param long.data data.frame to be analyzed should be formatted in long format
#' "MD" needs treat, n, mean, sd;
#' "RR" needs treat, event, n
#' "HR" needs treat, event, time
#'
#' @param id.treatments data.frame to specify the id and treatments
#'
#' @param treatment treatment names or labels
#'
#' @param reference the referential id in the net-meta
#'
#' @param outcome the outcome should be MD-mean difference, HR-hazard ratio, and RR-risk ratio
#'
#' @export
#' @examples
#'
#'
#' data(dat_d)
#' trt1 <- dat_d$trt1
#' ldt1 <- dat_d$ldt1
#' trt1$description <- factor(trt1$description, trt1$description)
#' ldt1$study <- factor(ldt1$study, unique(ldt1$study))
#'
#' trt1$label <- paste0(trt1$id, "-", trt1$description)
#' ldt1$label <- factor(ldt1$treatment, labels = trt1$label)
#'
#' set.seed(1)
#' nmt.lab1 <- model_netmeta(
#'   long.data = ldt1[, -2],
#'   treatment = ldt1$label,
#'   id.treatments = trt1,
#'   reference = "A",
#'   outcome = "HR"
#' )
#'
#' #
model_netmeta <- function(
  long.data,
  id.treatments,
  treatment,
  reference,
  outcome = c("MD", "OR", "HR", "RR")
) {
  if (outcome == "MD") {
    p <- pairwise(
      treat = treatment,
      n = sampleSize,
      mean = mean,
      sd = std.dev,
      # seTE = std.err,
      data = long.data,
      studlab = study,
      sm = "MD"
    )

    nmt <- netmeta(
      p,
      sm = "MD",
      prediction = TRUE,
      all.treatments = TRUE,
      common = FALSE,
      random = TRUE,
      warn = FALSE,
      # seq=label,
      reference.group = reference
    )
  }

  ## RR
  if (outcome == "RR") {
    p <- pairwise(
      treat = treatment,
      event = responders,
      n = sampleSize,
      data = long.data,
      studlab = study,
      sm = "RR"
    )

    nmt <- netmeta(
      p,
      sm = "RR",
      prediction = TRUE,
      all.treatments = TRUE,
      common = FALSE,
      random = TRUE,
      warn = FALSE,
      reference.group = reference
    )
  }
  ## HR
  if (outcome == "HR") {
    p <- pairwise(
      treat = treatment,
      event = responders,
      time = exposure,
      data = long.data,
      studlab = study,
      sm = "IRR"
    )

    nmt <- netmeta(
      p,
      sm = "HR",
      prediction = TRUE,
      all.treatments = TRUE,
      common = FALSE,
      random = TRUE,
      warn = FALSE,
      reference.group = reference
    )
  }


  ## labs and names
  study.lab <- nmt$studlab
  comp.all <- names(nmt$prop.direct.random)
  comp.dir <- nmt$designs
  comp.ind <- comp.all[!(comp.all %in% comp.dir)]
  # comp.order <- c(comp.dir, comp.ind)
  nmt[["paiwise"]] <- p
  nmt[["comp.order"]] <- c(comp.dir, comp.ind)
  nmt$outcome <- outcome
  nmt$id.treatment <- id.treatments
  nmt$ref.treatment <- id.treatments[id.treatments$id == reference, ]

  return(nmt)
}
