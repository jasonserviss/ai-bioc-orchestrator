# R / Bioconductor Repository Conventions
- **Style:** Follow Bioconductor coding standards (2-space indentation, `<-` for assignment, `snake_case` or `camelCase` consistent with existing package functions).
- **Data Structures:** Respect Bioconductor S4 classes (`SummarizedExperiment`, `SingleCellExperiment`, `GRanges`, `Matrix::dgCMatrix`). Preserve `rownames`/`colnames` and `colData`/`rowData` metadata.
- **Performance:** Vectorize R operations; avoid copying large sparse matrices into dense matrices (`as.matrix()`) unless explicitly required on small subsets.
- **Testing (`testthat` edition 3):**
  - Every statistical method must be tested against a synthetic null dataset (verifying uniform p-values / controlled false positives) and a positive control dataset.
  - Test biological edge cases: empty/zero-count cells or features, single-sample inputs, `NA` values, and mismatched feature names.
- Dependencies & Exports: Add any new required packages to DESCRIPTION (Imports or Suggests) and manage all exports and imports exclusively via roxygen2 tags (@export, @importFrom) in R/. Never edit NAMESPACE or man/*.Rd directly.
