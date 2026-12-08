# phrasecheck

phrasecheck is a small command-line tool that warns about stock phrases in a pull request description before you post it. It reads the text from a file or from standard input and prints one line per match.

```bash
phrasecheck pr.md
echo "We should delve into this" | phrasecheck -
```

## What it matches

The default list has about forty entries. Some are single words, such as `delve`, `tapestry` and `seamless`. Others are constructions, such as `whether you're X or Y` and `that's where X comes in`. A few are openers like `Here's the thing:`. Matching is case-insensitive and ignores anything inside backticks, so a description that quotes a phrase while discussing it does not trigger a warning.

You can add your own phrases in `.phrasecheck.toml`:

```toml
extra = ["synergy", "circle back"]
```

## Limits

It only knows English. It flags the phrase, not the intent, so a sentence such as "the tapestry was restored in 1998" will match. Run it as a reminder, not a gate: it exits 0 even when it finds something, unless you pass `--strict`.

I wrote it after a quarter of reading my own PR descriptions back and finding the same four openers in most of them.
