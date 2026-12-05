#' To plot the network graph with SUCRA.
#'
#' @title Network and SUCRA plots
#'
#' @return a ggplot object
#'
#' @importFrom netmeta netgraph
#' @importFrom ggplot2 ggplot aes geom_vline geom_point ggtitle ylim xlim ylab xlab theme element_text element_blank
#' @importFrom ggthemes theme_tufte
#' @importFrom ggrepel geom_text_repel
#' @importFrom cowplot plot_grid
#' @importFrom gridGraphics echoGrob
#'
#' @param nmt results from model_netmeta function
#' @param sucra sucra results from SUCRA function
#' @param scl additional space added outside of edges in the net graph
#' @param ofs distance between edges in the net graph
#' @param lab an optional vector with treatment labels in the net graph
#' @param font.size font size
#' @param title.size sucra title size
#' @param sucra.text.size sucra text size
#' @param pos a [0, 1] specifying the position of the number of studies on the lines connecting treatments (edges)
#' @param labels label of the whole plots
#' @param font.family font family for all text in the plot, e.g. "serif",
#' "sans", "mono", or a system font such as "Times New Roman" or "Arial".
#' NULL (default) keeps the defaults.
#' The generic names "serif", "sans" and "mono" work on every graphics
#' device. A system font name works with the ragg devices
#' (\code{ragg::agg_png()}, or Graphics > Backend: AGG in RStudio); on
#' the default Windows device register it first, e.g.
#' \code{windowsFonts("Times New Roman" = windowsFont("Times New Roman"))},
#' and for \code{pdf()} use \code{cairo_pdf()} instead.
#' The network graph is drawn with base graphics; there NULL means "sans".
#' @param net.scale the scaled size of the net plot
#' @param plot.scale the scaled size of the sucra plot
#'
#' @export
#' @examples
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
#' # View(bmt1)
#'
#' sucra1 <- SUCRA(bmt1)
#'
#' trt1$label <- paste0(trt1$id, "-", trt1$description)
#' ldt1$label <- factor(ldt1$treatment, labels = trt1$label)
#'
#'
#' nmt1 <- model_netmeta(
#'   long.data = ldt1,
#'   treatment = ldt1$treatment,
#'   id.treatments = trt1,
#'   reference = "A",
#'   outcome = "HR"
#' )
#'
#' # View(nmt1)
#'
#' net_score_plot(
#'   nmt1, sucra1,
#'   lab = trt1$description,
#'   scl = 1.1, ofs = 0,
#'   font.size = 1,
#'   pos = 0.5,
#'   title.size = 10,
#'   sucra.text.size = 4,
#'   font.family = "sans",
#'   labels = ""
#' )
#'
net_score_plot <- function(
  nmt,
  sucra,
  scl = 1,
  ofs = 0.05,
  lab,
  font.size,
  title.size,
  sucra.text.size,
  pos = 0.5,
  labels = "",
  font.family = NULL,
  net.scale = 1.1,
  plot.scale = 0.7
) {
  ## font family
  ## - theme text: NULL inherits from the base theme
  ## - geom text: "" is the device default (a NULL family is not accepted)
  tufte.family <- if (is.null(font.family)) "serif" else font.family
  geom.family <- if (is.null(font.family)) "" else font.family
  base.family <- if (is.null(font.family)) "sans" else font.family

  ## cowplot needs gridGraphics to turn the base-R network graph into a grob;
  ## without it the network panel is silently replaced by an empty plot
  if (!requireNamespace("gridGraphics", quietly = TRUE)) {
    stop("Package 'gridGraphics' is needed to draw the network graph: install.packages(\"gridGraphics\")",
      call. = FALSE
    )
  }

  ## network graph (base graphics): passed to plot_grid() as a function, so
  ## cowplot draws it itself; recordPlot() captured nothing on devices
  ## without a display list (e.g. png(), pdf())
  p1 <- function() {
    op <- par(family = base.family)
    on.exit(par(op))
    netgraph(
      nmt,
      start = "circle", iterate = FALSE,
      labels = lab,
      scale = scl,
      offset = ofs,
      # col.multiarm = "white",
      col = "skyblue",
      plastic = FALSE,
      thickness = "number.of.studies",
      points = TRUE,
      col.points = "cornflowerblue",
      cex.points = nmt$k.trts,
      number.of.studies = TRUE,
      pos.number.of.studies = pos,
      col.number.of.studies = "black",
      bg.number.of.studies = "grey",
      cex = font.size,
      family = base.family
    )
  }

  p2 <- ggplot(sucra, aes(y = sucra, x = 0, label = treatment)) +
    geom_vline(xintercept = 0) +
    geom_point(color = "red") +
    ylim(0, 1) +
    ylab("") +
    xlab("") +
    theme_tufte(base_family = tufte.family) +
    ggtitle("SUCRA") +
    theme(
      text = element_text(family = font.family),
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

  plot_grid(p1, p2, # layout_matrix=lay,
    labels = labels,
    # align="h",
    nrow = 1,
    rel_widths = c(1.5, 1),
    # rel_heights = 1,
    scale = c(net.scale, plot.scale),
    label_fontfamily = font.family
  )
}
