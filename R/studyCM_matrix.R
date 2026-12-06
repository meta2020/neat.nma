## Contribution matrix (study level) for frequentist network meta-analysis.
##
## Ported from the flow_contribution R package by Thodoris Papakonstantinou
## https://github.com/esm-ispm-unibe-ch/flow_contribution/tree/master/R
##   hatmatrix.R         -> getHatMatrix()
##   contributionrow.R   -> getComparisonContribution()
##   studycontribution.R -> getStudyContribution()
##
## Method: Papakonstantinou T, Nikolakopoulou A, Ruecker G, Chaimani A,
## Schwarzer G, Egger M, Salanti G (2018). Estimating the contribution of
## studies in network meta-analysis: paths, flows and streams.
## F1000Research 7:610. doi:10.12688/f1000research.14770.3
##
## Differences from the upstream code:
##  * getHatMatrix() starts from a fitted netmeta object (no data import, no
##    netsplit / league table) and calls nma.krahn() once instead of 4 times.
##  * igraph >= 2.0 API (set_edge_attr, shortest_paths, ...). Edge labels are
##    the edge indices 1..m, which is what upstream relied on; setting them to
##    NULL (as in the previous version of this file) made every contribution 0.
##  * Edges whose remaining flow is below `tol` are removed (upstream: == 0),
##    so floating-point residues do not create spurious paths.
##  * Studies are matched to a direct comparison in either orientation
##    (e.g. "C:B" vs "B:C"), so no study is silently dropped.
##  * seTE.adj.common is used when available (netmeta >= 2.0).


#### hatmatrix.R ---------------------------------------------------------------

## Hat matrix of the aggregate (design-level) model, as in upstream
## getHatMatrix(): rows are all pairwise comparisons, columns the direct ones.
getHatMatrix <- function(nmt, model = c("random", "common")) {
  model <- match.arg(model)

  tau <- 0
  if (model == "random" && !is.null(nmt$tau) && !is.na(nmt$tau)) {
    tau <- nmt$tau
  }

  krahn <- nma.krahn(nmt, tau.preset = tau)
  if (is.null(krahn)) {
    stop("The hat matrix cannot be computed: the network has only one design.",
      call. = FALSE
    )
  }

  X.full <- krahn$X.full
  direct <- krahn$direct
  X <- X.full[direct$comparison, , drop = FALSE]
  Vd <- diag(direct$seTE^2,
    nrow = length(direct$seTE),
    ncol = length(direct$seTE)
  )

  H <- X.full %*% solve(t(X) %*% solve(Vd) %*% X) %*% t(X) %*% solve(Vd)
  colnames(H) <- rownames(X)

  ## netmeta >= 2.0 stores the multi-arm adjusted SE as seTE.adj.common
  seTE.adj <- if (!is.null(nmt$seTE.adj.common)) nmt$seTE.adj.common else nmt$seTE.adj

  forstudycontribution <- data.frame(
    studlab = nmt$studlab,
    treat1 = nmt$treat1,
    treat2 = nmt$treat2,
    seTE = nmt$seTE,
    seTE.adj = seTE.adj,
    stringsAsFactors = FALSE
  )

  list(
    colNames = colnames(H),
    rowNames = rownames(H),
    H = H,
    model = model,
    tau = tau,
    sep.trts = krahn$sep.trts,
    forstudycontribution = forstudycontribution
  )
}


#### contributionrow.R ---------------------------------------------------------

## Contribution (%) of each direct comparison to one network estimate,
## obtained by decomposing the flow network of one row of the hat matrix
## into streams along shortest paths (upstream getComparisonContribution()).
getComparisonContribution <- function(hatmatrix, comparison, tol = 1e-10) {
  directs <- hatmatrix$colNames
  hatMatrix <- hatmatrix$H
  rownames(hatMatrix) <- hatmatrix$rowNames
  dims <- dim(hatMatrix)

  split <- function(dir) strsplit(dir, ":", fixed = TRUE)
  sv <- function(comparison) split(comparison)[[1]][1]
  tv <- function(comparison) split(comparison)[[1]][2]

  ## Directed flow graph for one row: edge oriented along the sign of H
  initRowGraph <- function(comparison) {
    h <- hatMatrix[comparison, ]
    dedgeList <- t(vapply(seq_along(directs), function(comp) {
      if (h[comp] > 0) {
        c(sv(directs[comp]), tv(directs[comp]))
      } else {
        c(tv(directs[comp]), sv(directs[comp]))
      }
    }, character(2)))
    dg <- igraph::graph_from_edgelist(dedgeList, directed = TRUE)
    dg <- igraph::set_edge_attr(dg, "weight", value = rep(0, dims[2]))
    dg <- igraph::set_edge_attr(dg, "flow", value = abs(h))
    dg <- igraph::set_vertex_attr(dg, "label", value = igraph::V(dg)$name)
    ## label = position of the direct comparison (column of H)
    dg <- igraph::set_edge_attr(dg, "label", value = seq_len(dims[2]))
    dg
  }

  contribution <- rep(0, dims[2])

  ## Remove the stream carried by one path from the graph
  reducePath <- function(g, spl) {
    pl <- length(spl)
    flow <- min(igraph::E(g)[spl]$flow)
    for (eid in as.integer(spl)) {
      elabel <- igraph::E(g)[eid]$label
      g <- igraph::set_edge_attr(g, "flow", index = eid, value = igraph::E(g)[eid]$flow - flow)
      cw <- igraph::E(g)[eid]$weight + flow / pl
      contribution[elabel] <<- cw
      g <- igraph::set_edge_attr(g, "weight", index = eid, value = cw)
    }
    emptyEdges <- as.integer(spl)[igraph::E(g)[spl]$flow < tol]
    igraph::delete_edges(g, emptyEdges)
  }

  getshortest <- function(g) {
    suppressWarnings(
      igraph::shortest_paths(g, sv(comparison), tv(comparison),
        mode = "out", output = "epath", weights = NA
      )$epath[[1]]
    )
  }

  g <- initRowGraph(comparison)
  spath <- getshortest(g)
  while (length(spath) > 0) {
    g <- reducePath(g, spath)
    spath <- getshortest(g)
  }

  names(contribution) <- directs
  contribution <- 100 * contribution

  list(
    contribution = contribution,
    names = directs
  )
}


#### studycontribution.R -------------------------------------------------------

## Contribution (%) of individual studies to one network estimate: the
## contribution of each direct comparison is shared among its studies in
## proportion to their inverse-variance weights (upstream getStudyContribution()).
getStudyContribution <- function(hatmatrix, comparison) {
  contribution <- getComparisonContribution(hatmatrix, comparison)

  dfr <- hatmatrix$forstudycontribution
  tau <- if (hatmatrix$model == "random") hatmatrix$tau else 0

  dfr$comp <- paste(dfr$treat1, dfr$treat2, sep = ":")
  dfr$comp.rev <- paste(dfr$treat2, dfr$treat1, sep = ":")
  dfr$w.adj <- 1 / ((dfr$seTE.adj)^2 + (tau)^2)

  studyContribution <- function(direct) {
    aux <- dfr[dfr$comp == direct | dfr$comp.rev == direct, , drop = FALSE]
    normfac <- sum(aux$w.adj)
    per <- contribution$contribution[direct]
    data.frame(
      study = aux$studlab,
      contribution = aux$w.adj * per / normfac,
      comparison = rep(direct, nrow(aux)),
      stringsAsFactors = FALSE
    )
  }

  studyRow <- do.call(rbind, lapply(contribution$names, studyContribution))
  rownames(studyRow) <- NULL

  list(
    comparisonRow = contribution,
    studyRow = studyRow,
    row = comparison
  )
}


#### nma.krahn (copied from netmeta, where it is now the internal nma_krahn) ---

# nmakrahn <- utils::getFromNamespace("nma.krahn", "netmeta")
# utils::getFromNamespace("chkclass", "meta")

chkclass <- function(x, class, name = NULL) {
  ##
  ## Check class of R object
  ##
  if (is.null(name)) {
    name <- deparse(substitute(x))
  }
  ##
  if (!inherits(x, class)) {
    stop("Argument '", name,
      "' must be an object of class \"",
      class, "\".",
      call. = FALSE
    )
  }
  ##
  invisible(NULL)
}

compsplit <- function(x, split) {
  .special.characters <- "^$.?*|+()["
  if (split %in% .special.characters) {
    split <- paste("\\", split, sep = "")
  }

  res <- strsplit(x, split)

  res
}

nma.krahn <- function(x, tau.preset = 0, sep.trts = x$sep.trts) {
  chkclass(x, "netmeta")


  if (is.na(tau.preset)) {
    tau.preset <- 0
  }


  if (is.null(sep.trts)) {
    sep.trts <- ":"
  }


  n <- x$n


  if (x$reference.group == "") {
    trts <- colnames(x$A.matrix)
  } else {
    trts <- c(
      x$reference.group,
      colnames(x$A.matrix)[colnames(x$A.matrix) != x$reference.group]
    )
  }


  studies.pre <- data.frame(
    studlab = x$studlab,
    treat1 = x$treat1, treat2 = x$treat2,
    TE = -x$TE,
    seTE = sqrt(x$seTE^2 + tau.preset^2),
    narms = x$narms[match(x$studlab, x$studies)],
    stringsAsFactors = FALSE
  )
  ##
  studies <- studies.pre <- studies.pre[order(studies.pre$studlab), ]


  twoarm <- any(studies$narms == 2)
  multiarm <- any(studies$narms > 2)
  selmulti <- studies$narms > 2


  sel <- studies.pre$treat2 == x$reference.group
  ##
  studies$treat1[sel] <- studies.pre$treat2[sel]
  studies$treat2[sel] <- studies.pre$treat1[sel]
  studies$TE[sel] <- -studies.pre$TE[sel]
  studies <- data.frame(studies,
    comparison = paste(studies$treat1, studies$treat2, sep = sep.trts)
  )


  comparison.num.poss <- n * (n - 1) / 2
  comparisons <- levels(factor(as.character(studies$comparison)))
  comparison.num <- length(comparisons)


  trts.poss <- rep(NA, comparison.num.poss)
  k <- 1
  for (i in 1:(n - 1)) {
    for (j in (i + 1):n) {
      trts.poss[k] <- paste(trts[i], trts[j], sep = sep.trts)
      k <- k + 1
    }
  }


  direct <- matrix(NA, nrow = comparison.num, ncol = 6)
  ##
  colnames(direct) <- c(
    "comparison", "TE", "seTE",
    "TE.2arm", "seTE.2arm", "n.2arm"
  )
  ##
  direct <- data.frame(direct)
  j <- 0
  ##
  for (i in names(table(studies$comparison))) {
    j <- j + 1
    ##
    TE.i <- studies$TE[studies$comparison == i]
    seTE.i <- studies$seTE[studies$comparison == i]
    m1 <-
      suppressWarnings(metagen(TE.i, seTE.i,
        sm = x$sm,
        warn = FALSE, method.tau.ci = ""
      ))
    ##
    direct$comparison[j] <- i
    direct$TE[j] <- m1$TE.fixed
    direct$seTE[j] <- m1$seTE.fixed
    ##
    if (sum(studies$comparison == i & !selmulti) > 0) {
      TE.i <- studies$TE[studies$comparison == i & studies$narms == 2]
      seTE.i <- studies$seTE[studies$comparison == i & studies$narms == 2]
      m2 <-
        suppressWarnings(metagen(TE.i, seTE.i,
          sm = x$sm,
          warn = FALSE, method.tau.ci = ""
        ))
      ##
      direct$TE.2arm[j] <- m2$TE.fixed
      direct$seTE.2arm[j] <- m2$seTE.fixed
      direct$n.2arm[j] <- m2$k
    }
  }


  if (multiarm) {
    multistudies <- split(studies[selmulti, ], as.character(studies$studlab[selmulti]))
    multistudies <- lapply(
      multistudies,
      function(x) {
        x[which(x$treat1 == names(which.max(table(x$treat1)))), ]
      }
    )
    multistudies <- lapply(
      multistudies,
      function(x) {
        x[order(x$treat2), ]
      }
    )
    ##
    des <- lapply(
      multistudies,
      function(x) {
        paste(c(x$treat1[1], x$treat2), collapse = sep.trts)
      }
    )
    multistudies <- data.frame(
      unsplit(
        multistudies,
        rep(
          names(multistudies),
          unlist(lapply(
            multistudies,
            function(x) {
              nrow(x)
            }
          ))
        )
      ),
      design = unsplit(
        des,
        rep(
          names(multistudies),
          unlist(lapply(
            multistudies,
            function(x) {
              nrow(x)
            }
          ))
        )
      )
    )
    ##
    multistudies <- data.frame(multistudies,
      des = paste(multistudies$comparison, multistudies$design, sep = "_")
    )
    ##
    row.names(studies) <- NULL
    multistudies2 <- split(studies[selmulti, ], as.character(studies$studlab[selmulti]))
    multistudies2 <- lapply(
      multistudies2,
      function(x) {
        x[do.call(order, x[, c("treat1", "treat2")]), ]
      }
    )
    multistudies2 <- lapply(
      multistudies2,
      function(x) {
        rbind(
          x[x$treat1 == names(which.max(table(x$treat1))), ],
          x[x$treat1 %in% names(table(x$treat1)[-which.max(table(x$treat1))]), ]
        )
      }
    )
    multistudies2 <- unsplit(
      multistudies2,
      rep(
        names(multistudies2),
        unlist(lapply(
          multistudies2,
          function(x) {
            nrow(x)
          }
        ))
      )
    )
  }

  studies <- data.frame(studies, design = studies$comparison)
  if (multiarm & sum(is.na(direct$seTE.2arm)) > 0) {
    direct2 <- data.frame(direct[!is.na(direct$seTE.2arm), ])
  } else {
    direct2 <- direct
  }
  ##
  direct2 <- data.frame(direct2)

  if (length(unique(studies$design)) == 1) {
    return(invisible(NULL))
  }

  V.design <- diag(direct2$seTE.2arm^2,
    nrow = length(direct2$seTE.2arm),
    ncol = length(direct2$seTE.2arm)
  )


  if (multiarm) {
    sp <- split(multistudies2, multistudies2$studlab)
    armM <- unlist(lapply(
      split(multistudies2$narms, multistudies2$studlab),
      function(x) {
        x[1]
      }
    ))
    ##
    covs <- lapply(
      sp,
      function(x) {
        n <- x$narms[1]
        k <- 0
        m <- matrix(NA, nrow = n - 1, ncol = n - 1)
        for (i in 1:(n - 2)) {
          for (j in (i + 1):(n - 1)) {
            m[i, j] <- (x$seTE[i]^2 + x$seTE[j]^2 - x$seTE[n + k]^2) / 2
            m[j, i] <- (x$seTE[i]^2 + x$seTE[j]^2 - x$seTE[n + k]^2) / 2
            k <- k + 1
          }
        }
        diag(m) <- x$seTE[1:(n - 1)]^2
        m
      }
    )
    ##
    V3 <- NA
    ##
    for (i in 1:length(covs)) {
      V3 <- magic::adiag(V3, covs[[i]])
    }
    ##
    V3 <- V3[-1, -1]
    ##
    if (sum(!selmulti) == 0) {
      V.studies <- V3
    } else {
      if (sum(!selmulti) < 2) {
        V.2arm <- matrix(studies$seTE[!selmulti]^2)
      } else {
        V.2arm <- diag(studies$seTE[!selmulti]^2)
      }
      ##
      V.studies <- adiag(V.2arm, V3)
    }
    colnames(V.studies) <- c(
      as.character(studies$design[!selmulti]),
      as.character(multistudies$design)
    )
    rownames(V.studies) <- c(
      as.character(studies$design[!selmulti]),
      as.character(multistudies$design)
    )
    ##
    multicomp <- names(which(table(multistudies$design) > 0))
    V3.agg <- NA
    TE.agg <- NA
    ##
    for (i in 1:length(multicomp)) {
      studlabM <- unique(multistudies$studlab[multistudies$design == multicomp[i]])
      ncovs <- covs[names(covs) %in% studlabM]
      l <- sapply(ncovs, solve)
      dim <- multistudies$narms[multistudies$studlab == studlabM[1]][1] - 1
      covs3 <- solve(matrix(apply(l, 1, sum), nrow = dim))
      V3.agg <- adiag(V3.agg, covs3)
      m <- matrix(NA, nrow = dim, ncol = length(studlabM))
      for (j in 1:length(studlabM)) {
        m[, j] <- matrix(l[, j], nrow = dim) %*%
          multistudies$TE[multistudies$studlab == studlabM[j]]
      }
      ##
      TE.agg <- c(TE.agg, covs3 %*% apply(m, 1, sum))
    }

    TE.agg <- TE.agg[-1]
    V3.agg <- V3.agg[-1, -1]

    V <- adiag(V.design, V3.agg)
    ##
    nam <- rep(multicomp, unlist(lapply(
      split(multistudies, multistudies$design),
      function(x) {
        x$narms[1]
      }
    )) - 1)
    ##
    if (any(twoarm)) {
      rownames(V) <- colnames(V) <- c(direct2$comparison, nam)
    } else {
      rownames(V) <- colnames(V) <- nam
    }
    ##
    TE.dir <- c(direct2$TE.2arm, TE.agg)
  } else {
    V <- adiag(V.design)
    rownames(V) <- direct2$comparison
    colnames(V) <- direct2$comparison
    TE.dir <- direct2$TE.2arm
    V.studies <- diag(studies$seTE[!selmulti]^2)
    colnames(V.studies) <- rownames(V.studies) <- as.character(studies$comparison[!selmulti])
  }
  ##
  if (min(eigen(V, only.values = TRUE)$values) < 0) {
    stop("Covariance matrix is not non-negative definite.")
  }


  fX <- function(n) {
    possK <- n * (n - 1) / 2
    X <- matrix(0, nrow = possK, ncol = n - 1)
    X[1:(n - 1), 1:(n - 1)] <- diag(rep(-1, n - 1))
    X[n * (n - 1) / 2, (n - 2):(n - 1)] <- cbind(1, -1)
    if (n * (n - 1) / 2 - (n - 1) > 1) {
      l <- n
      j <- n - 2
      u <- n + j - 1
      for (k in 1:(n - 3)) {
        X[l:u, k:(n - 1)] <- cbind(1, diag(rep(-1, n - k - 1)))
        j <- j - 1
        l <- u + 1
        u <- l + j - 1
      }
    }
    X
  }
  ##
  X.full <- fX(n)
  rownames(X.full) <- trts.poss
  colnames(X.full) <- trts.poss[1:n - 1]
  ##
  X.obs2.design <- X.full[direct2$comparison, , drop = FALSE]


  if (multiarm) {
    num.basics.design <- unlist(lapply(
      split(multistudies, multistudies$design),
      function(x) {
        x$narms[1]
      }
    )) - 1
    ##
    basics <- lapply(
      split(multistudies, multistudies$design),
      function(x) {
        split(x, x$studlab)[[1]]$comparison
      }
    )
    basics <- unsplit(basics, rep(1:length(multicomp), num.basics.design))
    ##
    X.obs3.design <- X.full[as.character(basics), ]
    rownames(X.obs3.design) <- rep(multicomp, num.basics.design)
    X.obs <- rbind(X.obs2.design, X.obs3.design)
  } else {
    X.obs <- X.obs2.design
  }
  ##
  H <- X.full %*% solve(t(X.obs) %*% solve(V) %*% X.obs) %*% t(X.obs) %*% solve(V)
  TE.net <- H %*% TE.dir


  covTE.net.base <- solve(t(X.obs) %*% solve(V) %*% X.obs)
  co <- NA
  for (i in 1:(n - 2)) {
    for (j in 2:(n - 1)) {
      if (i != j && i < j) {
        co <- c(
          co,
          diag(covTE.net.base)[i] +
            diag(covTE.net.base)[j] -
            2 * covTE.net.base[i, j]
        )
      }
    }
  }
  ##
  covTE.net <- c(diag(covTE.net.base), co[-1])


  comps <- as.character(studies$comparison[!selmulti])
  studlabs <- as.character(studies$studlab[!selmulti])
  ##
  if (multiarm) {
    comps <- c(comps, as.character(multistudies$comparison))
    studlabs <- c(studlabs, as.character(multistudies$studlab))
  }


  X.obs.studies <- X.full[comps, ]


  H.studies <- X.full %*%
    solve(t(X.obs.studies) %*% solve(V.studies) %*% X.obs.studies) %*%
    t(X.obs.studies) %*% solve(V.studies)
  ##
  colnames(H.studies) <- studlabs


  network <- data.frame(TE = TE.net, seTE = sqrt(covTE.net))


  if (multiarm) {
    len.designs <- c(
      rep(1, length(direct2$comparison)),
      unlist(lapply(
        compsplit(multicomp, sep.trts),
        function(x) {
          length(x) - 1
        }
      ))
    )
    freq <- rep(
      c(
        direct2$n.2arm,
        unlist(lapply(
          split(multistudies, multistudies$design),
          function(x) {
            length(names(table(x$studlab)))
          }
        ))
      ),
      len.designs
    )
    narms <- rep(
      c(
        rep(2, nrow(direct2)),
        unlist(lapply(
          compsplit(multicomp, sep.trts),
          function(x) {
            length(x)
          }
        ))
      ),
      len.designs
    )
    ##
    design <- data.frame(
      design = c(
        direct2$comparison,
        rep(
          multicomp,
          unlist(lapply(
            compsplit(multicomp, sep.trts),
            function(x) {
              length(x)
            }
          )) - 1
        )
      ),
      comparison = c(
        direct2$comparison,
        as.character(unlist(lapply(
          split(
            multistudies,
            multistudies$design
          ),
          function(x) {
            as.character(
              unlist(
                split(x, x$studlab)[[1]]["comparison"]
              )
            )
          }
        )))
      ),
      narms = narms,
      freq = freq,
      TE.dir = TE.dir,
      seTE.dir = sqrt(diag(V))
    )
  } else {
    len.designs <- c(rep(1, length(direct2$comparison)))
    freq <- rep(c(direct2$n.2arm), len.designs)
    narms <- rep(c(rep(2, nrow(direct2))), len.designs)
    ##
    design <- data.frame(
      design = colnames(V),
      comparison = colnames(V),
      narms = rep(2, length(direct2$comparison)),
      freq = direct2$n.2arm,
      TE.dir = TE.dir,
      seTE.dir = sqrt(diag(V))
    )
  }
  ##
  rownames(design) <- NULL
  ##
  design <- data.frame(design,
    TE.net = network[as.character(design$comparison), "TE"],
    seTE.net = network[as.character(design$comparison), "seTE"]
  )


  if (multiarm) {
    studies <- rbind(studies[!selmulti, ], multistudies[, 1:8])
  }
  ##
  studies <- studies[, c(
    "studlab", "treat1", "treat2",
    "TE", "seTE", "narms",
    "design", "comparison"
  )]
  ##
  studies <- merge(studies, design[, names(design) != "narms"],
    by = c("design", "comparison")
  )
  ##
  studies <- studies[, c(
    "studlab", "design", "comparison", "treat1", "treat2",
    "narms", "freq", "TE", "seTE",
    "TE.dir", "seTE.dir", "TE.net", "seTE.net"
  )]
  ##
  studies_lim <- studies[which(studies$narms == 2), ]
  studies_mult <- studies[which(studies$narms > 2), ]
  studies <- rbind(
    studies_lim[order(studies_lim$studlab), ],
    studies_mult[do.call(order, studies_mult[, c("studlab", "treat1", "treat2")]), ]
  )

  res <- list(
    n = n,
    k = x$k,
    d = length(unique(design$design)),
    trts = trts,
    comparisons = comparisons,
    studies = studies,
    direct = direct,
    network = network,
    design = design,
    multicomp = if (multiarm) multicomp else NULL,
    X.obs = X.obs,
    X.full = X.full,
    V = V,
    V.studies = V.studies,
    H = H,
    H.studies = H.studies,
    sep.trts = sep.trts
  )

  class(res) <- "nma.krahn"

  res
}


#######################################################################################
#' To calculate the contribution matrix.
#'
#' @title Contribution matrix of a network meta-analysis
#'
#' @description Percentage contribution of each study to each network estimate,
#' following the flow decomposition of the hat matrix
#' (Papakonstantinou et al., 2018, F1000Research 7:610), ported from
#' \url{https://github.com/esm-ispm-unibe-ch/flow_contribution}.
#'
#' For a frequentist model (\code{netmeta}) the hat matrix of the fitted model
#' is used. A Bayesian model (\code{gemtc}) has no hat matrix, so the same
#' network is refitted with \code{netmeta::netmeta()} using the posterior
#' median of the between-study standard deviation (\code{sd.d}) of the gemtc
#' model as fixed heterogeneity (0 for a fixed-effect model), and its hat
#' matrix is decomposed: the studies are weighted as in an inverse-variance
#' model with the Bayesian heterogeneity.
#'
#' @return A data.frame with one row per comparison (row names
#' \code{"t1:t2"}) and one column per study; each row sums to 100.
#'
#' @importFrom igraph E V graph_from_edgelist set_edge_attr set_vertex_attr delete_edges shortest_paths
#' @importFrom magic adiag
#' @importFrom stats median
#'
#' @param x the model: the result of \code{model_netmeta()},
#' \code{from_netmeta()}, \code{model_gemtc()} or \code{from_gemtc()}, or a
#' \code{netmeta} or \code{mtc.result} object.
#' @param comp.all optional character vector of comparisons, written
#' \code{"t1:t2"} with treatment ids (either direction). If NULL (default),
#' all pairs of treatments, in the order of the treatment table:
#' \code{"A:B", "A:C", ..., "H:I"}.
#' @param model \code{"random"} or \code{"common"}; if NULL, as in the fitted
#' model (\code{random}/\code{common} in netmeta, \code{linearModel} in gemtc).
#' @param nmt,bmt old ways to give the model (\code{studyCM_matrix(nmt = ...)});
#' use \code{x} instead.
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
#' ## frequentist
#' nmt1 <- model_netmeta(ldt1, trt1, reference = "A", outcome = "HR")
#' study.CM1 <- studyCM_matrix(nmt1)
#' round(study.CM1[1:3, ], 1)
#'
#' ## only some comparisons
#' studyCM_matrix(nmt1, comp.all = c("A:B", "B:C"))
#'
#' ## Bayesian
#' bmt1 <- model_gemtc(
#'   data = ldt1,
#'   id.treatments = trt1,
#'   reference = "A",
#'   outcome = "HR",
#'   mtc.n.adapt = 500, mtc.n.iter = 100, mtc.thin = 2
#' )
#' study.CM.B1 <- studyCM_matrix(bmt1)
#'
studyCM_matrix <- function(
  x = NULL,
  comp.all = NULL,
  model = NULL,
  nmt = NULL,
  bmt = NULL
) {
  ## old calls: studyCM_matrix(comp.all, nmt) and studyCM_matrix(nmt = ...)
  if (is.character(x)) {
    if (!is.null(comp.all) && !is.character(comp.all)) {
      tmp <- x
      x <- comp.all
      comp.all <- tmp
    } else {
      comp.all <- x
      x <- NULL
    }
  }
  if (is.null(x)) x <- if (!is.null(nmt)) nmt else bmt
  if (is.null(x)) stop("Give the model: a result of model_netmeta() or model_gemtc().", call. = FALSE)

  ## the network model to decompose -------------------------------------------------
  if (inherits(x, "netmeta")) {
    if (is.null(model)) model <- if (isFALSE(x$random)) "common" else "random"
    nm <- x
    trt <- x$id.treatment
  } else if (inherits(x, "mtc.result") || inherits(x$mtc.run, "mtc.result")) {
    run <- if (inherits(x, "mtc.result")) x else x$mtc.run
    gm <- run$model
    if (is.null(model)) model <- if (identical(gm$linearModel, "fixed")) "common" else "random"
    trt <- if (inherits(x, "mtc.result")) gm$network$treatments else x$treatment
    outcome <- if (!is.null(x$outcome)) x$outcome else NULL
    nm <- .gemtc_to_netmeta(gm$network, run, outcome, model)
  } else {
    stop("`x` must be a result of model_netmeta()/from_netmeta() or model_gemtc()/from_gemtc().", call. = FALSE)
  }
  model <- match.arg(model, c("random", "common"))

  ## all pairs, in the order of the treatment table ---------------------------------
  if (is.null(comp.all)) {
    ids <- as.character(trt$id)
    if (length(ids) == 0 || !all(ids %in% nm$trts)) ids <- nm$trts ## no (matching) treatment table
    comp.all <- unlist(lapply(seq_len(length(ids) - 1), function(i) paste0(ids[i], ":", ids[-seq_len(i)])))
  }

  ## H matrix (computed once)
  hm <- getHatMatrix(nm, model = model)

  ## a comparison may be given in either direction ("B:A" == "A:B")
  resolve <- function(comp) {
    if (comp %in% hm$rowNames) {
      return(comp)
    }
    parts <- strsplit(comp, ":", fixed = TRUE)[[1]]
    rev <- paste(rev(parts), collapse = ":")
    if (length(parts) == 2 && rev %in% hm$rowNames) {
      return(rev)
    }
    stop("Comparison '", comp, "' not found in the network.", call. = FALSE)
  }

  ## study contribution
  studies <- as.character(nm[["studies"]])
  study.CM <- matrix(0,
    nrow = length(comp.all), ncol = length(studies),
    dimnames = list(comp.all, studies)
  )

  for (i in seq_along(comp.all)) {
    sr <- getStudyContribution(hm, resolve(comp.all[i]))$studyRow
    ## a multi-arm study contributes through several direct comparisons
    agg <- tapply(sr$contribution, as.character(sr$study), sum)
    study.CM[i, names(agg)] <- agg
  }

  ## gemtc: studies in the order of its data (as rob/ind vectors usually are)
  if (!inherits(x, "netmeta")) {
    data.order <- attr(nm, "study.order")
    study.CM <- study.CM[, data.order[data.order %in% colnames(study.CM)], drop = FALSE]
  }

  CM <- as.data.frame(study.CM, check.names = FALSE)

  return(CM)
}


## gemtc network -> netmeta model with the posterior median between-study SD,
## for its hat matrix (not exported)
.gemtc_to_netmeta <- function(net, run, outcome, model) {
  ## heterogeneity: posterior median of sd.d (random effects), 0 (fixed effect)
  tau <- 0
  if (model == "random") {
    s <- as.matrix(run$samples)
    if (!"sd.d" %in% colnames(s)) stop("The gemtc model has no `sd.d`; use model = \"common\".", call. = FALSE)
    tau <- stats::median(s[, "sd.d"])
  }

  if (!is.null(net$data.ab)) {
    ab <- net$data.ab
    if (is.null(outcome)) {
      outcome <- if (all(c("mean", "std.dev") %in% names(ab))) "MD" else if ("exposure" %in% names(ab)) "HR" else "OR"
    }
    p <- switch(outcome,
      MD = pairwise(treat = ab$treatment, n = ab$sampleSize, mean = ab$mean, sd = ab$std.dev, studlab = ab$study, sm = "MD"),
      OR = pairwise(treat = ab$treatment, event = ab$responders, n = ab$sampleSize, studlab = ab$study, sm = "OR"),
      RR = pairwise(treat = ab$treatment, event = ab$responders, n = ab$sampleSize, studlab = ab$study, sm = "RR"),
      HR = pairwise(treat = ab$treatment, event = ab$responders, time = ab$exposure, studlab = ab$study, sm = "IRR")
    )
    TE <- p$TE
    seTE <- p$seTE
    treat1 <- p$treat1
    treat2 <- p$treat2
    studlab <- p$studlab
  } else {
    ## relative effects: per study, each arm against the baseline, plus the
    ## comparisons between non-baseline arms (their covariance is the baseline
    ## arm's variance)
    re <- net$data.re
    rows <- lapply(split(re, factor(re$study, levels = unique(re$study))), function(s) {
      b <- s[is.na(s$diff), , drop = FALSE]
      o <- s[!is.na(s$diff), , drop = FALSE]
      vb <- if (nrow(b) && !is.na(b$std.err)) b$std.err^2 else 0
      out <- data.frame(
        studlab = s$study[1], treat1 = o$treatment, treat2 = b$treatment[1],
        TE = o$diff, seTE = o$std.err
      )
      if (nrow(o) > 1) {
        pr <- utils::combn(nrow(o), 2)
        out <- rbind(out, data.frame(
          studlab = s$study[1], treat1 = o$treatment[pr[1, ]], treat2 = o$treatment[pr[2, ]],
          TE = o$diff[pr[1, ]] - o$diff[pr[2, ]],
          seTE = sqrt(o$std.err[pr[1, ]]^2 + o$std.err[pr[2, ]]^2 - 2 * vb)
        ))
      }
      out
    })
    d <- do.call(rbind, rows)
    TE <- d$TE
    seTE <- d$seTE
    treat1 <- as.character(d$treat1)
    treat2 <- as.character(d$treat2)
    studlab <- as.character(d$studlab)
  }

  nm <- netmeta::netmeta(TE, seTE, treat1, treat2, studlab,
    common = (model == "common"), random = (model == "random"),
    tau.preset = if (model == "random") tau else NULL,
    warn = FALSE
  )
  ## order of the studies in the gemtc data
  attr(nm, "study.order") <- unique(as.character(if (!is.null(net$data.ab)) net$data.ab$study else net$data.re$study))
  nm
}
