# containers/scanpy-qc/Dockerfile
#
# Single-purpose container: Scanpy QC and h5ad conversion
#
# Lesson 3: one container, one job.
# This container does exactly one thing: take count matrices
# from STARsolo or CellRanger, apply QC filters, cluster cells,
# and write an h5ad file with cell type labels in obs.
#
# It does NOT do differential expression.
# That is the limma-voom container's job.

FROM python:3.11-slim

LABEL maintainer="Anne Deslattes Mays <adeslatt@scitechcon.org>"
LABEL description="Scanpy QC and h5ad conversion for PRJEB80304"
LABEL version="1.0.0"

# Install system dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    libhdf5-dev \
    && rm -rf /var/lib/apt/lists/*

# Install Python packages — pinned versions for reproducibility
# Lesson 4: test each component; pinned versions = reproducible tests
RUN pip install --no-cache-dir \
    scanpy==1.9.8 \
    anndata==0.10.7 \
    pandas==2.1.4 \
    numpy==1.26.4 \
    leidenalg==0.10.2 \
    python-igraph==0.11.6 \
    umap-learn==0.5.6 \
    matplotlib==3.8.4

# Copy the QC script
COPY scanpy_qc.py /opt/scanpy_qc.py

# Entry point — called by the Nextflow process
ENTRYPOINT ["python", "/opt/scanpy_qc.py"]
