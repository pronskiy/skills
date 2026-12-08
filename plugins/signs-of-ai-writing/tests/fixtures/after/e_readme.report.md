## AI-writing check

**Overall:** Reads as human-written. I found no tells to point at: no significance inflation, no participle tails, no AI-vocabulary pile-up, no chatbot residue. The phrases that look like tells (`delve`, `tapestry`, `seamless`, `whether you're X or Y`, `that's where X comes in`, `Here's the thing:`) are specimens the README quotes in backticks to describe what the tool matches. The author is not using them, so they are not scored. Treated as written in 2026.

### Findings

None. I looked at these and dropped them:

- "Run it as a reminder, not a gate" is a mild "X, not Y" contrast. It is a single instance and it states a real design choice (exit code 0 unless `--strict`), so it is not a negative-parallelism pattern.
- "It flags the phrase, not the intent" is the same shape, once, and it carries a concrete limitation that the next clause shows with an example.
- "The default list has about forty entries" is an approximate count, but it describes the tool's own data and is checkable in the repo. It is not unsupported proof.

### Structure
N/A. About 250 words of functional documentation (a README), below the 500-word floor for the expository tier. Structurally it is a plain what / usage / matching / limits layout. It states no moral and has no reconciliation arc.

### Reads as human
- Plain copulas and blunt verbs: "is a small command-line tool", "The default list has", "It only knows English", "it exits 0".
- Specific, checkable details: the exact `.phrasecheck.toml` syntax, `extra = ["synergy", "circle back"]`, the `--strict` flag, the stdin form `phrasecheck -`, and the case-insensitive, backtick-ignoring matching rule.
- An honest, concrete limitation with an example: "the tapestry was restored in 1998" will match. This is the opposite of a "challenges and future prospects" coda.
- A first-person closing line with a real, specific origin: "after a quarter of reading my own PR descriptions back and finding the same four openers in most of them." The tidy ending is a personal reason, not a stated lesson.
- Sentence-case headings, no bold pile-up, no emoji, straight quotes, no em dashes, and no rule-of-three runs.

### Hidden characters
Clean. `scripts/clean_text.py` found no invisible characters, and there is nothing to strip.
