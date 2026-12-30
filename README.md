# ai-bioc-orchestrator

A portable, multi-model AI coding orchestrator for R/Bioconductor packages. Uses independent models for architectural/biological planning (Model 1), R/C++ implementation (Model 2), and adversarial QA `testthat`(Model 3).

## 1. Prerequisites
- **R (>= 4.3)** with packages: `devtools`, `testthat`, `pkgload`, `Rcpp` (optional)
- **Gemini CLI** (Model 1): `brew install --cask antigravity-cli` (or `npm install -g @google/gemini-cli` for paid API key users)
- **Aider** (Worker file-editing engine): `pipx install aider-chat` (or `uv tool install aider-chat`)

## 2. Installation on a New Machine
Clone this repository and add `bin/` to your `PATH`:

```{bash}
git clone https://github.com<your-username>/ai-bioc-orchestrator.git ~/Github/ai-bioc-orchestrator
chmod +x ~/Github/ai-bioc-orchestrator/bin/*
echo 'export PATH="$HOME/Github/ai-bioc-orchestrator/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

## 3. Configure Free-Tier API Keys
Copy `.env.example` to `.env` inside `~/Github/ai-bioc-orchestrator/` and add your keys:

```{bash}
cp ~/Github/ai-bioc-orchestrator/.env.example ~/Github/ai-bioc-orchestrator/.env
```

- `GEMINI_API_KEY`: Google AI Studio (Model 1 - Architect/Manager)
- `GROQ_API_KEY`: Groq Cloud (Model 2 - Coder)
- `OPENROUTER_API_KEY`: OpenRouter (Model 3 - Adversarial Tester)

## 4. Usage
Navigate to any local R/Bioconductor package repository and run:

```{bash}
cd ~/projects/your-r-package
ai-dev
```

1. Discuss your biological goals and statistical design with Model 1.
2. When ready, tell Model 1: *"Save the plan to `.ai-workflow/PLAN.md` and run `ai-run-workers`."*
3. Model 1 will execute the recursive Coder/Tester loop, inspect `QA_REPORT.md` and `git diff`, and report back on biological validity.
