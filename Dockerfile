FROM bioconductor/bioconductor_docker@sha256:5053f59de1c1a79b5a05d820ba722bae62ded0c1042e547189aa0226f111ea7e

# 1. Pin CRAN & Bioconductor to an immutable Posit Package Manager date snapshot
ARG SNAPSHOT_DATE=2025-04-01
ENV CRAN_REPO="https://p3m.dev/cran/${SNAPSHOT_DATE}"


RUN Rscript -e " \
  options(repos = c(CRAN = Sys.getenv('CRAN_REPO'))); \
  BiocManager::install(version = '3.20', update = FALSE, ask = FALSE); \
  install.packages(c('devtools', 'roxygen2', 'testthat', 'lintr', 'rcmdcheck')) \
"

# 2. Install hash-pinned aider-chat into an isolated virtual environment
COPY requirements.lock /tmp/requirements.lock
RUN python3 -m venv /opt/aider-venv && \
    /opt/aider-venv/bin/pip install --no-cache-dir --require-hashes -r /tmp/requirements.lock && \
    rm -f /tmp/requirements.lock

ENV PATH="/opt/aider-venv/bin:/opt/orchestrator/bin:${PATH}"

WORKDIR /workspace
ENTRYPOINT ["ai-run-workers"]
