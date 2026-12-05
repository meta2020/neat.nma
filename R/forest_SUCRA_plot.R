#' To give the forest plot with SUCRA of bayesian results from model_gemtc
#'
#' @title Forest-SUCRA plot of net-meta model for MD, HR, and RR
#'
#' @return ggplot object
#'
#'
#' @param bmt bayesian net-meta result from model_gemtc
#' @param sucra SUCRA values
#' @param x.lab label in the x-axis
#' @param x1 the left xlim
#' @param x2 the right xlim
#' @param digits digits of the results
#' @param point.size point size
#' @param point.shape point shape see: \url{http://www.sthda.com/english/wiki/ggplot2-point-shapes}
#' @param title.size title font size
#' @param table.text.size table text size
#' @param sucra.text.size sucra text size
#' @param labels label od the whole plot
#' @param font.family font family for all text in the plot, e.g. "serif",
#' "sans", "mono", or a system font such as "Times New Roman" or "Arial".
#' NULL (default) keeps the defaults (serif from \code{theme_tufte()} for
#' axes and titles, the device default for the table and SUCRA labels).
#' The generic names "serif", "sans" and "mono" work on every graphics
#' device. A system font name works with the ragg devices
#' (\code{ragg::agg_png()}, or Graphics > Backend: AGG in RStudio); on
#' the default Windows device register it first, e.g.
#' \code{windowsFonts("Times New Roman" = windowsFont("Times New Roman"))},
#' and for \code{pdf()} use \code{cairo_pdf()} instead.
#' @param plot.scale the scaled size of the whole plot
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
#'
#' bmt1 <- model_gemtc(
#'   long.data = ldt1,
#'   id.treatments = trt1,
#'   reference = "A",
#'   outcome = "HR",
#'   mtc.n.adapt = 500, mtc.n.iter = 1000, mtc.thin = 20
#' )
#'
#' sucra <- SUCRA(bmt1)
#'
#' forest_SUCRA_plot(
#'   bmt = bmt1,
#'   sucra = sucra,
#'   x.lab = "X caption",
#'   x1 = 0,
#'   x2 = 40,
#'   digits = 2,
#'   title.size = 12,
#'   table.text.size = 4,
#'   sucra.text.size = 4,
#'   labels = "Title",
#'   font.family = "sans",
#'   plot.scale = 0.9
#' )
#'
forest_SUCRA_plot <- function(
  bmt,
  sucra,
  x.lab,
  x1,
  x2,
  digits,
  point.size = 4,
  point.shape = 23,
  title.size,
  table.text.size,
  sucra.text.size,
  labels = NULL,
  font.family = NULL,
  plot.scale = 0.9
) {
  if (bmt$outcome == "MD") {
    df <- data.frame(
      mean = bmt[["relative.effect"]][["summaries"]][["statistics"]][, 1], # stat$Mean
      low  = bmt[["relative.effect"]][["summaries"]][["quantiles"]][, 1], # quan$`2.5%`
      up   = bmt[["relative.effect"]][["summaries"]][["quantiles"]][, 5]
    ) # quan$`97.5%`
    vline <- 0
    tab.title <- "Mean Difference (95% CrI)"
  }

  if (bmt$outcome == "HR") {
    df <- data.frame(
      mean = exp(bmt[["relative.effect"]][["summaries"]][["statistics"]][, 1]), # stat$Mean
      low  = exp(bmt[["relative.effect"]][["summaries"]][["quantiles"]][, 1]), # quan$`2.5%`
      up   = exp(bmt[["relative.effect"]][["summaries"]][["quantiles"]][, 5])
    ) # quan$`97.5%`
    vline <- 1
    tab.title <- "Hazard Ratio (95% CrI)"
  }

  if (bmt$outcome == "RR") {
    df <- data.frame(
      mean = exp(bmt[["relative.effect"]][["summaries"]][["statistics"]][, 1]), # stat$Mean
      low  = exp(bmt[["relative.effect"]][["summaries"]][["quantiles"]][, 1]), # quan$`2.5%`
      up   = exp(bmt[["relative.effect"]][["summaries"]][["quantiles"]][, 5])
    ) # quan$`97.5%`
    vline <- 1
    tab.title <- "Risk Ratio (95% CrI)"
  }

  ## font family
  ## - theme text: NULL inherits from the base theme
  ## - geom text: "" is the device default (a NULL family is not accepted)

  tufte.family <- if (is.null(font.family)) "serif" else font.family
  geom.family <- if (is.null(font.family)) "" else font.family

  ## treatment label
  labs <- bmt$treatment$description[!bmt$treatment$description %in% bmt$ref.treatment$description]
  df$label <- reorder(labs, order(labs))
  df$point_est <- 1:(nrow(bmt$treatment) - 1)

  ## plot
  plot <- ggplot(
    df,
    aes(x = point_est, y = label)
  ) + # reorder(label, desc(label)))) +
    geom_vline(xintercept = vline, linetype = "dashed", linewidth = 0.5, alpha = 0.5) +
    geom_errorbar(aes(xmin = low, xmax = up), width = .2, orientation = "y", na.rm = TRUE) +
    geom_point(aes(x = mean),
      shape = point.shape, size = point.size,
      fill = "midnightblue", color = "midnightblue"
    ) +
    ggtitle(paste0("Compared with ", bmt$ref.treatment$description)) + # "Compared with iNPH(bid)"
    ylab(NULL) +
    xlab(x.lab) +
    coord_cartesian(xlim = c(x1, x2)) + ## zoom without dropping data (xlim() removes points/CIs outside the range)
    theme_tufte(base_family = tufte.family) +
    theme(
      text = element_text(size = title.size, family = font.family),
      plot.title = element_text(hjust = 0, size = title.size, family = font.family)
    )


  tab_base <- ggplot(df, aes(y = label)) +
    ylab(NULL) +
    xlab("  ")

  tab <- tab_base +
    geom_text(
      aes(
        x = 1,
        label = paste0(round(mean, digits), " (", round(low, digits), ", ", round(up, digits), ")")
      ),
      size = table.text.size,
      family = geom.family
    ) +
    ggtitle(tab.title) +
    theme(
      text = element_text(family = font.family),
      plot.title = element_text(hjust = 0.5, size = title.size, family = font.family), ## centering title on text
      axis.text.x = element_text(color = "white"), ## need text to be printed so it stays aligned with figure but white so it's invisible
      axis.line = element_blank(),
      axis.text.y = element_blank(),
      axis.ticks = element_blank(),
      axis.title.y = element_blank(),
      legend.position = "none",
      panel.background = element_blank(),
      panel.border = element_blank(),
      panel.grid.major = element_blank(),
      panel.grid.minor = element_blank(),
      plot.background = element_blank()
    )
  # text = element_text(size = table.text.size,family = font.family))

  p2 <- ggplot(sucra, aes(y = sucra, x = 0, label = treatment)) +
    geom_vline(xintercept = 0) +
    geom_point(color = "red") +
    ylim(0, 1) +
    ylab("") +
    xlab("") +
    theme_tufte(base_family = tufte.family) +
    ggtitle("SUCRA") +
    theme(
      axis.ticks.x = element_blank(),
      axis.text.x = element_blank(),
      axis.title.x = element_blank(),
      plot.title = element_text(hjust = 0, size = title.size, family = font.family)
    ) +
    xlim(0, 1) +
    geom_text_repel(
      nudge_x = 0.1,
      direction = "y",
      hjust = 0,
      segment.size = 0.2,
      family = geom.family,
      size = sucra.text.size
    )

  # lay <-  matrix(c(1,1,2,3), nrow=1)

  # lay <-  matrix(c(1,1,2), nrow=1)
  # p1<-grid.arrange(plot, tab, layout_matrix=lay)

  plot_grid(plot, tab, p2, # layout_matrix=lay,
    labels = labels,
    align = "h",
    nrow = 1,
    rel_widths = c(1.5, 1, 1),
    # rel_heights = 1,
    scale = c(plot.scale, plot.scale, plot.scale),
    label_fontfamily = font.family
  )
}
