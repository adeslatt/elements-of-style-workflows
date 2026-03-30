# data/ — Count matrix for the Chapter 3 teaser

This folder holds a 6-sample subset of bulk RNA-seq counts
from PRJEB80304, ready to run with the teaser notebook.

## File needed

`counts_6sample_subset.tsv` — gene × sample count matrix

Columns: `gene_id`, then one column per run accession (ERR...)
Rows: one per gene (Ensembl gene IDs, e.g. ENSG00000001626)

## How to obtain it

**Option A — Download pre-processed (recommended for beginners)**

A pre-processed 6-sample subset will be available at:
```
https://github.com/adeslatt/elements-of-style-workflows/releases
```

**Option B — Generate it yourself from ENA**

```bash
# Install tools
conda install -c bioconda sra-tools salmon

# Download run metadata from ENA
wget -O PRJEB80304_samples.tsv \
  'https://www.ebi.ac.uk/ena/portal/api/filereport?accession=PRJEB80304&result=read_run&fields=run_accession,sample_title,fastq_ftp&format=tsv'

# Choose 3 CF + 3 healthy runs from EOM (no hormone) condition
# then fetch and quantify with Salmon
# See workflows/bulk-de/README.md for the full Nextflow version
```

## The 6-sample subset

For the Chapter 3 teaser we use the **EOM condition only** (no hormone
exposure) — the simplest possible comparison between CF and healthy.

| Sample type | Condition | Code | n |
|-------------|-----------|------|---|
| CF | No hormone | EOM | 3 |
| Healthy | No hormone | EOM | 3 |

This isolates the baseline transcriptional difference between CF and
healthy endometrial organoids, before any hormonal effect is introduced.

Chapter 9 uses all samples across all three conditions (EOM, E2, EPCX)
to ask the richer question: does CF change how these organoids *respond*
to hormonal stimulation?

## Exact run accessions

To be added once we have downloaded and verified the ENA filereport.
Check `../../../../data/metadata/PRJEB80304_samples.tsv` after
running the wget command above.
