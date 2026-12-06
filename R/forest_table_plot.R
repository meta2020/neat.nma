#' Forest plot with tables of estimates, and optionally a SUCRA panel, for a
#' network meta-analysis: Bayesian results from \code{model_gemtc()} (give
#' \code{bmt}), frequentist results from \code{model_netmeta()} (give
#' \code{nmt}), or both side by side (give both).
#'
#' @title Forest-table plot of net-meta model for MD, HR, RR, and OR
#'
#' @return ggplot object
#'
#' @importFrom stats reorder
#' @importFrom ggplot2 geom_text geom_errorbar coord_cartesian .data scale_size_identity
#' @importFrom ggrepel geom_text_repel
#' @importFrom gridExtra grid.arrange
#' @importFrom plyr desc
#'
#' @param bmt Bayesian net-meta result from \code{model_gemtc()} or
#' \code{from_gemtc()}: posterior mean and 95\% credible interval (CrI)
#' @param nmt frequentist net-meta result from \code{model_netmeta()} or
#' \code{from_netmeta()}: random-effects estimate, 95\% confidence interval
#' (CI) and 95\% prediction interval (PI)
#' @param x.lab label in the x-axis
#' @param x1 the left xlim
#' @param x2 the right xlim
#' @param prediction logical; show the 95\% prediction interval (line and
#' table column) when \code{nmt} is given. Default TRUE.
#' @param show.sucra logical; add a SUCRA panel on the right. Default FALSE.
#' @param sucra SUCRA values for the panel, a data.frame from \code{\link{SUCRA}}.
#' If NULL, computed with \code{SUCRA()} from \code{bmt} if given, otherwise from
#' \code{nmt}; for frequentist SUCRA use \code{set.seed()} before for
#' reproducible values.
#' @param lower.better passed to \code{SUCRA()} when \code{sucra} is NULL: TRUE
#' (default) if lower values of the effect are better.
#' @param titles titles of the panels, as a named vector with any of
#' \code{forest} (the forest plot), \code{bayes} (CrI column), \code{freq} (CI
#' column), \code{pi} (PI column) and \code{sucra}; names left out keep their
#' defaults, e.g. \code{titles = c(forest = "vs placebo", freq = "HR (95\% CI)")}.
#' @param digits digits of the results
#' @param line.col colours of the interval lines, as a named vector with any of
#' \code{bayes} (95\% CrI), \code{freq} (95\% CI) and \code{pi} (95\% PI);
#' defaults \code{c(bayes = "darkgrey", freq = "black", pi = "grey")}.
#' @param text.col colour of the numbers in the tables: one colour for all
#' (default \code{"black"}), or a named vector with any of \code{bayes},
#' \code{freq} and \code{pi}.
#' @param line.width widths of the interval lines: one number for all, or a
#' named vector with any of \code{bayes}, \code{freq} and \code{pi}. Default 0.5.
#' @param cap.width height of the short end lines (caps) of the interval bars,
#' as a fraction of the space between rows. Default 0.1; 0 removes them.
#' @param point.col colours of the point estimates, as a named vector with any of
#' \code{bayes} and \code{freq}; defaults \code{c(bayes = "darkgrey", freq = "black")}.
#' @param point.shape shapes of the point estimates: one number for all points,
#' or a named vector with \code{bayes} and/or \code{freq}. Defaults: 23
#' (diamond) for Bayesian and 22 (square) for frequentist results alone, 24 and
#' 25 (triangles) when both are shown; see
#' \url{http://www.sthda.com/english/wiki/ggplot2-point-shapes}.
#' @param point.size sizes of the point estimates: one number for all points, or
#' a named vector with \code{bayes} and/or \code{freq}. Default 4. Ignored when
#' \code{point.size.by = "precision"}.
#' @param point.size.by \code{"none"} (default), all points of an estimate have
#' the same size; \code{"precision"}, each point is sized by the precision of
#' its estimate (1 / variance: from the standard error in netmeta, from the
#' posterior standard deviation in gemtc), like the weight-sized squares of a
#' classic forest plot.
#' @param point.size.range the smallest and largest point size when
#' \code{point.size.by = "precision"}. Default \code{c(2, 6)}.
#' @param point.alpha transparency of the points, from 0 (invisible) to 1
#' (opaque): one number for all, or a named vector with \code{bayes} and/or
#' \code{freq}. Default 0.6, so the interval line shows through.
#' @param est.mark logical; draw a short vertical line at each point estimate,
#' in the colour of its point, so the exact value stays visible. Default TRUE.
#' @param est.mark.height height of that line, as a fraction of the space
#' between rows. Default 0.3.
#' @param est.mark.width line width of that mark: one number for all, or a
#' named vector with \code{bayes} and/or \code{freq}. If NULL (default), 0.6
#' times the width of the estimate's interval line, so the mark is a little
#' thinner than the error bar.
#' @param sucra.col colour of the SUCRA points, default \code{"red"}
#' @param title.size title font size
#' @param text.size font size of the tables
#' @param sucra.text.size font size of the SUCRA labels; default \code{text.size}
#' @param rel.widths relative widths of the panels, from left to right (forest
#' plot, tables, SUCRA). If NULL, the forest plot is 2 (1.5 with SUCRA) and
#' each other panel 1.
#' @param labels label of the whole plot
#' @param plot.scale the scaled size of the whole plot
#' @param font.family font family for all text in the plot, e.g. "serif",
#' "sans", "mono", or a system font such as "Times New Roman" or "Arial".
#' NULL (default) keeps the defaults (serif from \code{theme_tufte()} for
#' the forest plot, the device default for the tables).
#' The generic names "serif", "sans" and "mono" work on every graphics
#' device. A system font name works with the ragg devices
#' (\code{ragg::agg_png()}, or Graphics > Backend: AGG in RStudio); on
#' the default Windows device register it first, e.g.
#' \code{windowsFonts("Times New Roman" = windowsFont("Times New Roman"))},
#' and for \code{pdf()} use \code{cairo_pdf()} instead.
#' @param type deprecated and no longer needed: the plot follows the models
#' given (\code{bmt}, \code{nmt} or both). If set, \code{"bayesian"},
#' \code{"netmeta"} or \code{"all"} still selects which results to show.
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
#' nmt1 <- model_netmeta(ldt1, trt1, reference = "A", outcome = "HR")
#'
#' ## frequentist: estimate, 95% CI and 95% PI
#' forest_table_plot(nmt = nmt1, x.lab = "HR", x1 = 0, x2 = 10)
#'
#' ## without the PI, with SUCRA, own titles, thicker lines,
#' ## points sized by precision
#' set.seed(1)
#' forest_table_plot(
#'   nmt = nmt1, x.lab = "HR", x1 = 0, x2 = 10,
#'   prediction = FALSE,
#'   show.sucra = TRUE,
#'   titles = c(forest = "Versus AA", freq = "HR (95% CI)", sucra = "Ranking"),
#'   line.width = 1,
#'   point.size.by = "precision"
#' )
#'
#' bmt1 <- model_gemtc(
#'   data = ldt1,
#'   id.treatments = trt1,
#'   reference = "A",
#'   outcome = "HR",
#'   mtc.n.adapt = 500, mtc.n.iter = 1000, mtc.thin = 2
#' )
#'
#' ## Bayesian
#' forest_table_plot(bmt = bmt1, x.lab = "HR", x1 = 0, x2 = 40, font.family = "serif")
#'
#' ## both, with SUCRA and own shapes and colours
#' forest_table_plot(
#'   bmt = bmt1, nmt = nmt1, x.lab = "HR", x1 = 0, x2 = 50,
#'   show.sucra = TRUE,
#'   point.shape = c(bayes = 23, freq = 22),
#'   point.size = c(bayes = 3, freq = 4),
#'   line.col = c(freq = "darkorange"),
#'   point.col = c(freq = "darkorange")
#' )
#'
forest_table_plot <- function(
  bmt = NULL,
  nmt = NULL,
  x.lab = "",
  x1,
  x2,
  prediction = TRUE,
  show.sucra = FALSE,
  sucra = NULL,
  lower.better = TRUE,
  titles = NULL,
  digits = 2,
  line.col = c(bayes = "darkgrey", freq = "black", pi = "grey"),
  line.width = 1,
  text.col = "black",
  cap.width = 0.1,
  point.col = c(bayes = "darkgrey", freq = "black"),
  point.shape = NULL,
  point.size = 4,
  point.size.by = c("none", "precision"),
  point.size.range = c(2, 6),
  point.alpha = 0.6,
  est.mark = TRUE,
  est.mark.height = 0.1,
  est.mark.width = NULL,
  sucra.col = "red",
  title.size = 12,
  text.size = 4,
  sucra.text.size = text.size,
  rel.widths = NULL,
  labels = NULL,
  plot.scale = 0.9,
  font.family = NULL,
  type = NULL
) {
  type <- .forest_type(bmt, nmt, type)
  point.size.by <- match.arg(point.size.by)

  if (type == "all") {
    if (bmt$outcome != nmt$outcome) {
      stop("`bmt` and `nmt` have different outcomes (", bmt$outcome, " vs ", nmt$outcome, ").", call. = FALSE)
    }
    if (bmt$ref.treatment$id != nmt$ref.treatment$id) {
      stop("`bmt` and `nmt` use different reference treatments.", call. = FALSE)
    }
  }
  show.bayes <- type %in% c("bayesian", "all")
  show.freq <- type %in% c("netmeta", "all")

  ## font family
  ## - theme text: NULL inherits from the base theme
  ## - geom text: "" is the device default (a NULL family is not accepted)
  tufte.family <- if (is.null(font.family)) "serif" else font.family
  geom.family <- if (is.null(font.family)) "" else font.family

  ## outcome scale --------------------------------------------------------------
  outcome <- if (!is.null(bmt)) bmt$outcome else nmt$outcome
  sc <- switch(outcome,
    MD = list(back = identity, vline = 0, name = "Mean Difference", abbr = "MD"),
    HR = list(back = exp, vline = 1, name = "Hazard Ratio", abbr = "HR"),
    RR = list(back = exp, vline = 1, name = "Risk Ratio", abbr = "RR"),
    OR = list(back = exp, vline = 1, name = "Odds Ratio", abbr = "OR"),
    stop("Unknown outcome: ", outcome, call. = FALSE)
  )

  ## treatments (non-reference), in the order of the treatment table ------------
  trt <- if (!is.null(bmt)) bmt$treatment else nmt$id.treatment
  ref <- if (!is.null(bmt)) bmt$ref.treatment else nmt$ref.treatment
  ids <- as.character(trt$id[trt$id != ref$id])
  labs <- trt$description[trt$id != ref$id]

  ## options: user values override the defaults by name ------------------------
  line.col <- .set_named(line.col, c(bayes = "darkgrey", freq = "black", pi = "grey"), "line.col", 'c(freq = "darkorange")')
  text.col <- .set_named(text.col, c(bayes = "black", freq = "black", pi = "black"), "text.col", 'c(pi = "grey40")', scalar.ok = TRUE)
  point.col <- .set_named(point.col, c(bayes = "darkgrey", freq = "black"), "point.col", 'c(freq = "darkorange")')
  line.width <- .set_named(line.width, c(bayes = 0.5, freq = 0.5, pi = 0.5), "line.width", "c(pi = 1)", scalar.ok = TRUE)
  point.size <- .set_named(point.size, c(bayes = 4, freq = 4), "point.size", "c(bayes = 3)", scalar.ok = TRUE)
  point.shape <- .set_named(point.shape,
    if (type == "all") c(bayes = 24, freq = 25) else c(bayes = 23, freq = 22),
    "point.shape", "c(bayes = 23, freq = 22)",
    scalar.ok = TRUE
  )
  point.alpha <- .set_named(point.alpha, c(bayes = 0.6, freq = 0.6), "point.alpha", "c(freq = 0.4)", scalar.ok = TRUE)
  est.mark.width <- .set_named(est.mark.width,
    0.6 * line.width[c("bayes", "freq")], "est.mark.width", "c(freq = 0.4)",
    scalar.ok = TRUE
  )
  both <- type == "all"
  titles <- .set_named(titles, c(
    forest = paste0("Compared with ", ref$description),
    bayes = if (both) paste0("B.", sc$abbr, " (95% CrI)") else paste0(sc$name, " (95% CrI)"),
    freq = if (both) paste0("F.", sc$abbr, " (95% CI)") else paste0(sc$name, " (95% CI)"),
    pi = "(95% PI)",
    sucra = "SUCRA"
  ), "titles", 'c(freq = "HR (95% CI)")')

  ## estimates -------------------------------------------------------------------
  df <- data.frame(
    label = factor(as.character(labs), levels = unique(as.character(labs))),
    point_est = seq_along(ids)
  )
  fmt <- function(x) formatC(x, format = "f", digits = digits)

  ## Bayesian: posterior mean and 95% CrI, rows matched by "d.<ref>.<id>"
  if (show.bayes) {
    st <- bmt[["relative.effect"]][["summaries"]][["statistics"]]
    qu <- bmt[["relative.effect"]][["summaries"]][["quantiles"]]
    if (is.null(dim(st))) { ## a single comparison comes back as a vector
      st <- matrix(st, nrow = 1, dimnames = list(paste0("d.", ref$id, ".", ids), names(st)))
      qu <- matrix(qu, nrow = 1, dimnames = list(paste0("d.", ref$id, ".", ids), names(qu)))
    }
    rows <- match(paste0("d.", ref$id, ".", ids), rownames(st))
    if (anyNA(rows)) rows <- seq_along(ids) ## fall back to the order of the treatment table
    df$mean <- sc$back(st[rows, "Mean"])
    df$low <- sc$back(qu[rows, 1])
    df$up <- sc$back(qu[rows, ncol(qu)])
    df$prec1 <- 1 / st[rows, "SD"]^2
    df$tab1 <- paste0(fmt(df$mean), " (", fmt(df$low), ", ", fmt(df$up), ")")
  }

  ## frequentist: random-effects estimate, 95% CI and 95% PI, rows matched by id
  if (show.freq) {
    random <- !isFALSE(nmt$random)
    get <- function(name) {
      if (!random) name <- sub("random", "common", name)
      m <- nmt[[name]]
      if (is.null(m)) {
        return(rep(NA_real_, length(ids)))
      }
      m[ids, as.character(ref$id)]
    }
    df$mean2 <- sc$back(get("TE.random"))
    df$low2 <- sc$back(get("lower.random"))
    df$up2 <- sc$back(get("upper.random"))
    df$low3 <- sc$back(get("lower.predict"))
    df$up3 <- sc$back(get("upper.predict"))
    df$prec2 <- 1 / get("seTE.random")^2
    df$tab2 <- paste0(fmt(df$mean2), " (", fmt(df$low2), ", ", fmt(df$up2), ")")
    df$tab3 <- paste0("(", fmt(df$low3), ", ", fmt(df$up3), ")")
  }
  has.pi <- isTRUE(prediction) && show.freq && !all(is.na(df$low3))

  ## point sizes: fixed, or by precision (sqrt scale, so area follows precision)
  scale_size <- function(w) {
    r <- point.size.range
    w <- sqrt(w)
    if (all(is.na(w)) || diff(range(w, na.rm = TRUE)) == 0) {
      return(rep(mean(r), length(w)))
    }
    r[1] + (r[2] - r[1]) * (w - min(w, na.rm = TRUE)) / diff(range(w, na.rm = TRUE))
  }
  if (show.bayes) df$size1 <- if (point.size.by == "precision") scale_size(df$prec1) else point.size[["bayes"]]
  if (show.freq) df$size2 <- if (point.size.by == "precision") scale_size(df$prec2) else point.size[["freq"]]

  ## forest plot ----------------------------------------------------------------
  plot <- ggplot(df, aes(x = point_est, y = label)) +
    geom_vline(xintercept = sc$vline, linetype = "dashed", linewidth = 0.5, alpha = 0.5)
  if (has.pi) {
    plot <- plot + geom_errorbar(aes(xmin = low3, xmax = up3),
      width = cap.width, orientation = "y", color = line.col[["pi"]], linewidth = line.width[["pi"]], na.rm = TRUE
    )
  }
  if (show.freq) {
    plot <- plot + geom_errorbar(aes(xmin = low2, xmax = up2),
      width = cap.width, orientation = "y", color = line.col[["freq"]], linewidth = line.width[["freq"]], na.rm = TRUE
    )
  }
  if (show.bayes) {
    plot <- plot +
      geom_errorbar(aes(xmin = low, xmax = up),
        width = cap.width, orientation = "y", color = line.col[["bayes"]], linewidth = line.width[["bayes"]], na.rm = TRUE
      ) +
      geom_point(aes(x = mean, size = size1),
        shape = point.shape[["bayes"]], fill = point.col[["bayes"]], color = point.col[["bayes"]], alpha = point.alpha[["bayes"]]
      )
  }
  if (show.freq) {
    plot <- plot +
      geom_point(aes(x = mean2, size = size2),
        shape = point.shape[["freq"]], fill = point.col[["freq"]], color = point.col[["freq"]], alpha = point.alpha[["freq"]]
      )
  }
  ## short vertical line at each estimate, on top of the (transparent) points
  if (isTRUE(est.mark)) {
    if (show.bayes) {
      plot <- plot + geom_errorbar(aes(xmin = mean, xmax = mean),
        width = est.mark.height, orientation = "y", color = point.col[["bayes"]], linewidth = est.mark.width[["bayes"]], na.rm = TRUE
      )
    }
    if (show.freq) {
      plot <- plot + geom_errorbar(aes(xmin = mean2, xmax = mean2),
        width = est.mark.height, orientation = "y", color = point.col[["freq"]], linewidth = est.mark.width[["freq"]], na.rm = TRUE
      )
    }
  }
  plot <- plot +
    scale_size_identity() +
    ggtitle(titles[["forest"]]) +
    ylab(NULL) +
    xlab(x.lab) +
    coord_cartesian(xlim = c(x1, x2)) + ## zoom without dropping data (xlim() removes points/CIs outside the range)
    theme_tufte(base_family = tufte.family) +
    theme(
      text = element_text(size = title.size, family = font.family),
      plot.title = element_text(hjust = 0, size = title.size, family = font.family)
    )

  ## tables ---------------------------------------------------------------------
  tab_base <- ggplot(df, aes(y = label)) +
    ylab(NULL) +
    xlab("  ") +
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
  make_tab <- function(column, title, color) {
    tab_base +
      geom_text(aes(x = 1, label = .data[[column]]), size = text.size, color = color, family = geom.family) +
      ggtitle(title)
  }

  panels <- list(plot)
  if (show.bayes) panels <- c(panels, list(make_tab("tab1", titles[["bayes"]], text.col[["bayes"]])))
  if (show.freq) panels <- c(panels, list(make_tab("tab2", titles[["freq"]], text.col[["freq"]])))
  if (has.pi) panels <- c(panels, list(make_tab("tab3", titles[["pi"]], text.col[["pi"]])))

  ## SUCRA panel ----------------------------------------------------------------
  if (isTRUE(show.sucra)) {
    if (is.null(sucra)) {
      sucra <- if (show.bayes) SUCRA(bmt, lower.better = lower.better) else SUCRA(nmt, lower.better = lower.better)
    }
    if (!all(c("treatment", "sucra") %in% names(sucra))) {
      stop("`sucra` must be a data.frame from SUCRA(), with columns `treatment` and `sucra`.", call. = FALSE)
    }
    p.sucra <- ggplot(sucra, aes(y = sucra, x = 0, label = treatment)) +
      geom_vline(xintercept = 0) +
      geom_point(color = sucra.col) +
      ylim(0, 1) +
      ylab("") +
      xlab("") +
      theme_tufte(base_family = tufte.family) +
      ggtitle(titles[["sucra"]]) +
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
    panels <- c(panels, list(p.sucra))
  }

  ## combine --------------------------------------------------------------------
  n <- length(panels)
  if (is.null(rel.widths)) {
    rel.widths <- c(if (isTRUE(show.sucra)) 1.5 else 2, rep(1, n - 1))
  } else if (length(rel.widths) != n) {
    stop("`rel.widths` needs ", n, " values (forest plot, ", n - 1, " other panel(s)).", call. = FALSE)
  }

  plot_grid(
    plotlist = panels,
    labels = labels,
    align = "h",
    nrow = 1,
    rel_widths = rel.widths,
    scale = rep(plot.scale, n),
    label_fontfamily = font.family
  )
}


## helpers (not exported) -------------------------------------------------------

## which results to show: from the models given; `type` (deprecated) can still
## select one of them
.forest_type <- function(bmt, nmt, type = NULL) {
  if (is.null(bmt) && is.null(nmt)) {
    stop("Give `bmt` (from model_gemtc()), `nmt` (from model_netmeta()), or both.", call. = FALSE)
  }
  if (is.null(type)) {
    return(if (!is.null(bmt) && !is.null(nmt)) "all" else if (!is.null(nmt)) "netmeta" else "bayesian")
  }
  type <- type[1]
  if (type %in% c("frequent", "frequentist")) type <- "netmeta"
  type <- match.arg(type, c("bayesian", "netmeta", "all"))
  if (type %in% c("bayesian", "all") && is.null(bmt)) {
    stop("`bmt` (from model_gemtc()) is needed for type = \"", type, "\".", call. = FALSE)
  }
  if (type %in% c("netmeta", "all") && is.null(nmt)) {
    stop("`nmt` (from model_netmeta()) is needed for type = \"", type, "\".", call. = FALSE)
  }
  type
}

## options given as named vectors: user values override the defaults by name;
## with scalar.ok, one unnamed value applies to all
.set_named <- function(x, default, arg, example, scalar.ok = FALSE) {
  if (is.null(x)) {
    return(default)
  }
  x <- unlist(x)
  if (scalar.ok && is.null(names(x)) && length(x) == 1) {
    default[] <- x
    return(default)
  }
  if (is.null(names(x)) || any(names(x) == "")) {
    stop("`", arg, "` must be a named vector, e.g. ", arg, " = ", example,
      if (scalar.ok) ", or one value for all" else "", ".",
      call. = FALSE
    )
  }
  bad <- setdiff(names(x), names(default))
  if (length(bad)) {
    stop("Unknown name(s) in `", arg, "`: ", paste(bad, collapse = ", "),
      ". Use: ", paste(names(default), collapse = ", "), ".",
      call. = FALSE
    )
  }
  default[names(x)] <- x
  default
}
