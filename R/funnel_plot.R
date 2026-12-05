#' To plot the funnel plot from frequentist net-meta
#'
#' @title Funnel plot from frequentist net-meta
#'
#' @return plot and ggplot objects
#'
#' @importFrom meta metabias metagen
#' @importFrom meta funnel
#' @importFrom stats qnorm
#' @importFrom ggplot2 geom_polygon geom_segment scale_shape_manual labs annotate
#'
#' @param nmt results from model_netmeta function
#' @param font.size font size
#' @param text.size text size
#' @param text.x.position text position
#' @param cap caption
#' @param x1 left xlim
#' @param x2 right xlim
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
#'
#' trt1$label <- paste0(trt1$id, "-", trt1$description)
#' ldt1$label <- factor(ldt1$treatment, labels = trt1$label)
#'
#' trt1$label <- paste0(trt1$id, "-", trt1$description)
#' ldt1$label <- factor(ldt1$treatment, labels = trt1$label)
#'
#' nmt.lab1 <- model_netmeta(
#'   long.data = ldt1[, -2],
#'   treatment = ldt1$label,
#'   id.treatments = trt1,
#'   reference = trt1$label[1],
#'   outcome = "HR"
#' )
#'
#' funnel_plot(
#'   nmt.lab1,
#'   font.size = 10,
#'   text.size = 4,
#'   text.x.position = 0,
#'   x1 = -1,
#'   x2 = 3,
#'   cap = "HR",
#'   font.family = "serif"
#' )
#'
funnel_plot <- function(
  nmt, ## freq model
  font.size,
  text.size,
  text.x.position,
  cap,
  x1, ## x-aix left
  x2,
  font.family = NULL
) {
  ## font family
  ## - theme text: NULL inherits from the base theme
  ## - geom text: "" is the device default (a NULL family is not accepted)
  tufte.family <- if (is.null(font.family)) "serif" else font.family
  geom.family <- if (is.null(font.family)) "" else font.family

  ## funnel plot data
  netmeta.f <- funnel(nmt,
    order = nmt$trts, legend = TRUE,
    pos.legend = "bottomright", pos.tests = "topleft",
    method.bias = "Egger", digits.pval = 2
  )

  ## change treatment legend
  trt <- nmt$id.treatment
  if (sum(trt$id %in% netmeta.f$treat1) > 0) {
    treat1 <- factor(netmeta.f$treat1, labels = trt$description[trt$id %in% netmeta.f$treat1])
    treat2 <- factor(netmeta.f$treat2, labels = trt$description[trt$id %in% netmeta.f$treat2])
    netmeta.f$comparison <- factor(paste0(treat1, ":", treat2), levels = unique(paste0(treat1, ":", treat2)))
  } else {
    treat1 <- factor(netmeta.f$treat1)
    treat2 <- factor(netmeta.f$treat2)
    netmeta.f$comparison <- factor(paste0(treat1, ":", treat2), levels = unique(paste0(treat1, ":", treat2)))
  }

  ## p-value
  bias <- metabias(metagen(TE.adj, seTE, data = netmeta.f), k.min = 3)

  ## set mean scale
  if (nmt$outcome == "MD") {
    mean <- 0
  } else {
    mean <- 1
    netmeta.f$TE.adj <- exp(netmeta.f$TE.adj)
  }

  ## triangle area
  ## 95% CI
  tri1 <- data.frame(
    x = c(mean - qnorm(0.025) * max(netmeta.f$seTE), mean, mean + qnorm(0.025) * max(netmeta.f$seTE)),
    y = c(max(netmeta.f$seTE), 0, max(netmeta.f$seTE))
  )
  ## 99% CI
  tri2 <- data.frame(
    x = c(mean - qnorm(0.005) * max(netmeta.f$seTE), mean, mean + qnorm(0.005) * max(netmeta.f$seTE)),
    y = c(max(netmeta.f$seTE), 0, max(netmeta.f$seTE))
  )

  ## plot
  p <- ggplot(data = netmeta.f) +
    ylim(max(netmeta.f$seTE), 0) +
    geom_polygon(data = tri2, mapping = aes(x = x, y = y), fill = "#8c8c8c", alpha = 0.2) +
    geom_polygon(data = tri1, mapping = aes(x = x, y = y), fill = "#cccccc", alpha = 0.5) +
    annotate("segment", x = mean, y = 0, xend = mean, yend = max(netmeta.f$seTE), linetype = 2, linewidth = 0.1, alpha = 0.2) +
    annotate("segment", x = mean, y = 0, xend = mean + qnorm(0.025) * max(netmeta.f$seTE), yend = max(netmeta.f$seTE), linetype = 4, linewidth = 0.1, alpha = 0.2) +
    annotate("segment", x = mean, y = 0, xend = mean - qnorm(0.025) * max(netmeta.f$seTE), yend = max(netmeta.f$seTE), linetype = 4, linewidth = 0.1, alpha = 0.2) +
    annotate("segment", x = mean, y = 0, xend = mean + qnorm(0.005) * max(netmeta.f$seTE), yend = max(netmeta.f$seTE), linetype = 6, linewidth = 0.1, alpha = 0.1) +
    annotate("segment", x = mean, y = 0, xend = mean - qnorm(0.005) * max(netmeta.f$seTE), yend = max(netmeta.f$seTE), linetype = 6, linewidth = 0.1, alpha = 0.1) +
    geom_point(aes(x = TE.adj, y = seTE, color = comparison, shape = comparison), size = 3) +
    scale_shape_manual(values = 1:nlevels(netmeta.f$comparison)) +
    coord_cartesian(xlim = c(x1, x2)) + ## zoom without dropping data (xlim() removes points/CIs outside the range)
    labs(
      x = paste0(cap, " centered at comparison-specific effect"),
      y = "Standard Error"
    ) +
    theme_tufte(base_family = tufte.family) +
    theme(text = element_text(size = font.size, family = font.family)) +
    theme(legend.title = element_blank()) +
    annotate("text",
      x = text.x.position, y = 0, label = paste0("P = ", round(bias$p.value, 3), " (Egger's test)"),
      size = text.size,
      family = geom.family
    )

  p
}
