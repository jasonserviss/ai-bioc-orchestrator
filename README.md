# ai-bioc-orchestrator

A multi-agent, test-driven AI coding orchestrator engineered specifically for **R and Bioconductor package development**. It enforces strict role isolation, top-down wrapper/helper decomposition, two-stage `testthat` validation, programmatic file-scope guards, and pluggable model routing across local hardware, HPC nodes, and enterprise APIs.

---

## Architecture & Agent Roles

`ai-bioc-orchestrator` coordinates three independent agents via disk artifacts inside `.ai-workflow/` (ignored locally via `.git/info/exclude`):

1. **Agent 1 — Principal Bioinformatics Architect (`ai-dev`)**
   * **Permissions:** Strictly **read-only** across the active repository (`templates/orchestrator-policy.toml`). Cannot modify `R/`, `src/`, `tests/`, or `DESCRIPTION`.
   * **Responsibilities:** Collaborates with you to define biological/functional goals, decomposes features into token-budgeted sequential tasks (`### TASK N`) in `.ai-workflow/PLAN.md` without writing implementation code, audits completed tasks, approves/denies test exceptions, and diagnoses stalled tasks.
2. **Agent 2 — Adversarial QA & Test Engineer (`ai-run-workers`)**
   * **Permissions:** Read-only across repo; may create/edit **only** `tests/testthat/test_*.R`, `DESCRIPTION` (`Suggests:`/`Imports:`), `R/<pkg>-package.R` (`@importFrom`), and `.ai-workflow/TEST_EXCEPTIONS.md` (during exception proposals). Zero file deletions allowed.
   * **Responsibilities:** Writes `testthat` unit tests in two stages—**Stage 2A (Happy Path)** first, followed by **Stage 2B (Adversarial Edge Cases)** once core functionality passes.
3. **Agent 3 — Principal R & C++ Implementation Engineer (`ai-run-workers`)**
   * **Permissions:** Read-only across repo; may create/edit **only** `R/*.R`, `src/*.cpp` (when C++ is specified), `vignettes/*.Rmd` / `README.Rmd` (when requested), `DESCRIPTION`, and `R/<pkg>-package.R`. Strictly blocked from editing `tests/`.
   * **Responsibilities:** Implements top-down exported wrapper functions with collision-free internal helpers (`roxygen2`-documented, `<= 80` chars/line, `pkg::fun()` namespacing) in **Stage 3A (Goal-First)** and hardens edge cases in **Stage 3B**.

---

## Quick Start

### 1. Installation & PATH Setup
Clone the repository and add `bin/` to your shell `PATH` (e.g., in `~/.zshrc`):

```bash
git clone git@github.com:jasonserviss/ai-bioc-orchestrator.git ~/GitHub/ai-bioc-orchestrator
export PATH="HOME/GitHub/ai-bioc-orchestrator/bin:PATH"
```

### 2. Configure Model Routing (`.env`)
Copy `.env.example` to either a global default (`~/.config/ai-bioc-orchestrator/.env`) or a repository-specific override (`<repo>/.env`). Repo-local `.env` settings take precedence over global settings.

```bash
mkdir -p ~/.config/ai-bioc-orchestrator
cp ~/GitHub/ai-bioc-orchestrator/.env.example ~/.config/ai-bioc-orchestrator/.env
```

Supported profiles in `.env.example` include:
* **Lightweight Dev:** Gemini CLI + free-tier OpenRouter models (ideal for 16 GB RAM laptops).
* **Hybrid Local QA:** Local Ollama (`qwen2.5-coder:7b`) for Agent 2 + cloud models for Agents 1 & 3.
* **Enterprise Zero-Data-Retention (ZDR):** Paid Vertex AI / Bedrock / Anthropic endpoints for proprietary bioinformatics workflows.
* **HPC GPU Node / High-RAM Workstation:** SSH-forwarded `vLLM` or local `32B` Ollama models.

---

## Usage Workflow

### Step 1: Plan the Blueprint (`ai-dev`)
Launch Agent 1 from the root of any R/Bioconductor package repository:

```bash
cd ~/GitHub/YourBiocPackage
ai-dev
```

Discuss the feature with Agent 1 until `.ai-workflow/PLAN.md` contains a clean sequence of token-budgeted `### TASK N` blocks, then exit `ai-dev`.

### Step 2: Execute the Worker Pipeline (`ai-run-workers`)
Run the sequential multi-stage worker loop:

```bash
ai-run-workers [OPTIONS]
```

#### CLI Flags

| Flag | Description |
| :--- | :--- |
| `--mode <full\|code-only\|test-only>` | **`full`** (default): Runs Stage 2A -> 3A -> 2B -> 3B -> Manager Audit.<br>**`code-only`**: Runs Agent 3 + Manager Audit only (for `README.Rmd`, vignettes, or docs).<br>**`test-only`**: Runs Agent 2 + Manager Audit only. |
| `--resume` | Skips tasks already recorded in `.ai-workflow/COMPLETED_TASKS.txt` and resumes from the next pending task. |
| `--extra-retries <N>` | Adds `<N>` extra retry attempts on top of the default 3 attempts (useful after reviewing an escalation). |

#### Example Commands
```bash
# Run full test-driven implementation for all tasks in PLAN.md
ai-run-workers

# Resume after a manager escalation and grant 3 additional retries
ai-run-workers --resume --extra-retries 3

# Run documentation/vignette-only tasks without generating unit tests
ai-run-workers --mode code-only
```

---

## Diagnostics, Test Exceptions & Escalations
* **Un-truncated Diagnostics (`.ai-workflow/LAST_DIAGNOSTICS.log`):** Captures complete `Rcpp::compileAttributes()`, `roxygen2::roxygenise()`, `devtools::test()`, and `lintr` (80-character line limit) output on every run.
* **Audited Test Exceptions (`.ai-workflow/TEST_EXCEPTIONS.md`):** If an edge-case test conflicts with a unit's primary goal, Agent 2 must log the initial test, modified test, implementation code, and goal-preservation justification for Agent 1's approval.
* **Failure Escalation (`.ai-workflow/ESCALATION.md`):** If a task exhausts its retry budget or fails Agent 1's completion audit, `ai-run-workers` halts immediately without advancing to subsequent tasks and outputs Agent 1's root-cause diagnosis.
