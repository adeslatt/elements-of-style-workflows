# Elements of Style in Creating Workflows for Biomedical Research

**github.com/adeslatt/elements-of-style-workflows**

This repository is the living companion to the book
*"Elements of Style in Creating Workflows for Biomedical Research"*
by Anne Deslattes Mays, published by Springer Nature.

Every piece of code, every container, every workflow in this repository
corresponds directly to a chapter in the book. You can read the book and
run the code. You can run the code and understand the book.
That is the point.

---

## The Dataset

We use a single dataset throughout the book as our teaching thread:

**PRJEB80304** — *Transcriptional profiling of healthy versus cystic fibrosis
human endometrial organoids upon hormonal exposure*
European Nucleotide Archive (ENA), bulk RNA-seq.

CF is well-known as a lung disease. Less studied is its impact on female
fertility. CF women experience difficulties getting pregnant, but the
role of the endometrium — the inner lining of the womb, critical for
embryo implantation — has barely been examined.

This dataset addresses that gap directly. Endometrial organoids were
derived from CF patients and healthy controls, then exposed to hormones
mimicking phases of the menstrual cycle:

| Condition | Abbreviation | Mimics |
|-----------|-------------|--------|
| No hormone (control) | EOM | baseline / proliferative baseline |
| Estradiol | E2 | proliferative phase |
| Estradiol + progesterone + cAMP + XAV-939 | EPCX | mid-secretory phase |

**The driving question:**
> *Does CF alter the transcriptional response of endometrial organoids
> to hormonal exposure — and if so, in which genes and pathways?*

This question threads through every chapter. We first glimpse an answer
in Chapter 3. We answer it properly in Chapter 9.

---

## Repository Structure

```
elements-of-style-workflows/
│
├── README.md                         ← you are here
├── LICENSE                           ← MIT
│
├── chapters/
│   ├── chapter-03/
│   │   ├── README.md                 ← Chapter 3 overview
│   │   ├── eye-candy/                ← ★ The teaser: volcano plot in 10 min
│   │   │   ├── 01_volcano_teaser.ipynb   (R kernel in JupyterLab)
│   │   │   ├── environment.yml
│   │   │   └── data/README.md        ← how to get the 6-sample count matrix
│   │   ├── 01_explore_metadata.ipynb ← Step 1: understand the dataset
│   │   ├── 02_qc_and_clustering.ipynb← Step 2: Scanpy QC → h5ad
│   │   └── environment.yml           ← Python/Scanpy environment
│   │
│   ├── chapter-04/                   ← Git & GitHub (this repo is the example)
│   ├── chapter-05/                   ← Containerization
│   ├── chapter-06/                   ← Workflow deployment
│   ├── chapter-07/                   ← Nextflow development
│   │
│   └── chapter-09/
│       ├── sc-nsforest-fork/         ← Fork of NIH-NLM workflow + instructions
│       └── deseq2-rmd/               ← ★ R pages: bulk DE + pseudobulk + cross-validation
│           ├── 01_bulk_deseq2_all_samples.Rmd
│           ├── 02_pseudobulk_limma_voom.Rmd
│           └── 03_cross_validation.Rmd
│
├── data/
│   ├── metadata/                     ← ENA sample sheets (not committed)
│   └── test-data/                    ← small inputs for CI
│
├── workflows/
│   ├── fetch-sra/                    ← Download runs from ENA/SRA
│   ├── h5ad-conversion/              ← FASTQ → STARsolo → Scanpy → h5ad
│   ├── pseudobulk-de/                ← pseudobulk aggregation → limma-voom
│   └── bulk-de/                      ← bulk RNA-seq → DESeq2/limma (Chapter 3 & 9)
│
├── containers/
│   ├── scanpy-qc/                    ← Single-purpose: QC + clustering
│   │   ├── Dockerfile
│   │   └── scanpy_qc.py
│   └── limma-voom/                   ← Single-purpose: pseudobulk DE
│       ├── Dockerfile
│       └── pseudobulk_de.R
│
├── notebooks/                        ← exploratory scratch notebooks
├── docs/                             ← GitHub Pages source
│
└── .github/
    ├── workflows/ci.yml              ← GitHub Actions: lint + validate + test
    └── ISSUE_TEMPLATE/               ← feedback form templates
```

## Two analytical tracks

**Track 1 — Single-cell QC** (Chapters 3, 5, 7, 9)
```
FASTQ → STARsolo → Scanpy QC → h5ad
                                  ↓
                    Fork of NIH-NLM sc-nsforest-qc-nf
                    (NSForest markers + silhouette scores)
                                  ↓
                         ~50 artifacts on GitHub Pages
```

**Track 2 — Differential expression** (Chapters 3, 9)
```
Chapter 3 teaser:   6-sample bulk DESeq2 → volcano plot (eye candy)
                                  ↓
Chapter 9 full:     all samples bulk DESeq2/limma   ← standalone
                    pseudobulk limma-voom from h5ad  ← Squair et al. correct approach
                    cross-validation: do they agree? ← the payoff
```

---

## Getting Started

### Prerequisites

- GitHub account → [github.com](https://github.com)
- (Optional) Lifebit Cloud account → [lifebit.ai](https://lifebit.ai)
- (Optional) Docker Desktop → [docker.com](https://docker.com)

You do **not** need any of these to read the book.
You need them to run the code.
Chapter 3 walks you through setting up each one from scratch.

### Running the test workflow

```bash
# Clone this repository
git clone https://github.com/adeslatt/elements-of-style-workflows.git
cd elements-of-style-workflows

# Run the h5ad conversion workflow with test data
nextflow run workflows/h5ad-conversion/main.nf \
  -profile test,docker \
  --outdir ./results
```

---

## Chapter Index

| Chapter | Topic | Key code in this repo |
|---------|-------|----------------------|
| 3 | Reasoning — first analysis | `chapters/chapter-03/`, `notebooks/` |
| 4 | Git & GitHub | This repo itself |
| 5 | Containerization | `containers/` |
| 6 | Workflow deployment | `workflows/` |
| 7 | Nextflow development | `workflows/h5ad-conversion/` |
| 9 | Single cell case study | `workflows/pseudobulk-de/`, fork of NIH-NLM workflow |

---

## The NIH-NLM Workflow (sc-nsforest-qc-nf)

Chapter 9 demonstrates forking and adapting a real workflow
from a collaborating institution. The original lives at:

**[github.com/NIH-NLM/sc-nsforest-qc-nf](https://github.com/NIH-NLM/sc-nsforest-qc-nf)**

The fork used in Chapter 9 lives at:

**[github.com/adeslatt/sc-nsforest-qc-nf](https://github.com/adeslatt/sc-nsforest-qc-nf)**
*(to be created in Chapter 4)*

The one change we make: redirect `publishDir` from the NIH S3 bucket
to our own `./results` directory and GitHub Pages.

---

## Feedback

Found a bug? Have a question about a specific result?
Every chapter folder has a `FEEDBACK.md` with links to open
a pre-filled GitHub Issue.

Or open an issue directly:
[github.com/adeslatt/elements-of-style-workflows/issues/new](https://github.com/adeslatt/elements-of-style-workflows/issues/new)

---

## License

MIT — use freely, cite generously.

## Citation

> Deslattes Mays, A. (2026). *Elements of Style in Creating Workflows
> for Biomedical Research*. Springer Nature.

---

*"Computers and software are only as able as the user that uses them.
If you do not know what right is, how will you be able to judge the outcome?"*
