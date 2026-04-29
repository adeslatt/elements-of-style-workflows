# Chapter 7 — Deeper Dive: Module Output Declarations

Notes for Anne to expand into prose. Drawn from the live debugging session
on `sc-nsforest-qc-nf` (2026-04-27 → 2026-04-29).

The teaching arc: **the way a module declares its outputs is a contract with
every downstream consumer. A sloppy contract pushes work onto the consumer.
A precise contract makes consumers trivial.**

---

## Section title (suggested)

*Two ways to declare module outputs — and why the second one scales*

---

## The setup

A Nextflow process can declare its outputs in two shapes:

**Pattern A — one fat tuple, all files in one emit**

```groovy
output:
    tuple val(meta), path("*.csv"), path("*.pkl"), emit: complete
```

**Pattern B — one named emit per file kind**

```groovy
output:
    tuple val(meta), path("*_medians.csv"),         emit: csv
    tuple val(meta), path("*_medians_symbols.csv"), emit: csv_symbols, optional: true
    tuple val(meta), path("*_medians.pkl"),         emit: pkl
    tuple val(meta), path("*_medians_symbols.pkl"), emit: pkl_symbols, optional: true
```

Both compile. Both run. Pattern A looks compact. Pattern B looks verbose.
The compactness of A is a debt; the verbosity of B is the receipt.

---

## Why Pattern A is a footgun (the real story from the field)

Walk through this as a war story. It's almost more important than the
abstract argument.

**Setup:** the original `prep_medians.nf` used `path("*.csv")`. One CSV
existed. Everything worked.

**Change:** added a second CSV (`_medians_symbols.csv`) for human readers.

**Failure:** every Nextflow process that consumed `prep_medians_process.out.complete`
and interpolated `${medians_csv}` into a Bash script suddenly passed **two
filenames** where the CLI expected one. The pipeline died on AWS Batch
with `Got unexpected extra arguments`.

**The signal:** the bug wasn't in the consumer. The consumer hadn't changed.
The producer's contract had silently widened, and Nextflow gladly carried
the wider payload through. **A greedy glob (`*.csv`) is a loaded gun the
moment a second matching file ever appears.**

This is the central teaching point. Don't bury it.

---

## The four merits of Pattern B

After the war story, lay out the merits cleanly:

1. **Self-documenting.** The output block tells the reader *exactly* what
   files the process produces and what they're called. Pattern A forces the
   reader into the script body to find out.

2. **Glob safety.** Disjoint globs match the files you mean and only those
   files. Crucial caveat → see the Glob Disjointness Rule below.

3. **Consumer simplicity.** No destructure-and-discard at the consumer. No
   positional `items[1]`, `items[2]` indexing in aggregation steps. Channel
   topology reads top-to-bottom.

4. **`optional: true` becomes ergonomic.** When some outputs are conditional
   (here: the `_symbols` files only exist when `adata.var['gene_symbol']`
   is present), declaring each as its own emit lets you mark them optional
   independently. With the fat tuple, the whole tuple is required-or-not.

---

## The Glob Disjointness Rule

This deserves a small inset box. It's the single non-obvious rule that
makes Pattern B safe.

> **Globs in named emits do not subtract.** A file matched by two globs
> appears in both emits. Make your globs **disjoint** (mutually exclusive),
> not just **distinct** (different-looking).

Example to show in the book:

```groovy
// WRONG — looks fine, broken in practice
tuple val(meta), path("*.csv"),         emit: csv
tuple val(meta), path("*symbols.csv"),  emit: csv_symbols
```

`*.csv` matches anything ending in `.csv`, **including** `*_symbols.csv`.
The same physical file appears in both channels. The `csv` emit silently
becomes a list-in-a-slot, and we're back to the original failure.

```groovy
// RIGHT — disjoint by construction
tuple val(meta), path("*medians.csv"),         emit: csv
tuple val(meta), path("*medians_symbols.csv"), emit: csv_symbols
```

`medians_symbols.csv` ends in `_symbols.csv`, not `medians.csv`, so the
first glob excludes it. Pattern: encode the **distinguishing suffix** in
the glob, not the trailing file extension.

---

## When Pattern A is fine (don't over-prescribe)

If a process produces a single, atomic, always-co-emitted bundle that every
consumer always consumes whole, Pattern A is shorter and equally correct.
Pattern B earns its keep at the **joints** — where channels split, fan out,
or get cherry-picked downstream — not in tiny one-shot processes that have
a single consumer that always takes everything.

The rule of thumb: **as soon as a single consumer wants a subset of the
outputs, switch to Pattern B.** That's the smell.

---

## The naming smell: `emit: complete` / `emit: results` / `emit: out`

Inset note worth landing.

When you name an emit `complete`, you've told the reader nothing except
"this is the whole output." Specific names — `csv`, `pkl`, `markers`,
`histograms`, `cluster_order` — survive refactors and document themselves.
A reader scanning the publish block sees `prep_medians_process.out.csv`
and knows immediately what flows there. They see `prep_medians_process.out.complete`
and have to open the module file.

---

## The publish-block smoking gun (broader lesson)

The case study material here is `main.nf` Step 9 — the publish aggregation.
After we refactored `prep_medians` and `prep_binary_scores` to Pattern B,
those modules contribute eight clean lines:

```groovy
prep_binary_scores_process.out.csv,
prep_binary_scores_process.out.csv_symbols,
prep_binary_scores_process.out.pkl,
prep_binary_scores_process.out.pkl_symbols,
prep_medians_process.out.csv,
prep_medians_process.out.csv_symbols,
prep_medians_process.out.pkl,
prep_medians_process.out.pkl_symbols,
```

The other modules — still on Pattern A with greedy globs — contribute
either:

- `.map { items -> tuple(items[0], [items[1], items[2]].flatten())}`
  (positional indexing because the upstream emit is a fat tuple)
- `.map { meta, files -> tuple(meta, files) }`
  (no-op identity map left over from when the emit was wider)

Two takeaways for the chapter:

1. **The complexity in the consumer is the bill from the producer.**
   Every `[items[1], items[2]].flatten()` is the consumer paying for an
   imprecise upstream contract.

2. **No-op identity `.map`s are a smell of architectural drift.** They
   look like work; they're scar tissue. When you see one, ask: *what shape
   was this channel when this `.map` was first written, and does the
   current shape still need it?*

The cleanest possible publish block would be a flat list of named-emit
references — no `.map`, no flattening, no normalization. That's the target.

---

## Suggested chapter structure for this section

1. **The two patterns** (side-by-side code, Pattern A vs Pattern B)
2. **The war story** (the symbols-CSV bug)
3. **The four merits** (self-documenting, glob safety, consumer simplicity,
   optional ergonomics)
4. **Inset: the Glob Disjointness Rule**
5. **Inset: the naming smell** (`complete` / `results` / `out`)
6. **When Pattern A is fine** (don't over-prescribe)
7. **Case study: the publish block** (consumer complexity = upstream debt)
8. **Exercise:** give the reader the original `prep_medians.nf` + the
   failing AWS Batch error and ask them to find the bug. Then ask them
   to refactor to Pattern B.

---

## Cross-references

- The companion code lives in `sc-nsforest-qc-nf` at:
  - `modules/nsforest/prep_medians.nf` (Pattern B example)
  - `modules/nsforest/prep_binary_scores.nf` (Pattern B example)
  - `modules/nsforest/dendrogram.nf` (Pattern A — to refactor; see live
    smells: greedy `*.csv` in `stats`, vestigial `path(h5ad)` re-forward,
    aspirational `*.{csv,svg,html,log}` in `results`)
  - `modules/nsforest/merge_nsforest_results.nf` (Pattern A — 5-element
    fat tuple)
  - `modules/nsforest/filter_adata.nf` (Pattern A — h5ad + multi-extension
    glob)
  - `main.nf` Step 9 — publish aggregation (the smoking gun)

- Git commit walking the bug-fix arc: `bed0d88` (introduces the second
  CSV, breaks the contract) → `55c760f` (initial container fix attempt
  with selector typo) → the named-emit refactor (final fix).
