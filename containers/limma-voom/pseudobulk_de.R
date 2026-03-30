#!/usr/bin/env Rscript
#
# pseudobulk_de.R — Pseudobulk differential expression using limma-voom.
#
# Takes an h5ad file (produced by scanpy_qc.py), aggregates counts
# by cell_type x patient_id, and runs limma-voom DE for each cell type.
#
# Usage:
#   Rscript pseudobulk_de.R \
#     --h5ad    processed.h5ad \
#     --outdir  ./de_results \
#     --contrast CF-Control
#
# Why pseudobulk?
# Squair et al. (2021) showed that treating individual cells as
# independent observations inflates sample size and produces hundreds
# of false positive DE genes. Pseudobulk aggregation by biological
# replicate (patient) is the correct statistical approach.
#
# See: doi:10.1038/s41467-021-25960-2

suppressPackageStartupMessages({
  library(optparse)
  library(SingleCellExperiment)
  library(scuttle)
  library(limma)
  library(edgeR)
  library(zellkonverter)   # reads .h5ad into SingleCellExperiment
  library(ggplot2)
  library(ggrepel)
})

# ── Argument parsing ────────────────────────────────────────────────────────
option_list <- list(
  make_option("--h5ad",     type="character", help="Input .h5ad file"),
  make_option("--outdir",   type="character", default="./de_results",
              help="Output directory [default: ./de_results]"),
  make_option("--contrast", type="character", default="CF-Control",
              help="Contrast: numerator-denominator [default: CF-Control]"),
  make_option("--fdr",      type="double",    default=0.05,
              help="FDR threshold for significant genes [default: 0.05]"),
  make_option("--logfc",    type="double",    default=1.0,
              help="Log2 fold-change threshold [default: 1.0]")
)
opt <- parse_args(OptionParser(option_list=option_list))

# Validate input
if (is.null(opt$h5ad) || !file.exists(opt$h5ad)) {
  stop("ERROR: --h5ad file not found: ", opt$h5ad)
}

dir.create(opt$outdir, showWarnings=FALSE, recursive=TRUE)

# Parse contrast
contrast_parts <- strsplit(opt$contrast, "-")[[1]]
if (length(contrast_parts) != 2) {
  stop("ERROR: --contrast must be in format 'Condition1-Condition2'")
}
cond_test    <- contrast_parts[1]
cond_control <- contrast_parts[2]
cat("Contrast:", cond_test, "vs", cond_control, "\n")

# ── 1. Load the h5ad file ────────────────────────────────────────────────────
cat("Loading:", opt$h5ad, "\n")
sce <- readH5AD(opt$h5ad)
cat("Loaded:", ncol(sce), "cells,", nrow(sce), "genes\n")
cat("Cell types:", paste(unique(sce$cell_type), collapse=", "), "\n")
cat("Conditions:", paste(unique(sce$condition), collapse=", "), "\n")
cat("Samples:", paste(unique(sce$sample_id), collapse=", "), "\n")

# ── 2. Pseudobulk aggregation ────────────────────────────────────────────────
# Aggregate counts by cell_type x sample_id
# Each row in the resulting matrix = one cell type in one patient
cat("\nAggregating counts by cell_type x sample_id...\n")
pb <- aggregateAcrossCells(
  sce,
  id = colData(sce)[, c("cell_type", "sample_id")]
)
cat("Pseudobulk matrix:", ncol(pb), "samples x", nrow(pb), "genes\n")

# ── 3. DE for each cell type ─────────────────────────────────────────────────
cell_types <- unique(pb$cell_type)
cat("Running DE for", length(cell_types), "cell types\n\n")

all_results <- list()

for (ct in cell_types) {
  cat("Processing cell type:", ct, "\n")

  pb_ct <- pb[, pb$cell_type == ct]

  # Need at least 3 samples per condition
  n_test    <- sum(pb_ct$condition == cond_test)
  n_control <- sum(pb_ct$condition == cond_control)

  if (n_test < 3 || n_control < 3) {
    cat("  SKIP: insufficient replicates (", cond_test, "=", n_test,
        ",", cond_control, "=", n_control, ")\n")
    cat("  At least 3 biological replicates per condition are required.\n")
    next
  }

  # Design matrix
  condition <- factor(pb_ct$condition, levels=c(cond_control, cond_test))
  design    <- model.matrix(~ condition)

  # Filter low-count genes
  keep   <- filterByExpr(counts(pb_ct), design)
  pb_ct  <- pb_ct[keep, ]
  cat("  Genes after filtering:", nrow(pb_ct), "\n")

  # limma-voom: precision weights model the mean-variance relationship
  v   <- voom(counts(pb_ct), design, plot=FALSE)
  fit <- lmFit(v, design)
  fit <- eBayes(fit)

  # Extract results
  res <- topTable(
    fit,
    coef    = paste0("condition", cond_test),
    number  = Inf,
    sort.by = "P"
  )
  res$gene      <- rownames(res)
  res$cell_type <- ct
  res$significant <- res$adj.P.Val < opt$fdr & abs(res$logFC) > opt$logfc

  n_sig <- sum(res$significant, na.rm=TRUE)
  cat("  Significant DE genes (FDR<", opt$fdr,
      ", |logFC|>", opt$logfc, "):", n_sig, "\n")

  # Save per-cell-type results
  ct_safe <- gsub("[^A-Za-z0-9_]", "_", ct)
  out_csv  <- file.path(opt$outdir, paste0("de_", ct_safe, "_limma_voom.csv"))
  write.csv(res, out_csv, row.names=FALSE)

  # Volcano plot
  make_volcano(res, ct, opt$fdr, opt$logfc, opt$outdir, ct_safe)

  all_results[[ct]] <- res
}

# ── 4. Combined results table ────────────────────────────────────────────────
if (length(all_results) > 0) {
  combined <- do.call(rbind, all_results)
  write.csv(combined,
            file.path(opt$outdir, "all_cell_types_limma_voom.csv"),
            row.names=FALSE)
  cat("\nCombined results written to:",
      file.path(opt$outdir, "all_cell_types_limma_voom.csv"), "\n")
  cat("Total significant DE genes across all cell types:",
      sum(combined$significant, na.rm=TRUE), "\n")
} else {
  cat("WARNING: No cell types had sufficient replicates for DE analysis.\n")
  cat("Check that your h5ad contains 'condition' and 'sample_id' in obs.\n")
}

# ── Helper: volcano plot ──────────────────────────────────────────────────────
make_volcano <- function(res, cell_type, fdr_thresh, logfc_thresh,
                         outdir, ct_safe) {
  res$color <- "ns"
  res$color[res$adj.P.Val < fdr_thresh & res$logFC  >  logfc_thresh] <- "up"
  res$color[res$adj.P.Val < fdr_thresh & res$logFC  < -logfc_thresh] <- "down"

  top_genes <- head(res[res$significant, "gene"], 15)

  p <- ggplot(res, aes(x=logFC, y=-log10(adj.P.Val),
                       color=color, label=gene)) +
    geom_point(alpha=0.6, size=1.5) +
    geom_text_repel(
      data=res[res$gene %in% top_genes, ],
      size=3, max.overlaps=20
    ) +
    scale_color_manual(values=c(up="firebrick", down="steelblue", ns="grey70")) +
    geom_vline(xintercept=c(-logfc_thresh, logfc_thresh),
               linetype="dashed", color="grey50") +
    geom_hline(yintercept=-log10(fdr_thresh),
               linetype="dashed", color="grey50") +
    labs(
      title=paste("Volcano plot:", cell_type),
      subtitle=paste(cond_test, "vs", cond_control),
      x="log2 Fold Change", y="-log10(adj. p-value)"
    ) +
    theme_bw() +
    theme(legend.position="none")

  ggsave(
    file.path(outdir, paste0("volcano_", ct_safe, ".pdf")),
    p, width=7, height=6
  )
}

cat("\nDone.\n")
