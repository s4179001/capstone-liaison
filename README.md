# Capstone Liaison

**Use Gemini, Devin, VAL, and Antigravity like a coordinated engineering team—without paid automation tools or losing control of your code.**

Live guide: [https://rabell.me/capstone-liaison/](https://rabell.me/capstone-liaison/)

## What This Is
A practical, zero-cost copy-paste workflow built for students and capstone teams working on a budget. **The golden rule: you move the text; the roles do not talk to each other.** Instead of paying for automated multi-bot tools—or letting AI sessions pass unverified guesses straight into ten broken files—you keep **Gemini**, **Devin**, **VAL**, and **Antigravity** separate, let each role assemble a plain-text 6-line handoff packet for the next role, verify and scrub every packet yourself, and check finished changes against your assignment rubric before running `git commit`.

## Advisory Harness Profiles & Sender-Assembled Packets
Each role prompt in `templates/` follows a consistent three-section advisory harness profile (**Capability Boundary**, **Heuristics**, and **Required Output**):
- `01-coordinator.md` — **Gemini (Central Coordinator):** Splits verified facts (`GIVEN`) from unverified guesses (`ASSUMED`), assigns traceable IDs (e.g., `TRIAGE-001`), and routes steps between Devin, VAL, and Antigravity.
- `02-grounding-planner.md` — **Devin (Repository Grounding & Planner):** Inspects repository state read-only first, checks every `ASSUMED` premise against real branches/files/tests, flags mismatches immediately, and moves verified facts into `GIVEN`.
- `03-reviewer.md` — **VAL (Independent Reviewer):** Challenges weak assumptions, flags non-specialist jargon, validates objective `DONE WHEN` test gates, and returns an `APPROVE` or `REVISE` verdict.
- `04-executor.md` — **Antigravity (Local Executor & Verifier):** Applies only pre-approved `TASK` steps locally, prints raw verification command outputs and a `git diff --stat` changed-file summary, and stops on unexpected state.
- `05-handoff-packet.txt` — **6-Line Handoff Packet Schema:** Blank field layout (`ID`, `ROLE`, `DONE WHEN`, `GIVEN`, `ASSUMED`, `TASK`) that each role assembles in outgoing replies.

All four role profiles instruct the sending tool to assemble ready-to-paste outgoing packets as plain text (or 4-space indented lines) with **no triple-backtick code blocks**, so you can copy, verify, scrub secrets, and paste forward without unwrapping markdown formatting.

## Repository Layout
- `index.html` — Interactive guide featuring a top-of-page **Copy to Initialize** pack (embedding all four canonical prompt bodies verbatim inside documented HTML extraction markers), individual role cards for Gemini, Devin, VAL, and Antigravity, a decision guide, and a worked walkthrough.
- `templates/` — Canonical source files for the four advisory harness profiles (`01-coordinator.md` through `04-executor.md`) and `05-handoff-packet.txt`.
- `scripts/check-sync.sh` — Verification gate checking verbatim canonical parity, copy-target uniqueness, and first-time-user payload length headroom.
- `.github/workflows/sync-check.yml` — GitHub Actions workflow enforcing `./scripts/check-sync.sh` on every `push` and `pull_request`.

## Start in 3 Minutes
1. **Open the live guide or fork this repo** and open your four separate workspaces: **Gemini**, **Devin**, **VAL**, and **Antigravity**.
2. **Click _Copy to Initialize_** at the top of the live guide (or copy individual prompts from `templates/01-coordinator.md` through `templates/04-executor.md`) to set up each tool with its matching profile.
3. **Verify, scrub, and relay each sender-assembled packet**—confirm `GIVEN` matches real evidence, ensure `ASSUMED` is cleared before pasting to Antigravity, strip any secrets or private data, and remember that AI approval is never academic approval.

## Mandatory Merge Gate
`.github/workflows/sync-check.yml` configures GitHub Actions (`Verify Canonical Prompts & Copy Targets`) to run `./scripts/check-sync.sh` on every `push` and `pull_request`. Because `main` does not currently have branch protection or a ruleset enforcing this check automatically (and the workflow file takes effect on GitHub only after commit/push), **manual pre-merge enforcement is mandatory** whenever hosted enforcement is unavailable or inactive.

- **Mandatory Pre-Merge Command:** `./scripts/check-sync.sh` (must exit `0`)
- **Responsible Party:** The repository maintainer / human operator (`s4179001`, or any contributor preparing or merging a change) must run `./scripts/check-sync.sh` locally and confirm exit `0` before running `git commit`, `git push`, or merging into `main`.

The gate exits `0` only when all of the following pass:
1. **Strict UTF-8 and LF encoding** across `index.html` and `templates/` (no UTF-8 BOM, no CRLF).
2. **Exact verbatim parity** between each `<!-- CANONICAL:<stem> --> ... <!-- /CANONICAL:<stem> -->` block in `index.html` and the corresponding canonical body in `templates/01-coordinator.md` through `templates/04-executor.md`—failing on missing, duplicated, reordered, or altered blocks.
3. **Unique copy target resolution** confirming zero duplicate HTML `id` attributes and that every `data-copy-target` resolves to exactly one element ID.
4. **Initialization payload budget** confirming the complete first-time-user **Copy to Initialize** payload (`#prompt-init-all`) stays strictly under **6,000 characters** with at least **1,000 characters of headroom**.

## Privacy & Scope Boundary
Active capstone and personal project repositories remain private to protect security posture, credentials, and unpublished assessment work. All examples in this repository use synthetic placeholders.

## License
MIT License — free to fork, modify, and adapt for coursework or personal projects.

## Last Verified
- **2026-12-10:** Advisory harness profiles, verbatim `index.html` canonical extraction boundaries, `./scripts/check-sync.sh`, and browser clipboard behavior verified locally.
