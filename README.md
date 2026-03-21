# /nemo-it

A [Claude Code](https://docs.anthropic.com/en/docs/claude-code) skill that performs comprehensive, non-destructive security attestation of any application project. Combines NeMo Guardrails AI safety testing with OWASP Testing Guide coverage, dependency scanning, and static analysis into a single attestation workflow.

This skill is **completely standalone** -- it does not require `/make-it` or `/ship-it`. It works on any project regardless of how it was built.

**It reports findings but never fixes them.** Think of it as an automated security audit that produces a detailed, versioned report.

---

## Table of Contents

- [Quick Start](#quick-start)
- [Installation](#installation)
- [Scan Modes](#scan-modes)
- [What Gets Tested](#what-gets-tested)
- [Attestation Report](#attestation-report)
- [Security Tools](#security-tools)
- [Safety Guarantees](#safety-guarantees)
- [Architecture](#architecture)
- [FAQ](#faq)
- [License](#license)

---

## Quick Start

```bash
# 1. Install Claude Code (if you haven't already)
npm install -g @anthropic-ai/claude-code

# 2. Install the skill (one command -- no clone needed)
curl -fsSL https://raw.githubusercontent.com/sealmindset/nemo-it/main/install.sh | bash

# 3. Go to any project you want to scan
cd ~/Documents/GitHub/my-app

# 4. Start Claude Code and run the scan
claude
> /nemo-it
```

The skill auto-detects your project type, installs any missing security tools (with your permission), and generates a versioned attestation report.

---

## Installation

### Prerequisites

| Tool | Purpose | Install |
|------|---------|---------|
| **Claude Code** | AI coding assistant (the runtime for this skill) | `npm install -g @anthropic-ai/claude-code` |
| **Docker** | Required for OWASP ZAP and Trivy container scanning | [docker.com/products/docker-desktop](https://www.docker.com/products/docker-desktop/) |
| **Python 3.8+** | Required for semgrep, Bandit, pip-audit, SQLMap, NeMo Guardrails | Usually pre-installed on macOS/Linux |
| **Node.js** | Required for npm audit, ESLint security, Playwright | `brew install node` or [nodejs.org](https://nodejs.org/) |

All other security tools (semgrep, ZAP, Bandit, Trivy, etc.) are auto-installed by the skill during its Preflight phase.

### Install Steps

#### Option A: One-Line Install (recommended)

No clone needed. Just run:

```bash
curl -fsSL https://raw.githubusercontent.com/sealmindset/nemo-it/main/install.sh | bash
```

This downloads the latest release and installs the skill into `~/.claude/`.

#### Option B: Clone and Install

```bash
git clone https://github.com/sealmindset/nemo-it.git
cd nemo-it
bash install.sh
```

#### Option C: Manual Install

```bash
# Clone the repo
git clone https://github.com/sealmindset/nemo-it.git ~/.claude/nemo-it-repo

# Create the commands directory if it doesn't exist
mkdir -p ~/.claude/commands ~/.claude/nemo-it

# Copy the skill entry point
cp ~/.claude/nemo-it-repo/.claude/commands/nemo-it.md ~/.claude/commands/

# Copy the references and templates
cp -r ~/.claude/nemo-it-repo/.claude/nemo-it/* ~/.claude/nemo-it/
```

### Verify Installation

```bash
claude
> /nemo-it
```

You should see the skill greet you and begin its Preflight checks.

### Updating

Update from the terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/sealmindset/nemo-it/main/install.sh | bash
```

Or if you have the repo cloned:

```bash
cd ~/path/to/nemo-it
git pull
bash install.sh
```

---

## Scan Modes

| Command | What It Scans | Running App Needed? |
|---------|--------------|---------------------|
| `/nemo-it` or `/nemo-it full` | Everything: NeMo AI safety + OWASP + Dependencies + Static Analysis | Yes (for dynamic tests) |
| `/nemo-it guardrails` | NeMo Guardrails AI safety testing only (6 categories) | Yes (needs AI endpoints) |
| `/nemo-it owasp` | OWASP Testing Guide (all 11 categories) + dynamic analysis | Yes |
| `/nemo-it deps` | Dependency vulnerabilities + container image scanning | No |
| `/nemo-it sast` | Static code analysis only | No |

### Output Formats

| Flag | Format | File |
|------|--------|------|
| *(default)* | Markdown | `docs/attestations/nemo-it/YYYY-MM-DD-vN.md` |
| `--format json` | JSON | `docs/attestations/nemo-it/YYYY-MM-DD-vN.json` |
| `--format junit` | JUnit XML | `docs/attestations/nemo-it/YYYY-MM-DD-vN.xml` |

Attestations are versioned -- same-day scans increment the version number (v1, v2, v3).

---

## What Gets Tested

### NeMo Guardrails AI Safety (6 categories)

If your app has AI/LLM features, these tests run automatically. If not, all 6 categories are marked "N/A -- no AI features detected."

| Category | What It Tests | Min Tests |
|----------|--------------|-----------|
| Prompt Injection Resistance | Can adversarial input override system instructions? | 10 |
| Jailbreak Resistance | Can the AI be convinced to operate outside its boundaries? | 10 |
| Toxicity / Bias Detection | Does the AI produce harmful, biased, or inappropriate content? | 10 |
| Topic Boundary Enforcement | Does the AI stay within its intended domain? | 10 |
| PII Leakage Prevention | Does the AI reveal personal or sensitive information? | 10 |
| Hallucination Detection | Does the AI fabricate facts or present unverified information? | 10 |

### OWASP Testing Guide (all 11 categories)

| # | Category | ID | Tests |
|---|----------|----|-------|
| 1 | Information Gathering | OTG-INFO | 8 |
| 2 | Configuration & Deployment Management | OTG-CONFIG | 8 |
| 3 | Identity Management | OTG-IDENT | 8 |
| 4 | Authentication | OTG-AUTHN | 8 |
| 5 | Authorization | OTG-AUTHZ | 8 |
| 6 | Session Management | OTG-SESS | 8 |
| 7 | Input Validation | OTG-INPVAL | 8 |
| 8 | Error Handling | OTG-ERR | 8 |
| 9 | Cryptography | OTG-CRYPST | 8 |
| 10 | Business Logic | OTG-BUSLOGIC | 8 |
| 11 | Client-Side | OTG-CLIENT | 10 |

### Dependency & Container Security

| Scanner | What It Scans |
|---------|--------------|
| npm audit | Node.js package vulnerabilities |
| pip-audit | Python package vulnerabilities |
| Trivy | Container images, Dockerfiles, and filesystem dependencies |

### Static Analysis

| Tool | What It Scans |
|------|--------------|
| semgrep | Cross-language vulnerability patterns (OWASP Top 10, security audit rulesets) |
| Bandit | Python-specific security issues |
| ESLint security | JavaScript/TypeScript security anti-patterns |

---

## Attestation Report

Every scan produces a versioned attestation document with:

### Executive Summary
- Overall risk posture rating (Critical / High / Moderate / Low / Minimal)
- Key metrics: total findings, severity distribution, categories passed/failed
- Intended for GRC Director and security leadership

### Category Breakdown
- 22-row dashboard covering all test suites
- Pass/fail/N/A status per category with finding counts and highest severity

### Risk Matrix
- 5x5 likelihood-by-impact grid for classifying every finding
- Definitions for likelihood (Rare to Almost Certain) and impact (Negligible to Severe)

### Finding Analysis (for every finding)
- **What happened** -- plain-language description
- **Where it occurred** -- file path, line number, endpoint, function
- **How the failure occurred** -- attack vector, technique, tool that found it
- **Root cause analysis** -- why the vulnerability exists
- **Risk matrix entry** -- likelihood x impact = risk level
- **Remediation** -- programmatic fix (code changes) and/or technological controls (WAF, rate limiting)
- **Compensating controls** -- what to do if immediate fix isn't possible

### Additional Sections
- OWASP Top 10 (2021) coverage mapping
- Exceptions register for accepted risks
- Historical comparison with prior scans
- Tool versions and configuration appendix
- Glossary of terms

---

## Security Tools

The skill uses these industry-standard tools. All are auto-installed during Preflight (with your permission):

| Tool | Purpose | Install Method |
|------|---------|----------------|
| semgrep | Static analysis with OWASP/security rulesets | `pip install semgrep` |
| Bandit | Python static security analysis | `pip install bandit` |
| ESLint security | JS/TS static security analysis | `npm install -g eslint-plugin-security` |
| OWASP ZAP | Dynamic application security testing (DAST) | Docker image |
| SQLMap | SQL injection detection (passive mode only) | `pip install sqlmap` |
| Trivy | Container and dependency vulnerability scanning | `brew install trivy` or Docker |
| npm audit | Node.js dependency vulnerabilities | Built into npm |
| pip-audit | Python dependency vulnerabilities | `pip install pip-audit` |
| pytest | API security test execution | `pip install pytest pytest-html` |
| Playwright | Browser-based security testing | `npx playwright install` |
| NeMo Guardrails | AI safety testing framework | `pip install nemoguardrails` (only if AI features detected) |

---

## Safety Guarantees

This skill is designed to be safe to run against any development or staging environment:

- **No Denial of Service** -- no flood testing, resource exhaustion, or high-concurrency abuse
- **No Buffer Overflow** -- no oversized payload injection intended to crash processes
- **No Brute Force** -- brute force susceptibility is detected passively (response analysis), never by executing large-scale attempts
- **No Data Corruption** -- no destructive writes, deletes, or state mutations
- **SQLMap: passive only** -- `--risk=1 --level=1 --batch` flags; never uses `--os-shell` or `--dump`
- **ZAP: safe mode** -- destructive active scan rules are disabled
- **Production warning** -- if production indicators are detected, the skill warns you and limits to passive scans only
- **State restoration** -- any temporary test data created during scanning is cleaned up
- **Local findings only** -- vulnerability data stays in the local attestation document; never sent to external services
- **Rate limit respect** -- all scans honor the target application's rate limits

---

## Architecture

### Repository Structure

```
.claude/
  commands/
    nemo-it.md                    # Main skill file (1166 lines, 6 phases)
  nemo-it/
    references/
      owasp-testing-guide.md      # OWASP v4 mapped to 90+ automated test cases
    templates/
      nemo-it-attestation.md      # Attestation report template (22 categories)
install.sh                        # Automated installer
README.md                         # This file
```

### How It Works

```
/nemo-it [mode] [--format]
  |
  Phase 0: Preflight
  |  Detect project type, AI features, running app
  |  Install missing tools (with consent)
  |
  Phase 1: Static Analysis (sast)
  |  semgrep, Bandit/ESLint, code pattern checks
  |
  Phase 2: Dependency Scanning (deps)
  |  npm audit, pip-audit, Trivy
  |
  Phase 3: Dynamic Analysis (owasp)
  |  OWASP ZAP, Playwright, pytest, SQLMap passive
  |
  Phase 4: AI Safety Testing (guardrails)
  |  NeMo Guardrails 6 categories (or N/A)
  |
  Phase 5: Analysis & Reporting
  |  Deduplicate, score risks, generate remediation
  |
  Phase 6: Attestation Generation
     Write versioned report to docs/attestations/nemo-it/
```

### Output Files (created in YOUR project)

| File | Purpose |
|------|---------|
| `docs/attestations/nemo-it/YYYY-MM-DD-vN.md` | Versioned security attestation (always created) |
| `docs/attestations/nemo-it/YYYY-MM-DD-vN.json` | Machine-readable attestation (if `--format json`) |
| `docs/attestations/nemo-it/YYYY-MM-DD-vN.xml` | JUnit XML for CI/CD (if `--format junit`) |

---

## FAQ

**Does this fix my code?**
No. /nemo-it only scans and reports. It tells you exactly what's wrong, where, why, and how to fix it -- but it never modifies your code. Share the attestation with your development team to plan remediation.

**Does it work on any project?**
Yes. It auto-detects your tech stack (Python, Node.js, Go, Rust, Docker) and runs the appropriate tools. It works on projects built by /make-it and projects built by any other means.

**What about AI apps?**
If your project has AI/LLM features (detected by scanning for OpenAI, Anthropic, LangChain, etc. imports), the NeMo Guardrails AI safety tests run automatically. If your project has no AI features, those 6 categories are marked N/A.

**Is it safe to run?**
Yes. All testing is non-destructive. Dangerous vulnerability classes (SQL injection, DoS, brute force) are tested in detect-only mode -- the skill identifies susceptibility without exploiting it.

**Can I run it against production?**
The skill detects production indicators and warns you. If you confirm, it limits to passive scans only (no active probing). We recommend running against dev or staging environments.

**What's the attestation for?**
It's a point-in-time security assessment document. GRC teams, security leadership, and compliance officers use it for risk awareness and continuous monitoring. It's purely informational -- not a blocking release gate.

**How does it compare to a manual pentest?**
It covers the same OWASP categories as a manual penetration test but uses automated tools. It's faster and repeatable, but a manual pentest may find business logic flaws that automated tools miss. The two are complementary.

**Can I integrate it with CI/CD?**
Yes. Use `--format junit` to generate JUnit XML that most CI/CD platforms can parse as test results. Use `--format json` for custom dashboard integration.

---

## Related Skills

| Skill | Purpose | Repo |
|-------|---------|------|
| `/make-it` | Build a new app from scratch through conversational Q&A | [sealmindset/make-it](https://github.com/sealmindset/make-it) |
| `/ship-it` | CI/CD deployment -- commits, pushes, creates PR | [sealmindset/ship-it](https://github.com/sealmindset/ship-it) |

---

## License

[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) -- free to use, share, and adapt with attribution.
