#' To plot GRADE result.
#'
#' @title GRADE plot
#'
#' @description A coloured table of the GRADE (CINeMA-type) ratings from
#' \code{\link{GRADE_table}}, for a frequentist or a Bayesian model: one row
#' per comparison, one column per domain and the overall confidence rating.
#'
#' @return ggplot object
#'
#' @importFrom reshape2 melt
#' @importFrom ggplot2 geom_tile element_rect scale_fill_manual scale_x_discrete scale_y_discrete labs
#'
#' @param RESULT the object returned by \code{\link{GRADE_table}} (from a
#' netmeta or a gemtc model).
#' @param font.size size of the text in the cells. Default 4.
#' @param lab.size size of the row and column labels. Default 12.
#' @param font.family font family for all text in the plot, e.g. "serif",
#' "sans", "mono", or a system font such as "Times New Roman" or "Arial".
#' NULL (default) keeps the defaults.
#' The generic names "serif", "sans" and "mono" work on every graphics
#' device. A system font name works with the ragg devices
#' (\code{ragg::agg_png()}, or Graphics > Backend: AGG in RStudio); on
#' the default Windows device register it first, e.g.
#' \code{windowsFonts("Times New Roman" = windowsFont("Times New Roman"))},
#' and for \code{pdf()} use \code{cairo_pdf()} instead.
#' @param title optional title of the plot, e.g. \code{"Frequentist NMA"}.
#' @param treatments optional treatment table (columns \code{id} and
#' \code{description}, e.g. \code{trt1}): row labels then show the treatment
#' descriptions (\code{"AA:BB"}) instead of the ids (\code{"A:B"}).
#' @param colors colours of the ratings, as a named vector overriding any of
#' the defaults: \code{"No concerns"}, \code{"Some concerns"},
#' \code{"Major concerns"}, \code{"Undetected"}, \code{"Suspected"},
#' \code{"Not applicable"}, \code{"Not assessed"}, \code{"High"}, \code{"Moderate"}, \code{"Low"},
#' \code{"Very low"}. Example: \code{colors = c(High = "darkgreen")}.
#' @param wrap.width column headers are wrapped onto several lines at about
#' this many characters, so they do not overlap; \code{Inf} keeps them on
#' one line. Default 12.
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
#' nmt1 <- model_netmeta(ldt1, trt1, reference = "A", outcome = "HR")
#' study.CM1 <- studyCM_matrix(nmt1)
#'
#' data(assess)
#' RB.comp1 <- rep(0, nrow(study.CM1)) # 1 Yes, 0 no
#'
#' ## frequentist
#' RESULT.F1 <- GRADE_table(
#'   study.CM1,
#'   nmt = nmt1,
#'   rob = assess$ROB, ## define Rob per study
#'   ind = assess$IND, ## define Indirectness per study
#'   report.bias = RB.comp1,
#'   clinical.effect.size = 1.25
#' )
#' GRADE_plot(RESULT.F1, font.family = "sans")
#'
#' ## with treatment names and a title
#' GRADE_plot(RESULT.F1, title = "Frequentist NMA")
#'
#' ## Bayesian
#' bmt1 <- model_gemtc(
#'   data = ldt1,
#'   id.treatments = trt1,
#'   reference = "A",
#'   outcome = "HR",
#'   mtc.n.adapt = 500, mtc.n.iter = 100, mtc.thin = 2
#' )
#' RESULT.B1 <- GRADE_table(
#'   study.CM1,
#'   bmt = bmt1,
#'   rob = assess$ROB,
#'   ind = assess$IND,
#'   report.bias = RB.comp1,
#'   clinical.effect.size = 1.25,
#'   nodesplit.args = list(n.adapt = 500, n.iter = 1000, thin = 2)
#' )
#' GRADE_plot(RESULT.B1, treatments = trt1, title = "Bayesian NMA")
#'
GRADE_plot <- function(
  RESULT,
  font.size = 4,
  lab.size = 12,
  font.family = NULL,
  title = NULL,
  treatments = NULL,
  colors = NULL,
  wrap.width = 12
) {
  ## font family
  ## - theme text: NULL inherits from the base theme
  ## - geom text: "" is the device default (a NULL family is not accepted)
  tufte.family <- if (is.null(font.family)) "serif" else font.family
  geom.family <- if (is.null(font.family)) "" else font.family

  ## the input: the object from GRADE_table()
  ## (also a plain list with $GRADE, as made before GRADE_table() set the class)
  if (!inherits(RESULT, "GRADE_table") && !(is.list(RESULT) && !is.data.frame(RESULT) && is.data.frame(RESULT$GRADE))) {
    stop("`RESULT` must be the object returned by GRADE_table(), e.g.\n",
      "  RESULT <- GRADE_table(study.CM, nmt = nmt, rob = ..., ind = ..., report.bias = ..., clinical.effect.size = ...)\n",
      "  GRADE_plot(RESULT)",
      call. = FALSE
    )
  }
  tab <- RESULT$GRADE
  need <- c(
    "Within-study bias", "Reporting bias", "Indirectness", "Imprecision",
    "Heterogeneity", "Incoherence", "Confidence rating"
  )
  if (!all(need %in% colnames(tab))) {
    stop("`RESULT$GRADE` lacks the GRADE_table() columns: ",
      paste(setdiff(need, colnames(tab)), collapse = ", "), ".",
      call. = FALSE
    )
  }
  tab <- tab[, need]

  ## row labels: comparisons, optionally with treatment descriptions
  comps <- rownames(tab)
  if (!is.null(treatments)) {
    map <- stats::setNames(as.character(treatments$description), as.character(treatments$id))
    parts <- strsplit(comps, ":", fixed = TRUE)
    comps <- vapply(parts, function(p) {
      p2 <- ifelse(p %in% names(map), map[p], p)
      paste(p2, collapse = ":")
    }, "")
  }
  if (anyDuplicated(comps)) comps <- make.unique(comps)

  ## column labels, wrapped so they do not overlap
  cols <- colnames(tab)
  if (is.finite(wrap.width)) {
    cols <- vapply(cols, function(x) paste(strwrap(x, width = wrap.width), collapse = "\n"), "")
  }

  ## long format: one row per cell
  m.result <- data.frame(
    group = factor(rep(comps, times = ncol(tab)), levels = comps),
    variable = factor(rep(cols, each = nrow(tab)), levels = cols),
    value = unlist(lapply(tab, as.character), use.names = FALSE),
    stringsAsFactors = FALSE
  )

  ## colours: defaults, overridden by name
  gyr <- c(
    "No concerns" = "#00CC00", "Undetected" = "#00CC00",
    "Some concerns" = "#FFFF66",
    "Major concerns" = "#CC0000", "Suspected" = "#CC0000",
    "Not applicable" = "#FFFFFF", "Not assessed" = "#FFFFFF",
    "High" = "#2ECC71", "Moderate" = "#3498DB", "Low" = "#F1C40F", "Very low" = "#E74C3C"
  )
  if (!is.null(colors)) {
    bad <- setdiff(names(colors), names(gyr))
    if (is.null(names(colors)) || length(bad)) {
      stop("`colors` must be named with ratings: ", paste(names(gyr), collapse = ", "), ".", call. = FALSE)
    }
    gyr[names(colors)] <- colors
  }

  ggplot(
    m.result,
    aes(x = variable, y = group, fill = value)
  ) +
    geom_tile(colour = "white", linewidth = 1, stat = "identity", linejoin = "round") +
    geom_text(aes(label = value), size = font.size, family = geom.family) +
    theme_tufte(base_family = tufte.family) +
    theme(
      axis.text.x = element_text(angle = 0, face = "bold", color = "black", size = lab.size, family = font.family),
      axis.text.y = element_text(angle = 0, color = "black", size = lab.size, family = font.family),
      axis.title.x = element_blank(),
      axis.title.y = element_blank(),
      legend.title = element_blank(),
      legend.position = "none",
      panel.grid.major = element_blank(),
      panel.grid.minor = element_blank(),
      panel.border = element_rect(fill = NA, color = "white", linewidth = 0, linetype = "solid"),
      plot.title = element_text(face = "bold", size = lab.size + 2, family = font.family),
      text = element_text(family = font.family)
    ) +
    labs(title = title) +
    scale_fill_manual(values = gyr) +
    scale_x_discrete(position = "top") +
    scale_y_discrete(limits = rev(levels(m.result$group)))
}
