## AI-writing check

**Overall:** Reads as human-written. I found no tells that hold up: no significance inflation, no participle tails, no AI-vocabulary pile-up, no em dashes, no chatbot residue. The one weak pattern is a single "X, not Y" contrast, and it does real work. Judged as 2026 text, so the post-2022 rules apply.

### Findings

1. **Negative parallelism (weak, one instance)** — "Run it as a reminder, not a gate"
   - Why: the "X, not Y" shape is a known tell when it manufactures depth. Here it states a real design choice, and the next clause backs it up ("it exits 0 even when it finds something, unless you pass `--strict`").
   - Fix: nothing needed. It is already the plain version of the claim. Flagged only so you know it is the single closest thing to a tell, and one instance proves nothing.

No other findings. I am not padding the list.

### Structure
N/A. This is a 270-word functional README, below the 500-word expository threshold, so there is no structure to judge.

### Reads as human
- **Plain copulas and verbs:** "is a small command-line tool", "has about forty entries", "reads the text", "prints one line per match". None of the *serves as / features / boasts* substitutions.
- **Specific, checkable details:** the `--strict` flag, the `.phrasecheck.toml` file with a real `extra = [...]` example, "about forty entries", the exit-0 behavior, and the concrete false-positive case ("the tapestry was restored in 1998").
- **Honest limits:** the Limits section says what the tool gets wrong ("It only knows English"). It does not use the "challenges and future prospects" formula and has no upbeat coda.
- **First-person origin line:** "I wrote it after a quarter of reading my own PR descriptions back and finding the same four openers in most of them." The specific figure ("a quarter", "four openers") and the dry self-deprecation are typical human voice.
- **Natural repetition:** "phrase" and "match" recur without elegant variation.
- **No punctuation tells:** no em dashes, straight quotes only, no emoji, no bold pile-up, sentence-case headings.
- **Do-not-flag items present and ignored:** Markdown and code fences (normal for a README), tidy grammar, and a short list of three examples (`delve`, `tapestry` and `seamless`) that are literal examples of the tool's behavior, not rule-of-three cadence. The three words in that list are on the AI-vocabulary list on purpose, because the tool searches for them.

### Hidden characters
Clean — no invisible characters (scripts/clean_text.py found nothing).
