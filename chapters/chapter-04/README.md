# Chapter 4: Code Versioning

This folder contains all code and guides for Chapter 4 of the book.

## The problem

You wrote a notebook in Chapter 3. It works. You changed it.
Now it doesn't work. What changed? When? Why?

Version control answers these questions. But the textbook version
of git — `add`, `commit`, `push` — covers about 20% of what you
actually need when working on a real biomedical workflow with
collaborators, forks, and cloud execution platforms.

This chapter covers the other 80%.

## The driving question

> *How do I manage code across my fork, an institution's repository,
> and a cloud execution platform — without losing work or breaking
> the production pipeline?*

This is not hypothetical. Every example in this chapter comes from
real development of the NIH-NLM sc-nsforest-qc-nf pipeline
(Chapters 7 and 9).

## What this chapter does

**4.1 Why Git and GitHub?**
Motivation and setup in the JupyterLab workspace. Why version
control is not optional in computational biology.

**4.2 GitHub Auth Login**
How to authenticate from within a JupyterLab terminal — the
first practical hurdle every researcher hits.

**4.3 Git Routine 1: Fork and Sync**
Reusing an available repository with fork, and how to keep in
sync with a parent project. This section includes a complete
survival guide for multi-remote workflows drawn from real
pipeline development — cherry-picking, the clean-main pattern,
fork patterns (rebase / params file / cherry-pick), the diff
surface area principle, and recovering from diverged histories.

**4.4 Git Routine 2: Extend and Collaborate**
Extend your current code and use Git and GitHub to keep track
of changes and collaborate with others.

## Files

```
chapter-04/
+-- README.md                               <- this file
+-- FEEDBACK.md                             <- how to comment on this chapter
+-- 01_git_survival_guide.md                <- 4.3 in depth: multi-remote workflows
```

## Key lessons applied

- **Lesson 4:** Write and test a big program in small pieces —
  applies to commits too. Small, focused commits are testable.
- **Lesson 10:** Document, document, document — commit messages
  are documentation. Branch names are documentation.

## New concepts introduced in this chapter

- Your fork will diverge from upstream. Plan for it.
- **Minimise the diff surface area** between your fork and upstream —
  put customisations in files upstream will never touch.
- The params-file pattern: your configuration in `params/`, conflict-free forever.
- Cherry-pick is your scalpel. Merge is your sledgehammer.
  Know when to use each.
- Tag container images with commit SHAs, not `:latest`.
  Cloud platforms cache aggressively.

## Prerequisites

- A GitHub account ([github.com](https://github.com))
- Git installed locally (`git --version`)
- A terminal you are comfortable typing in

## Next

-> **Chapter 5:** Containerization with Environment Control
