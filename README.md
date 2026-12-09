# Capstone Liaison

**Copy-paste multi-agent triage protocol designed for RMIT students.**

Live guide: [https://rabell.me/capstone-liaison/](https://rabell.me/capstone-liaison/)

## What This Is
A lightweight, zero-infrastructure coordination protocol for triaging software engineering and capstone tasks across multiple AI tools on a student budget. Instead of paying for an automated multi-agent runtime—or letting autonomous agents pass unverified guesses to each other—**you** act as the sole relay between separate chat, planning, and local coding tools.

## Repository Layout
- `index.html` — Plain-language how-to guide, control topology diagram, and synthetic worked example.
- `templates/` — Raw copy-paste prompt templates you can fork and adapt:
  - `01-coordinator.md` — Configure your central coordinator (e.g., Gemini) to format handoffs and separate facts from assumptions.
  - `02-grounding-planner.md` — Configure a repository-aware planner (e.g., Devin) to inspect state first and stop before writing code.
  - `03-reviewer.md` — Configure an independent critic (e.g., VAL / reasoning model) to challenge blind spots and scope creep.
  - `04-executor.md` — Configure a local executor (e.g., Antigravity / local IDE agent) to apply approved edits and run deterministic CLI checks.
  - `05-handoff-packet.txt` — Blank copy-paste packet for routing tasks between tabs and terminals.

## Quickstart (5 Minutes)
1. **Fork or clone** this repository.
2. Open the AI tools you already have access to (a chat assistant for coordination/review, a repo-connected planner, and a local workspace agent).
3. Paste the role instructions from `templates/` into each tool's custom instructions or first message.
4. Use `templates/05-handoff-packet.txt` to move verified state between tools—never paste secrets, API tokens, or private client data into external models.

## Privacy & Scope Boundary
Active capstone and personal project repositories remain private to protect security posture, credentials, and unpublished assessment work. All examples in this repository use synthetic placeholders.

## License
MIT License — free to fork, modify, and adapt for coursework or personal projects.

## Last Verified
- **2026-12-10:** Live guide at [https://rabell.me/capstone-liaison/](https://rabell.me/capstone-liaison/) verified (HTTP 200, all four section anchors and SVG diagram rendering cleanly).
