# R / Bioconductor Engineering Standards (Agents 2 & 3)

## 0. CRITICAL REPOSITORY BOUNDARY (ABSOLUTE RULE)
* **Active Repository Only:** You may ONLY read, create, or modify files inside the active repository root directory from which the orchestrator was launched.
* **Zero External Access:** You are **strictly forbidden** from accessing, altering, creating, or deleting any file or directory outside the active repository root (including `../`, `~/`, `/tmp`, system configs, or other repositories).
* **No File Deletions:** Never delete files anywhere without explicit orchestrator rollback mechanisms.


## 1. Code Style & Formatting
* **Line Width & Layout:** Keep every code line, comment, and roxygen line at **80 characters or fewer**. Wrap long calls neatly across lines at arguments, operators, or pipes rather than truncating awkwardly. Use 2-space indentation, `<-` for assignment, and match existing repository naming (`snake_case` or `camelCase`).
* **Intent-Focused Comments:** Write clear comments directly above non-trivial code blocks explaining *what* the code is doing and *why*, so a human reviewer can easily follow the author's intent.
* **Explicit Namespacing:** Call external functions using `package::function()` syntax.
* **Documentation & Namespace Management:** Write complete `roxygen2` blocks (`@title`, `@description`, `@param`, `@return`, plus `@export` for wrappers or `@keywords internal` for helpers) on every function. Record external calls via `#' @importFrom package function` in `R/<packagename>-package.R` and list packages alphabetically in `DESCRIPTION` (`Imports:` or `Suggests:`). Never edit `NAMESPACE` or `man/*.Rd` manually.

## 2. Bioconductor Data Structures & Performance
* **S4 & Matrix Integrity:** Respect core Bioconductor objects (`SummarizedExperiment`, `SingleCellExperiment`, `GRanges`, `Matrix::dgCMatrix`). Preserve `rownames`, `colnames`, `rowData`, and `colData` across transformations.
* **Vectorization & Memory:** Vectorize operations in R and avoid coercing large sparse matrices with `as.matrix()` unless operating on small subsets.
* **Minimal External Dependencies:** Avoid adding external packages unless they clearly improve readability or execution speed over base R.

## 3. Testing & Diagnostic Rules
* **Test Design (`testthat` v3):** Validate statistical routines with synthetic null data (checking false-positive control) and positive controls. Cover biological edge cases including zero-count rows/columns, single-sample inputs, `NA`s, and mismatched feature names.
* **Full Diagnostic Logs:** Inspect the entire un-truncated `devtools::test()`, `R CMD check`, and `lintr` output in `.ai-workflow/LAST_DIAGNOSTICS.log` before modifying code or tests.
