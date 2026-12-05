#' To plot GRADE result.
#'
#' @title GRADE plot
#'
#' @return ggplot object
#'
#' @importFrom reshape2 melt
#' @importFrom ggplot2 geom_tile element_rect scale_fill_manual scale_x_discrete scale_y_discrete
#'
#' @param RESULT GRADE matrix result
#' @param font.size font size
#' @param lab.size text size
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
#'
#' data(dat_d)
#' trt1 <- dat_d$trt1
#' ldt1 <- dat_d$ldt1
#'
#' trt1$description <- factor(trt1$description, trt1$description)
#' ldt1$study <- factor(ldt1$study, unique(ldt1$study))
#'
#' bmt1 <- model_gemtc(
#'   long.data = ldt1,
#'   id.treatments = trt1,
#'   reference = "A",
#'   outcome = "HR",
#'   mtc.n.adapt = 5000, mtc.n.iter = 10000, mtc.thin = 20
#' )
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
#' study.CM1 <- studyCM_matrix(name1, nmt1)
#'
#' data(assess)
#'
#' RB.comp1 <- rep(0, nrow(study.CM1)) # 1 Yes, 0 no
#'
#' RESULT.B1 <- GRADE_table(
#'   study.CM1,
#'   bmt1,
#'   nmt1,
#'   rob = assess$ROB, ## define Rob per study
#'   ind = assess$IND, ## define Indirectness per study
#'   report.bias = RB.comp1,
#'   effect.size = "ratio",
#'   clinical.effect.size = 1.25,
#'   model = "Bayes"
#' )
#'
#' GRADE_plot(RESULT.B1, font.size = 4, lab.size = 12, font.family = "sans")
#'
GRADE_plot <- function(
  RESULT, ## result from grades.RData
  font.size,
  lab.size,
  font.family = NULL
) {
  ## font family
  ## - theme text: NULL inherits from the base theme
  ## - geom text: "" is the device default (a NULL family is not accepted)
  tufte.family <- if (is.null(font.family)) "serif" else font.family
  geom.family <- if (is.null(font.family)) "" else font.family

  RESULT <- RESULT$GRADE
  RESULT$group <- factor(rownames(RESULT), levels = rownames(RESULT))
  m.result <- suppressWarnings(reshape2::melt(RESULT, id = c("group")))
  study.order <- factor(rownames(RESULT), levels = rownames(RESULT))

  group <- m.result[, 1]
  value <- m.result[, 3]
  variable <- m.result[, 2]

  ## color
  gyr <- c(
    "No concerns" = "#00CC00", "Undetected" = "#00CC00",
    "Some concerns" = "#FFFF66",
    "Major concerns" = "#CC0000", "Suspected" = "#CC0000", "Not applicable" = "#FFFFFF",
    "High" = "#2ECC71", "Moderate" = "#3498DB", "Low" = "#F1C40F", "Very low" = "#E74C3C"
  )


  ggplot(
    m.result,
    aes(x = variable, y = group, fill = value)
  ) +
    geom_tile(colour = "white", linewidth = 1, stat = "identity", linejoin = "round") + # rectangles for each correlation
    geom_text(aes(label = value), size = font.size, family = geom.family) +
    theme_tufte(base_family = tufte.family) +
    theme(
      axis.text.x = element_text(angle = 0, face = "bold", color = "black", size = lab.size, family = font.family),
      axis.text.y = element_text(angle = 0, color = "black", size = lab.size, family = font.family),
      axis.title.x = element_blank(),
      axis.title.y = element_blank(),
      # plot.margin = unit(c(3, 1, 0, 0), "mm"),
      legend.title = element_blank(),
      legend.position = "none",
      panel.grid.major = element_blank(),
      panel.grid.minor = element_blank(),
      panel.border = element_rect(fill = NA, color = "white", linewidth = 0, linetype = "solid"),
      text = element_text(family = font.family)
    ) +
    scale_fill_manual(values = gyr) +
    scale_x_discrete(position = "top") +
    scale_y_discrete(limits = rev(study.order))
}
