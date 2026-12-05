#' To plot risk of bias result.
#'
#' @title Risk of bias bar plot
#'
#' @return ggplot object
#'
#' @importFrom ggplot2 geom_bar coord_flip scale_y_continuous scale_colour_discrete
#'
#' @param study.CM contribution matrix
#' @param rob.ind risk of bias or indirectness
#' @param lab.size label size
#' @param font.family font family for all text in the plot, e.g. "serif",
#' "sans", "mono", or a system font such as "Times New Roman" or "Arial".
#' NULL (default) keeps the defaults.
#' The generic names "serif", "sans" and "mono" work on every graphics
#' device. A system font name works with the ragg devices
#' (\code{ragg::agg_png()}, or Graphics > Backend: AGG in RStudio); on
#' the default Windows device register it first, e.g.
#' \code{windowsFonts("Times New Roman" = windowsFont("Times New Roman"))},
#' and for \code{pdf()} use \code{cairo_pdf()} instead.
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
#' nmt1 <- model_netmeta(
#'   long.data = ldt1,
#'   treatment = ldt1$treatment,
#'   id.treatments = trt1,
#'   reference = "A",
#'   outcome = "HR"
#' )
#'
#' name1 <- NULL
#' for (i in 1:(length(trt1$id) - 1)) {
#'   name1 <- c(name1, paste0(trt1$id[i], ":", trt1$id[-(1:i)]))
#' }
#'
#' data(assess)
#'
#' study.CM1 <- studyCM_matrix(name1, nmt1)
#'
#' p <- RoB_plot(study.CM1, assess$ROB, lab.size = 10)
#'
#' p <- RoB_plot(study.CM1, assess$IND, lab.size = 10, font.family = "serif")
#'
RoB_plot <- function(
  study.CM,
  rob.ind,
  lab.size,
  font.family = NULL
) {
  ## font family
  ## - theme text: NULL inherits from the base theme
  tufte.family <- if (is.null(font.family)) "serif" else font.family
  t.CM <- as.data.frame(t(study.CM))
  t.CM$study <- colnames(study.CM)
  comp.order <- rownames(study.CM)

  m.CM <- reshape2::melt(t.CM, id.vars = c("study"))
  m.CM$rob.ind <- rep(factor(rob.ind, levels = c(max(rob.ind):1)), length(comp.order))

  ## color
  gyr <- c("1" = "#00CC00", "2" = "#FFFF66", "3" = "#CC0000")

  # gyr <- c("1"="#CBD741","2"="#FFE169","3"="#FF4200")
  brks <- c(0, 0.2, 0.4, 0.6, 0.8, 1)
  ggplot(m.CM, aes(x = variable, y = value, fill = rob.ind)) +
    geom_bar(position = "fill", stat = "identity", colour = "white") +
    coord_flip() +
    theme_tufte(base_family = tufte.family) +
    ylab(NULL) +
    xlab(NULL) +
    scale_fill_manual(values = gyr) +
    # scale_fill_brewer(palette="Spectral")+ #Spectral
    scale_y_continuous(breaks = brks, labels = paste0(brks * 100, "%")) +
    scale_x_discrete(limits = rev(comp.order)) +
    scale_colour_discrete(guide = "none") +
    theme(
      text = element_text(family = font.family),
      legend.title = element_blank(),
      legend.position = "none",
      axis.text.y = element_text(angle = 0, color = "black", size = lab.size, family = font.family)
    )
}
