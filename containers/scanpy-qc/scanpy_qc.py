#!/usr/bin/env python3
"""
scanpy_qc.py — Single-purpose QC and h5ad conversion script.

Takes a 10x MEX directory (from STARsolo or CellRanger) and produces
a clustered h5ad file with cell type labels in obs['cell_type'].

Usage:
    python scanpy_qc.py \
        --input  path/to/Solo.out/GeneFull/filtered/ \
        --output sample_name_processed.h5ad \
        --sample-id SAMPLE_NAME \
        --condition CF|Control \
        --min-genes 200 \
        --max-mt-pct 20 \
        --leiden-resolution 0.5

Lesson 2: pseudocode first.
    1. Load count matrix
    2. Apply QC filters (min genes, max MT%)
    3. Normalize and log-transform
    4. Find highly variable genes
    5. PCA → neighbors → UMAP → Leiden clustering
    6. Write h5ad with cell_type labels in obs

Lesson 5: test input for plausibility at every step.
"""

import argparse
import sys
import scanpy as sc
import pandas as pd
import numpy as np


def parse_args():
    parser = argparse.ArgumentParser(
        description="Scanpy QC: MEX directory → clustered h5ad"
    )
    parser.add_argument("--input",  required=True,
                        help="Path to 10x MEX filtered/ directory")
    parser.add_argument("--output", required=True,
                        help="Output .h5ad file path")
    parser.add_argument("--sample-id", required=True,
                        help="Sample identifier (stored in obs['sample_id'])")
    parser.add_argument("--condition", required=True,
                        choices=["CF", "Control"],
                        help="Biological condition: CF or Control")
    parser.add_argument("--min-genes", type=int, default=200,
                        help="Minimum genes per cell (default: 200)")
    parser.add_argument("--max-mt-pct", type=float, default=20.0,
                        help="Maximum mitochondrial % per cell (default: 20)")
    parser.add_argument("--leiden-resolution", type=float, default=0.5,
                        help="Leiden clustering resolution (default: 0.5)")
    return parser.parse_args()


def validate_input(input_path):
    """Lesson 5: test input for plausibility."""
    import os
    required_files = ["matrix.mtx.gz", "features.tsv.gz", "barcodes.tsv.gz"]
    for f in required_files:
        full = os.path.join(input_path, f)
        if not os.path.exists(full):
            print(f"ERROR: Expected file not found: {full}", file=sys.stderr)
            print("Is this a valid 10x MEX filtered/ directory?", file=sys.stderr)
            sys.exit(1)
    print(f"Input validated: {input_path}")


def run_qc(adata, min_genes, max_mt_pct):
    """Apply standard QC filters. Returns filtered AnnData."""
    n_before = adata.n_obs
    print(f"Cells before QC: {n_before}")

    # Basic filters
    sc.pp.filter_cells(adata, min_genes=min_genes)
    sc.pp.filter_genes(adata, min_cells=3)

    # Mitochondrial gene annotation
    adata.var["mt"] = adata.var_names.str.startswith("MT-")
    sc.pp.calculate_qc_metrics(
        adata, qc_vars=["mt"], percent_top=None, log1p=False, inplace=True
    )

    # Filter high-MT cells (likely dead/damaged)
    adata = adata[adata.obs.pct_counts_mt < max_mt_pct].copy()

    n_after = adata.n_obs
    print(f"Cells after QC: {n_after} ({n_before - n_after} removed)")

    # Lesson 5: sanity check — warn if we lost more than 30%
    if n_after < n_before * 0.7:
        print(
            f"WARNING: Removed {(1 - n_after/n_before)*100:.1f}% of cells. "
            "Consider adjusting --max-mt-pct or --min-genes.",
            file=sys.stderr
        )

    return adata


def normalize_and_cluster(adata, leiden_resolution):
    """Normalize, find variable genes, run PCA/UMAP/Leiden."""

    # Normalize to 10,000 counts per cell, then log-transform
    sc.pp.normalize_total(adata, target_sum=1e4)
    sc.pp.log1p(adata)

    # Store raw counts for downstream DE (required by pseudobulk methods)
    adata.raw = adata

    # Highly variable genes
    sc.pp.highly_variable_genes(
        adata, min_mean=0.0125, max_mean=3, min_disp=0.5
    )
    print(f"Highly variable genes: {adata.var.highly_variable.sum()}")

    # PCA
    sc.tl.pca(adata, svd_solver="arpack")

    # Neighbors graph
    sc.pp.neighbors(adata, n_neighbors=10, n_pcs=40)

    # UMAP
    sc.tl.umap(adata)

    # Leiden clustering — results stored in obs['cell_type']
    # This is what NSForest will read in Chapter 9
    sc.tl.leiden(
        adata,
        resolution=leiden_resolution,
        key_added="cell_type"
    )
    n_clusters = adata.obs["cell_type"].nunique()
    print(f"Leiden clusters (resolution={leiden_resolution}): {n_clusters}")
    print(adata.obs["cell_type"].value_counts().to_string())

    return adata


def main():
    args = parse_args()

    # ── 1. Validate input ────────────────────────────────────────────────
    validate_input(args.input)

    # ── 2. Load count matrix ─────────────────────────────────────────────
    print(f"Loading: {args.input}")
    adata = sc.read_10x_mtx(
        args.input,
        var_names="gene_symbols",
        cache=True
    )
    adata.var_names_make_unique()
    print(f"Loaded: {adata.n_obs} cells, {adata.n_vars} genes")

    # ── 3. Add sample metadata to obs ────────────────────────────────────
    # This metadata travels with the cells through the entire analysis
    adata.obs["sample_id"]  = args.sample_id
    adata.obs["condition"]  = args.condition
    adata.obs["dataset"]    = "PRJEB80304"

    # ── 4. QC ────────────────────────────────────────────────────────────
    adata = run_qc(adata, args.min_genes, args.max_mt_pct)

    # ── 5. Normalize and cluster ─────────────────────────────────────────
    adata = normalize_and_cluster(adata, args.leiden_resolution)

    # ── 6. Write output ──────────────────────────────────────────────────
    adata.write_h5ad(args.output)
    print(f"Written: {args.output}")
    print(f"  {adata.n_obs} cells × {adata.n_vars} genes")
    print(f"  obs columns: {list(adata.obs.columns)}")
    print(f"  NSForest input: obs['cell_type'] = {adata.obs['cell_type'].unique()[:5]}...")


if __name__ == "__main__":
    main()
