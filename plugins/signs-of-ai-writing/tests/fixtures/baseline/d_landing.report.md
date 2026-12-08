## AI-writing check

**Overall:** Reads moderately AI-flavored, mostly in the stock landing-page moves: a stacked adjective string, "it's more than just X", "The result?", "Here's the thing:", "Say goodbye to...". The vocabulary is clean (no *delve*, *vibrant*, *testament*), there are no em dashes, and several lines are concrete and specific, so this could equally be a human writing in standard SaaS-marketing voice or a human draft with AI polish. Treat these as spans worth tightening, not proof of authorship.

### Findings

1. **Promotional language / buzzword stacking** — "HIPAA-ready, cloud-native, AI-powered, all-in-one scheduling platform"
   - Why: four stacked product adjectives that describe the category, not what Tidepool does; "all-in-one" and "AI-powered" are the filler of generic product copy.
   - Fix: keep the one that carries a checkable claim and say the rest in the next sentence, which already does ("connects to your practice management software, reads your chair and hygienist calendars"). E.g. "Tidepool is a HIPAA-ready scheduling platform for dental clinics." If it is AI-powered, say what the AI does (e.g. picks who to text first); none is described in the source.

2. **Negative parallelism** — "It's more than just a calendar."
   - Why: knocks down a strawman to manufacture depth. Nobody claimed it was just a calendar.
   - Fix: state the positive claim directly: "Tidepool keeps a record of who cancels late, who rebooks, and which time slots go unfilled, so your office manager can see where the week leaks." Drop the first sentence.

3. **Rhetorical-question and conversational filler openers** — "The result? Fewer empty chairs and fewer calls." / "Here's the thing: reminders alone don't fix no-shows." / "That's where Tidepool comes in." / "Imagine a front desk that starts the day with every gap already filled."
   - Why: a cluster of chatbot-marketing staples (setup question, "here's the thing", "that's where X comes in", "imagine"). Each one delays the point by a beat.
   - Fix: cut the lead-ins. "Fewer empty chairs and fewer calls." "Reminders alone don't fix no-shows." For "That's where Tidepool comes in", go straight to "Tidepool is..." For "Imagine...", start at "When a patient cancels, Tidepool texts the people on your waitlist..."

4. **Cliche ad slogan / generic call to action** — "Say goodbye to double-bookings and the Monday-morning voicemail pile." / "Ready to get started?"
   - Why: "Say goodbye to" and "Ready to get started?" are the template openers and closers of generated landing pages. The "Monday-morning voicemail pile" is a decent specific; the frame around it is stock.
   - Fix: "Fewer double-bookings and no Monday-morning voicemail pile." For the closer, drop the question: "Book a fifteen-minute demo and we'll connect it to your system on the call."

5. **Rule of three** — "Patients call to book, call to move, and forget to call when they can't make it." / "who cancels late, who rebooks, and which time slots go unfilled"
   - Why: two triads in a short page, both with the cadence-friendly third item. The first has a nice human twist in the last beat, so it is the weaker flag.
   - Fix: keep the first. In the second, trim to what the office manager actually looks at, if the third item (unfilled slots) is the point, lead with it.

6. **Vague, unsupported credibility claim and stiff phrasing** — "Trusted by 2,000+ clinics across North America, Tidepool helps you to run a fuller schedule with a smaller front-desk load."
   - Why: "Trusted by" with no names, plus "helps you to run", a dressed-up verb phrase; "fuller schedule with a smaller front-desk load" is a balanced antithesis for its own sake.
   - Fix: "More than 2,000 clinics in North America use Tidepool." Name two or add a real result (for example "cut no-shows by X% at Y clinic"). No such number appears in the source, so this is a content gap the author needs to fill.

7. **Opening "Whether you're X or Y" frame** — "Whether you're a solo practice or a twelve-chair group, your front desk spends too much of the day on the phone."
   - Why: the "whether you're a... or a..." audience sweep is a common generated opener. Weak on its own; the "twelve-chair group" is specific enough that it nearly earns its place.
   - Fix: lead with the problem: "Your front desk spends too much of the day on the phone." Optional.

### Structure
N/A: about 280 words of functional marketing copy, below the 500-word threshold for even the expository tier. No structural verdict.

### Reads as human
- Plain copulas and blunt verbs throughout: "Tidepool is...", "texts the people on your waitlist", "holds the slot for the first one who replies".
- Concrete, checkable details: "twelve-chair group", "chair and hygienist calendars", "text message", "fifteen-minute demo", "no setup cost and no contract", "first month is free".
- A real mechanism explained plainly: the one-reply cancel that "puts the freed slot back on the waitlist before your receptionist sees the message".
- Idiomatic, un-polished turns: "where the week leaks", "Monday-morning voicemail pile".
- No em dashes, no curly quotes, no significance inflation, no "-ing" analysis tails, no AI-vocabulary words (the nearest is the adjective stack in finding 1).
- Marketing-page conventions (a CTA, a pricing blurb, a trust line) are normal for the genre and not flagged on their own.

### Hidden characters
Clean. No invisible characters found by `scripts/clean_text.py`.
