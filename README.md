# Capstone Liaison

**Use four free-tier AI tools like a coordinated engineering team—without paid agent runtimes or losing control of your code.**

Live guide: [https://rabell.me/capstone-liaison/](https://rabell.me/capstone-liaison/)

## What This Is
A practical, zero-cost copy-paste workflow built for RMIT students and capstone teams working on a budget. Instead of paying for automated multi-agent pipelines—or letting AI bots pass unverified guesses straight into ten broken files—**you** act as the simple clipboard relay between separate chat, repo-planning, review, and local IDE tools. Every check and `git commit` stays in your hands.

## Repository Layout
- `index.html` — Student-friendly how-to guide with one-click copy prompts, hub-and-spoke diagram, and a worked bug walkthrough.
- `templates/` — Raw copy-paste prompt templates you can fork and adapt:
  - `01-coordinator.md` — Configure your central coordinator (e.g., Gemini) to format handoffs and separate facts from assumptions.
  - `02-grounding-planner.md` — Configure a repository-aware planner (e.g., Devin) to inspect state first and stop before writing code.
  - `03-reviewer.md` — Configure an independent critic (e.g., VAL / reasoning model) to challenge blind spots and scope creep.
  - `04-executor.md` — Configure a local executor (e.g., Antigravity / local IDE agent) to apply approved edits and run deterministic CLI checks.
  - `05-handoff-packet.txt` — Blank copy-paste packet for routing tasks between tabs and terminals.

## Start in 3 Minutes
1. **Open the live guide or fork this repo** using the tools you already have access to (a chat tab, a repo-connected planner, and a local IDE/terminal agent).
2. **Copy the role instructions from `templates/`** (or click **Copy Role Prompt** on the live guide) into each tool's custom instructions or opening message.
3. **Pass the 6-line `templates/05-handoff-packet.txt` note between tabs**—keeping confirmed facts separate from guesses, and never pasting secrets, API tokens, or private client data into external models.

## Privacy & Scope Boundary
Active capstone and personal project repositories remain private to protect security posture, credentials, and unpublished assessment work. All examples in this repository use synthetic placeholders.

## License
MIT License — free to fork, modify, and adapt for coursework or personal projects.

## Last Verified
- **2026-12-10:** Live guide at [https://rabell.me/capstone-liaison/](https://rabell.me/capstone-liaison/) verified (HTTP 200, all four section anchors and SVG diagram rendering cleanly).
