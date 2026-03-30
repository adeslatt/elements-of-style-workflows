# Chapter 3 — Eye Candy: Your First Volcano Plot

This folder contains everything needed to produce your first
differential expression result from the CF endometrial organoid
dataset — in a single notebook, without downloading raw data.

## What this is

A self-contained teaser. Six samples (3 CF, 3 healthy), one hormonal
condition, a pre-prepared count matrix, and a DESeq2 analysis that
produces a volcano plot in under ten minutes.

The biological question driving this notebook:

> *Are there genes differentially expressed between CF and healthy
> endometrial organoids?*

If yes — and there are — we have a dataset worth the next nine chapters.

## What PRJEB80304 is

Female CF patients experience fertility difficulties. The endometrium
— the inner lining of the womb, essential for embryo implantation —
is poorly studied in CF. This dataset fills that gap using organoids:
lab-grown tissue models derived from endometrial biopsies of CF and
healthy women, exposed to hormones mimicking the menstrual cycle.

Three conditions: EOM (no hormone), E2 (estradiol), EPCX
(estradiol + progesterone + cAMP + XAV-939 Wnt inhibitor).

## The important caveat

This is a starting point, not a conclusion.

Chapter 9 replaces this with pseudobulk limma-voom on all samples
across all three hormonal conditions — the statistically correct
approach (Squair et al. 2021, Nature Communications).

The volcano plot you make here motivates Chapter 9.
Chapter 9 is where you trust the results.

## Files

```
eye-candy/
├── README.md                          ← this file
├── FEEDBACK.md                        ← leave comments
├── environment.yml                    ← R + DESeq2 for JupyterLab
├── 01_volcano_teaser.ipynb            ← the notebook (R kernel)
└── data/
    └── README.md                      ← how to get the count matrix
```

## Running it

```bash
conda env create -f environment.yml
conda activate elements-ch03-r
jupyter lab
# Open 01_volcano_teaser.ipynb
```

## Next

→ Chapter 4: version-control this notebook
→ Chapter 5: containerize the DESeq2 environment
→ Chapter 9: pseudobulk limma-voom, all samples, all conditions
