# Capstone Liaison

**A documented experiment: four portable AI roles relayed by hand like a coordinated engineering team—without paid automation tools or losing control of your code.**

Live guide: [https://rabell.me/capstone-liaison/](https://rabell.me/capstone-liaison/)

## What This Is
This repo documents a workflow experiment built for a capstone project and published as a portfolio artifact. A practical, human-relayed copy-paste workflow for capstone teams. **The golden rule: you move the text; the roles do not talk to each other.** Instead of paying for automated multi-bot tools—or letting AI sessions pass unverified guesses straight into ten broken files—you keep four separate role workspaces open, let each role assemble a plain-text 6-line handoff packet for the next role, verify and scrub every packet yourself, and check finished changes against your assignment rubric before running `git commit`.

## Reference Profiles & Alternatives
The four prompts in `templates/` are tool-agnostic role profiles; the example tools below are only illustrations, and any tool in the same category works:
- **Role 1 — Coordinator (`01-coordinator.md` | any chat tab, e.g., Gemini, Claude, or ChatGPT web chat):** Conditional opener—asks `"What would you like to work on?"` only when neither the current message nor available conversation supplies an actionable task; otherwise begins coordinating immediately. Splits verified facts (`GIVEN`) from unverified guesses (`ASSUMED`), assigns numberplate IDs (`XXX-000`, e.g., `CAP-001`), and routes steps between Planner, Reviewer, and Executor.
- **Role 2 — Repository Grounding & Planner (`02-grounding-planner.md` | any read-only repo inspector, e.g., Devin, Copilot ask mode, or pasted `grep`/`git status` snippets):** Inspects repository state read-only first, checks every `ASSUMED` premise against real branches/files/tests, flags mismatches immediately, and moves verified facts into `GIVEN`.
- **Role 3 — Independent Reviewer (`03-reviewer.md` | a different model family than the Planner, e.g., Claude web chat, or a human teammate):** Challenges weak assumptions, flags non-specialist jargon, validates objective `DONE WHEN` test gates, and returns an `APPROVE` or `REVISE` verdict.
- **Role 4 — Workspace Executor & Verifier (`04-executor.md` | any coding agent, e.g., Antigravity or GitHub Copilot Agent mode, or manual edits plus local test runs):** Runs inside a local editor or a hosted development environment such as **GitHub Codespaces**, applies only pre-approved `TASK` steps, prints raw verification command outputs and a `git diff --stat` changed-file summary, and stops on unexpected state.
- **6-Line Handoff Packet Format (`05-handoff-packet.txt`):** Blank field layout (`ID`, `ROLE`, `DONE WHEN`, `GIVEN`, `ASSUMED`, `TASK`) that each role assembles in outgoing replies.

All four role profiles instruct the sending tool to assemble ready-to-paste outgoing packets as plain text (or 4-space indented lines) with **no triple-backtick code blocks**, so you can copy, verify, scrub secrets, and paste forward without unwrapping markdown formatting.

## Repository Layout
- `index.html` — Interactive guide featuring a top-of-page **Copy to Initialize** pack (embedding all four canonical prompt bodies verbatim inside documented HTML extraction markers), role cards framing each role by category with example tools, a decision guide, and a newcomer dry run (`CAP-001`–`CAP-003`).
- `templates/` — Canonical source files for the four advisory harness profiles (`01-coordinator.md` through `04-executor.md`) and `05-handoff-packet.txt`.
- `scripts/check-sync.sh` — Verification gate checking verbatim parity, copy-target uniqueness, and first-time-user payload length headroom.
- `.github/workflows/sync-check.yml` — GitHub Actions workflow running `./scripts/check-sync.sh` on every `push` and `pull_request`.

## Start
1. **Open the live guide or fork this repo** and open four separate sessions for Coordinator, Planner, Reviewer, and Executor (any chat tab; any read-only repo inspector; a different-model reviewer or human teammate; any coding agent, or manual edits plus local tests).
2. **Click _Copy to Initialize_** at the top of the live guide (or copy individual prompts from `templates/01-coordinator.md` through `templates/04-executor.md`) to set up each tool with its matching profile.
3. **Verify, scrub, and relay each sender-assembled packet**—confirm `GIVEN` matches real evidence, ensure `ASSUMED` is cleared before pasting to your Executor, strip any secrets or private data, and remember that AI approval is never academic approval.

## Mandatory Merge Gate
`.github/workflows/sync-check.yml` configures GitHub Actions (`Verify Canonical Prompts & Copy Targets`) to run `./scripts/check-sync.sh` on every `push` and `pull_request`. While hosted CI runs automatically on push/PR, `main` does not currently have branch protection or a ruleset blocking direct pushes automatically, so **manual pre-merge enforcement remains mandatory** whenever branch protection is absent:

- **Mandatory Pre-Merge Command:** `./scripts/check-sync.sh` (must exit `0`)
- **Responsible Party:** The repository maintainer / human operator (`s4179001`, or any contributor preparing or merging a change) must run `./scripts/check-sync.sh` locally and confirm exit `0` before running `git commit`, `git push`, or merging into `main`.

The gate exits `0` only when all of the following pass:
1. **Strict UTF-8 and LF encoding** across `index.html` and `templates/` (plain UTF-8 without byte-order mark, LF line endings only).
2. **Exact verbatim parity** between each `<!-- CANONICAL:<stem> --> ... <!-- /CANONICAL:<stem> -->` block in `index.html` and the corresponding canonical body in `templates/01-coordinator.md` through `templates/04-executor.md`—failing on missing, duplicated, reordered, or altered blocks.
3. **Unique copy target resolution** confirming zero duplicate HTML `id` attributes and that every `data-copy-target` resolves to exactly one element ID.
4. **Initialization payload budget** confirming the complete first-time-user **Copy to Initialize** payload (`#prompt-init-all`) stays strictly under **6,000 characters** with at least **1,000 characters of headroom**.

## Privacy & Scope Boundary
Active capstone and personal project repositories remain private to protect security posture, credentials, and unpublished assessment work. All examples in this repository use synthetic placeholders.

## License
MIT License — free to fork, modify, and adapt for coursework or personal projects.

## Last Verified
- **2026-12-13:** Documented-experiment reframing pass (`index.html` and `README.md`), advisory harness profiles, conditional Coordinator opener (`XXX-000` IDs), portable tool guidance, newcomer dry run, `./scripts/check-sync.sh`, and hosted CI verified.
