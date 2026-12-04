#' Example network meta-analysis data with a hazard-ratio outcome
#'
#' An example data set used throughout the package examples. It contains a
#' long-format arm-level data set of 17 two-arm studies comparing 9 treatments
#' (labelled A to I), with the number of events and the exposure time in each
#' arm, and a table describing the treatments.
#'
#' @format A list with two data frames:
#' \describe{
#'   \item{ldt1}{A data frame with 34 rows (one row per study arm) and 4 variables:
#'     \describe{
#'       \item{study}{character, study label (17 studies, e.g. "Ful20")}
#'       \item{treatment}{character, treatment id, matching \code{trt1$id}}
#'       \item{responders}{integer, number of events in the arm}
#'       \item{exposure}{integer, exposure time (person-time) in the arm}
#'     }
#'   }
#'   \item{trt1}{A data frame with 9 rows (one row per treatment) and 2 variables:
#'     \describe{
#'       \item{id}{character, treatment id ("A" to "I")}
#'       \item{description}{character, treatment name or label ("AA" to "II")}
#'     }
#'   }
#' }
#'
#' @details \code{ldt1} is in the long format required by
#' \code{\link{model_gemtc}} and \code{\link{model_netmeta}} with
#' \code{outcome = "HR"}; \code{trt1} is passed to their
#' \code{id.treatments} argument.
#'
#' @usage data(dat_d)
#'
#' @seealso \code{\link{assess}}, \code{\link{model_gemtc}}, \code{\link{model_netmeta}}
#'
#' @examples
#' data(dat_d)
#' head(dat_d$ldt1)
#' dat_d$trt1
"dat_d"


#' Example study-level risk of bias and indirectness assessments
#'
#' Study-level judgements of risk of bias and indirectness for the 17 studies
#' in \code{\link{dat_d}}, used to build the GRADE (CINeMA-type) assessment with
#' \code{\link{GRADE_table}} and \code{\link{RoB_plot}}.
#'
#' @format A data frame with 17 rows (one row per study) and 4 variables:
#' \describe{
#'   \item{order}{integer, study order (1 to 17)}
#'   \item{study}{character, study label, in the same order as the studies in
#'     \code{dat_d$ldt1}}
#'   \item{ROB}{integer, risk of bias: 1 = low, 2 = some concerns, 3 = high}
#'   \item{IND}{integer, indirectness: 1 = no concerns, 2 = some concerns,
#'     3 = major concerns}
#' }
#'
#' @usage data(assess)
#'
#' @seealso \code{\link{dat_d}}, \code{\link{GRADE_table}}, \code{\link{RoB_plot}}
#'
#' @examples
#' data(assess)
#' head(assess)
"assess"
