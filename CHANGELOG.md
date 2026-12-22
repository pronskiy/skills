# Changelog

All notable changes to the **pronskiy-skills** marketplace and its plugins.

## video-review-page 0.2.0 — 2026-12-22

### Added
- Slide while holding the picture to change the speed: right for up to 4×, left for down to 0.25×, in quarter steps.
- Chapter buttons under the player, from the `CHAPTERS` list in the template; one swipeable strip on a phone.
- A poster image (`VIDEO_POSTER`), a note field that grows with the text, and a layout for a phone on its side.
- SKILL.md: publishing through the `claude-artifacts` MCP server, and what to check after a layout change.

### Changed
- Layout: one row for the marks and one for the note, with the talk or add button beside the field. The talk button shows only where dictation works, so it is hidden in the Claude phone apps and Safari.

### Fixed
- In the Claude phone app the sticky player no longer covers the chapters and the first notes.

## video-review-page 0.1.0 — 2026-12-15

### Added
- New plugin: a published review page for a video cut (sticky player, hold-for-2×, AI / ok / love marks, push-to-talk dictated notes saved at the second, read back from the page's database), with the page template and the review procedure. Built while editing an Omnigraph explainer, where it replaced timestamped notes in chat.

## signs-of-ai-writing 0.2.0 — 2026-12-08

### Added
- Catalog §3 now covers landing-page and sales constructions (audience sweep, "that's where X comes in", "say goodbye to", "imagine a...", self-answering questions, throat-clearing openers, boilerplate CTAs, hedged benefits), stacked hyphenated compounds, and unsupported proof. §8 adds "more than just" and "doesn't just X, it Y". Adapted from SlopMonster (MIT).
- Four fix moves for puffed-up copy in §3: strip the adjectives and restore only the needed ones, name the specific noun (from the source only), test whether a paragraph's first sentence is a run-up, and read the line as spoken.
- "Do not flag" (§19): phrases quoted as specimens, in code, or struck through.
- Rewrite rules in SKILL.md: never invent evidence (use a `[needs number]` placeholder instead), don't manufacture personality, leave code and markup alone, and check the rewrite against the source before handing it back.
- Two fixtures, `d_landing.md` and `e_readme.md`, with baseline and post-change reports.

## spec-generator 0.2.0 — 2026-12-02

### Added
- Hooks that keep `SPEC.md` current across auto-compaction, in any project whose `SPEC.md` came from this skill. Before Claude Code auto-compacts, the PreCompact hook postpones it (at most three times) and Claude is asked, after its next tool call or at the end of the turn, to update `SPEC.md`: statuses, Current focus, decisions, guardrail outcomes, open questions. Once `SPEC.md` has changed, compaction goes ahead, and the summary is asked to name the current step. After compaction, Claude is told to re-read `SPEC.md`. Manual `/compact` is never postponed.
- `scripts/spec-compact.sh` (bash, no dependencies) and `tests/spec-compact.test.sh`. `SPEC_COMPACT_LOG` logs what the hook decided.

## reprompt 0.2.0 — 2026-10-15

### Added
- First public release, moved from a private marketplace. Rewrites a prompt to be more ambitious through three lenses from Felix Rieseberg's "How to be more ambitious": Altitude (the outcome behind the task and what Claude needs to own it), Depth (raw material, a professional's instruments, an outside judge with a pass threshold) and Range (the task in verbs, techniques borrowed from other fields, named passes). Returns short notes per lens, a stretch target for the user, and one rewritten prompt. Runs only as `/reprompt`.
- `tests/evals.json` with six prompts and their checks.

## signs-of-ai-writing 0.1.0 — 2026-09-18

### Added
- Initial release. Checks a piece of writing for AI tells on two layers and reports each with the exact quoted span, its category, and a concrete fix; or returns a de-slopped rewrite with a changelog that ends with the structural tells left as author decisions.
- **Surface catalog** (`references/catalog.md`), condensed from Wikipedia's *Signs of AI writing*: sixteen categories of tells, the AI-vocabulary lists by era, machine artifacts, signs of human writing, and a do-not-flag list.
- **Structural catalog** (`references/narrative.md`), from the StoryScope study (COLM 2026, arXiv 2604.03136): thematic over-determination, the embodied-emotion formula, structural streamlining, human-leaning structure, extrapolated essay analogues, low-confidence model fingerprints, a do-not-flag-structurally list, and the 30-feature calibration table. Applied by tier: fiction at full weight, memoir and essays as labeled extrapolations, short functional text skipped.
- `scripts/clean_text.py`, the required final step: scans for zero-width and direction characters and NFKC-normalizes homoglyphs.
- `tests/` with three fixtures, the exact subagent prompts, and every baseline and post-change report. The structural layer was tested RED/GREEN: a surface-cleaned AI story that the surface-only skill rated human is now reported as surface-clean but structurally AI, while Mansfield's "Miss Brill" stays human.

## Marketplace — 2026-09-02

### Added
- `LICENSE` (MIT) — both plugin manifests already declared MIT; now the repo actually ships it.
- `.gitignore` for editor state (`.idea/`, `.vscode/`, `.DS_Store`), `.claude/settings.local.json`, and `.env*`, so local state and secrets can't be committed from a fresh clone.
- `repository` field on both plugin manifests; `homepage` now points at each plugin's folder instead of a personal site.

### Changed
- README rewritten for public use: install via `/plugin marketplace add pronskiy/skills` up front, a section per plugin, and the maintainer-only release loop moved to a **Developing** section at the bottom.
- Documented what the Watchdog sends to Codex/OpenAI (uncommitted diff, untracked file list, last user request) and that it is off by default per project.
- Plugin descriptions said "three modes" — fusion-harness has had four since Duel Review landed in 0.1.1.

## fusion-harness 0.1.1 — 2026-06-29

### Added
- **Duel Review** — a skill that reviews a pull request with two agents. Claude fetches the PR via `gh` (description + diff), Claude and Codex each review it independently, they challenge each other for up to two rounds, then Claude (as chair) synthesizes one merged review (findings with severity, `file:line`, contested points flagged ⚔️) and presents it. Read-only; nothing is posted to the PR. Requires the `gh` CLI authenticated in addition to `codex`.

## fusion-harness 0.1.0 — 2026-06-27

### Added
- Initial release. Fuses Claude with the Codex CLI in three modes. Requires the `codex` CLI installed and authenticated (`codex login`).
- **Watchdog** — a `Stop` hook that sends each finished turn's uncommitted changes to `codex exec` (read-only, verdict shape pinned via `--output-schema`) and either blocks the stop on serious issues or surfaces a `warn`/`ok` note. Toggled per project with `/fusion-harness:watchdog on|off|status`; off by default; snapshot dedup skips re-reviewing identical state; `stop_hook_active` guards against block loops; fails open on any Codex error.
- **Duel Plan** — a skill where Claude and Codex each draft a plan, debate up to two rounds, then Claude (as chair) synthesizes one merged plan with contested points flagged ⚔️.
- **Consult** — a skill for an on-demand, read-only Codex second opinion on a specific question.

## spec-generator 0.1.0 — 2026-06-20

### Added
- Initial release.
- Two-phase skill: interview the user (rounds of 2–3 questions, options offered as tappable in chat or a numbered menu in the terminal), then produce the spec.
- `SPEC_template.md`: living-document header, changelog, status legend, Current focus pointer, executive summary, technical-decisions snapshot, ASCII architecture, fully-structured epics (phase status tables → detailed steps → exit guardrails with an actual-outcome column), risk register, append-only decision log, open questions, and update conventions.
- `CLAUDE_template.md`: Claude Code instructions that start at the Current focus pointer and drive the 🔲→🔄→✅ loop.
- Optional public/private spec split when the project is open source but some epics shouldn't be.
