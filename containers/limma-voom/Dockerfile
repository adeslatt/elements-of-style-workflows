# containers/limma-voom/Dockerfile
#
# Single-purpose container: pseudobulk differential expression
# using limma-voom.
#
# Lesson 3: one container, one job.
# This container takes an h5ad file and a sample metadata table,
# aggregates counts by cell type × patient (pseudobulk),
# and runs limma-voom DE for each cell type.
#
# It does NOT do QC or clustering.
# That is the scanpy-qc container's job.
#
# Why limma-voom?
# See Squair et al. (2021) Nature Communications 12:5692.
# Pseudobulk methods dramatically outperform cell-level tests
# (Wilcoxon, MAST) for single-cell differential expression.

FROM bioconductor/bioconductor_docker:RELEASE_3_18

LABEL maintainer="Anne Deslattes Mays <adeslatt@scitechcon.org>"
LABEL description="Pseudobulk limma-voom DE for single-cell data"
LABEL version="1.0.0"
LABEL reference="Squair et al. 2021 doi:10.1038/s41467-021-25960-2"

# Install R packages — pinned via Bioconductor release
RUN R -e "BiocManager::install(c( \
    'SingleCellExperiment', \
    'scuttle', \
    'limma', \
    'edgeR', \
    'DESeq2', \
    'zellkonverter' \
), ask=FALSE, update=FALSE)"

# Install CRAN packages
RUN R -e "install.packages(c('optparse', 'ggplot2', 'ggrepel'), \
    repos='https://cloud.r-project.org')"

# Copy the DE script
COPY pseudobulk_de.R /opt/pseudobulk_de.R

ENTRYPOINT ["Rscript", "/opt/pseudobulk_de.R"]
