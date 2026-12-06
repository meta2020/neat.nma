#' Forest plot with tables and a SUCRA panel: a shortcut for
#' \code{forest_table_plot(..., show.sucra = TRUE)}, kept for old code.
#'
#' @title Forest-SUCRA plot of net-meta model
#'
#' @description Calls \code{\link{forest_table_plot}} with
#' \code{show.sucra = TRUE}; all its options (titles, line widths, point
#' shapes and sizes, sizing by precision, ...) can be passed through \code{...}.
#'
#' @return ggplot object
#'
#' @param bmt Bayesian net-meta result from \code{model_gemtc()} or \code{from_gemtc()}
#' @param nmt frequentist net-meta result from \code{model_netmeta()} or \code{from_netmeta()}
#' @param sucra SUCRA values, a data.frame from \code{\link{SUCRA}}; if NULL,
#' computed from \code{bmt} if given, otherwise from \code{nmt}
#' @param x.lab label in the x-axis
#' @param x1 the left xlim
#' @param x2 the right xlim
#' @param title.size title font size
#' @param table.text.size table text size (\code{text.size} of
#' \code{forest_table_plot()})
#' @param sucra.text.size SUCRA label size
#' @param ... further arguments of \code{\link{forest_table_plot}}, e.g.
#' \code{prediction}, \code{titles}, \code{digits}, \code{line.col},
#' \code{line.width}, \code{point.col}, \code{point.shape}, \code{point.size},
#' \code{point.size.by}, \code{sucra.col}, \code{lower.better}, \code{labels},
#' \code{font.family}, \code{plot.scale}
#'
#' @seealso \code{\link{forest_table_plot}}
#'
#' @export
#' @examples
#' data(dat_d)
#' trt1 <- dat_d$trt1
#' ldt1 <- dat_d$ldt1
#' trt1$description <- factor(trt1$description, trt1$description)
#' ldt1$study <- factor(ldt1$study, unique(ldt1$study))
#'
#' nmt1 <- model_netmeta(ldt1, trt1, reference = "A", outcome = "HR")
#' set.seed(1)
#' forest_SUCRA_plot(
#'   nmt = nmt1, x.lab = "HR", x1 = 0, x2 = 10,
#'   title.size = 12, table.text.size = 4, sucra.text.size = 4
#' )
#'
forest_SUCRA_plot <- function(
  bmt = NULL,
  nmt = NULL,
  sucra = NULL,
  x.lab = "",
  x1,
  x2,
  title.size = 12,
  table.text.size = 4,
  sucra.text.size = table.text.size,
  ...
) {
  forest_table_plot(
    bmt = bmt, nmt = nmt, sucra = sucra, show.sucra = TRUE,
    x.lab = x.lab, x1 = x1, x2 = x2,
    title.size = title.size, text.size = table.text.size, sucra.text.size = sucra.text.size,
    ...
  )
}
