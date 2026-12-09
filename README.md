# Capstone Liaison

**Use four free-tier AI tools like a coordinated engineering team—without paid automation tools or losing control of your code.**

Live guide: [https://rabell.me/capstone-liaison/](https://rabell.me/capstone-liaison/)

## What This Is
A practical, zero-cost copy-paste workflow built for students and capstone teams working on a budget. **The golden rule: you move the text; the roles do not talk to each other.** Instead of paying for automated multi-bot tools—or letting AI tabs pass unverified guesses straight into ten broken files—you keep separate chat, repo-planning, review, and local IDE tabs open, copy short 6-line notes between them, and check finished changes against your assignment rubric before running `git commit`.

## Repository Layout
- `index.html` — Student-friendly how-to guide with one-click copy prompts, a "Which tab do I paste into?" decision table, hub-and-spoke diagram, and a worked bug walkthrough.
- `templates/` — Raw copy-paste prompt templates you can fork and adapt:
  - `01-coordinator.md` — Configure your central coordinator (e.g., Gemini) to format handoffs and separate facts from assumptions.
  - `02-grounding-planner.md` — Configure a repository-aware planner (e.g., Devin) to inspect state first and stop before writing code.
  - `03-reviewer.md` — Configure an independent critic (e.g., VAL / reasoning model) to challenge blind spots and scope creep.
  - `04-executor.md` — Configure a local executor (e.g., Antigravity / local IDE agent) to apply approved edits and run deterministic CLI checks.
  - `05-handoff-packet.txt` — Blank copy-paste note for moving tasks between tabs and terminals.

## Start in 3 Minutes
1. **Open the live guide or fork this repo** using 2 to 4 AI tools you already have (a chat tab, a repo-connected planner, and a local IDE/terminal agent).
2. **Copy the role instructions from `templates/`** (or click **Copy Role Prompt** on the live guide) into each tool's custom instructions or opening message.
3. **Copy, edit, and paste the 6-line `templates/05-handoff-packet.txt` note between tabs**—copy verified facts into `GIVEN`, correct wrong guesses in `ASSUMED` yourself, and paste into the next tab. Never paste secrets, API tokens, or private client data into external models, and remember that AI approval is never academic approval.

## Privacy & Scope Boundary
Active capstone and personal project repositories remain private to protect security posture, credentials, and unpublished assessment work. All examples in this repository use synthetic placeholders.

## License
MIT License — free to fork, modify, and adapt for coursework or personal projects.

## Last Verified
- **2026-12-10:** Live guide at [https://rabell.me/capstone-liaison/](https://rabell.me/capstone-liaison/) verified (HTTP 200, all four section anchors and SVG diagram rendering cleanly).
