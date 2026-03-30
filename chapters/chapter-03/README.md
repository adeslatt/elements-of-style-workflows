# Chapter 3: Reasoning — Ask a Better Question

This folder contains all code for Chapter 3 of the book.

## The dataset

**PRJEB80304** — *Transcriptional profiling of healthy versus cystic fibrosis
human endometrial organoids upon hormonal exposure* (ENA, bulk RNA-seq)

CF is usually discussed as a lung disease. But CF also affects female
fertility — CF women experience difficulties getting pregnant, and the
role of the endometrium has barely been studied.

This dataset addresses that directly. Endometrial organoids were derived
from CF patients and healthy women, then exposed to hormones mimicking
phases of the menstrual cycle:

| Condition | Code | What it mimics |
|-----------|------|----------------|
| No hormone | EOM | Baseline |
| Estradiol | E2 | Proliferative phase |
| Estradiol + progesterone + cAMP + XAV-939 | EPCX | Mid-secretory phase |

## The driving question

> *Does CF alter the transcriptional response of endometrial organoids
> to hormonal exposure — and if so, in which genes and pathways?*

This is the question we carry through every chapter. Chapter 3 gives
us our first look at the answer. Chapter 9 answers it properly.

## What this chapter does

Chapter 3 is where you first touch real data.
Before we write a workflow, we write a question.
Then we answer it — in a notebook, by hand.

The notebooks here form the prototype for everything
that follows in Chapters 5–9.

## Files

```
chapter-03/
├── README.md                         ← this file
├── FEEDBACK.md                       ← how to comment on this chapter's code
├── 01_explore_metadata.ipynb         ← Step 1: understand what we have
├── 02_qc_and_clustering.ipynb        ← Step 2: Scanpy QC → h5ad
├── 03_first_de_analysis.ipynb        ← Step 3: DESeq2 volcano plot
├── environment.yml                   ← conda environment (Python/Scanpy)
│
└── eye-candy/                        ← ★ The teaser
    ├── 01_volcano_teaser.ipynb       ← Bulk DESeq2 → volcano plot (R kernel)
    ├── environment.yml               ← conda environment (R/DESeq2)
    └── data/README.md                ← how to get the 6-sample count matrix
```

## Running the notebooks

```bash
# Python notebooks (01, 02, 03)
conda env create -f environment.yml
conda activate elements-ch03
jupyter lab

# R notebook (eye-candy/01_volcano_teaser.ipynb)
conda env create -f eye-candy/environment.yml
conda activate elements-ch03-r
jupyter lab
```

Or launch a JupyterLab workspace on Lifebit — Chapter 3 walks
through this step by step with no local setup required.

## Key concepts introduced

- **Lesson 2:** Write in pseudocode first, then translate
- **Lesson 5:** Test input for plausibility (QC filters)
- **Lesson 6:** Use tested packages (Scanpy, DESeq2, EnhancedVolcano)
- **Preview of Chapter 9:** Why the Wilcoxon rank-sum test is the
  wrong choice for single-cell differential expression

## Next

→ **Chapter 4:** version-control these notebooks with Git and GitHub
