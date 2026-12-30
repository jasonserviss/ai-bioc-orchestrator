# ai-bioc-orchestrator

A portable, multi-model AI coding orchestrator for R/Bioconductor packages. Uses independent models with isolated context windows for architectural/biological planning (**Model 1**), test-first adversarial QA (**Model 2**), and iterative R/C++ implementation (**Model 3**).

## Architecture & Workflow

1. **Model 1 — Architect & Manager (Interactive):** Collaborates with you on biological context, statistical rigor, and R/Bioconductor package design, then writes a self-contained specification to `.ai-workflow/PLAN.md`. Blocked via policy from editing `R/`, `src/`, or `tests/` or running `Rscript` directly.
2. **Model 2 — Adversarial QA & Testing (Test-First):** Invoked first by `ai-run-workers`. Reads **only** `.ai-workflow/PLAN.md` and `.ai-workflow/AGENTS.md` (never seeing implementation code) to write specification and edge-case `testthat` tests in `tests/testthat/test-ai-spec.R`.
3. **Model 3 — Implementation Engineer (Iterative Loop):** Invoked second in a bounded retry loop (`max_iters = 3`). Reads `.ai-workflow/PLAN.md`, `.ai-workflow/AGENTS.md`, and `.ai-workflow/QA_REPORT.md` to implement R/C++ code in `R/` and `src/` until all of Model 2's tests pass.

All temporary workflow files live inside `.ai-workflow/` and are automatically added to `.git/info/exclude` in the target repository so your package's tracked `.gitignore` and commit history remain clean.

---

## 1. Prerequisites

- **R (>= 4.3)** with packages: `devtools`, `testthat`, `pkgload`, and `Rcpp` (optional)
- **Gemini CLI** (Model 1): `npm install -g @google/gemini-cli` (requires Node.js >= 20)
- **Aider** (Worker file-editing engine for Models 2 & 3): `pipx install aider-chat` (or `uv tool install aider-chat`)

---

## 2. Installation on a New Machine

Clone this repository into `~/GitHub` and add `bin/` to your `$PATH`:

```bash
mkdir -p ~/GitHub
git clone https://github.com<jasonserviss>/ai-bioc-orchestrator.git ~/GitHub/ai-bioc-orchestrator
chmod +x ~/GitHub/ai-bioc-orchestrator/bin/*
```

Add the `bin/` directory to your shell profile (`~/.zshrc` on macOS or `~/.bashrc` on Linux):

```bash
echo 'export PATH="HOME/GitHub/ai-bioc-orchestrator/bin:PATH"' >> ~/.zshrc
source ~/.zshrc
```

---

## 3. Configure API Keys & Models

Copy `.env.example` to `.env` inside `~/GitHub/ai-bioc-orchestrator/` and add your free-tier API keys:

```bash
cp ~/GitHub/ai-bioc-orchestrator/.env.example ~/GitHub/ai-bioc-orchestrator/.env
```

Edit `.env` with your keys (and optional model overrides):

```bash
# Required API Keys (Free Tiers)
GEMINI_API_KEY="your_google_ai_studio_free_key"     # Model 1 (Architect & Manager)
OPENROUTER_API_KEY="your_openrouter_free_tier_key"  # Model 2 (Test-First QA)
GROQ_API_KEY="your_groq_free_tier_key"              # Model 3 (Implementation Engineer)

# Optional Model Overrides (Defaults shown)
ARCHITECT_MODEL="gemini-3.5-flash-lite"
TESTER_MODEL="openrouter/mistralai/mistral-small-3.1-24b-instruct:free"
CODER_MODEL="groq/openai/gpt-oss-120b"
```

*(Note: On first launch, `ai-dev` automatically configures `~/.gemini/settings.json` to authenticate via `GEMINI_API_KEY` so you bypass interactive OAuth prompts).*

---

## 4. Usage

Navigate to any local R/Bioconductor package repository and launch Model 1:

```bash
cd ~/GitHub/your-r-package
ai-dev
```

1. **Plan:** Discuss your biological goals, statistical assumptions, S4/S3 structures, and exact function signatures with Model 1.
2. **Execute:** When ready, tell Model 1:
   > *"Save the plan to `.ai-workflow/PLAN.md` and run `ai-run-workers`."*
3. **Review:** Model 1 executes `ai-run-workers` (Model 2 writes tests first -> Model 3 implements code -> `testthat` runs up to 3 iterations), inspects `.ai-workflow/QA_REPORT.md` and `git diff`, and reports back on biological and statistical validity.
