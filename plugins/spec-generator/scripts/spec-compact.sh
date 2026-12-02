#!/usr/bin/env bash
# spec-generator: keep SPEC.md current across auto-compaction.
#
# One script for four hook events (see ../hooks/hooks.json):
#   PreCompact    auto: postpone compaction (exit 2) until SPEC.md has changed,
#                 at most MAX_BLOCKS times. When compaction goes ahead (and for
#                 a manual /compact), ask the summary to name the current step.
#   PostToolUse   once per postponement: ask Claude to update SPEC.md now.
#   Stop          the same ask, if the turn ends before SPEC.md was updated.
#   SessionStart  after compaction: tell Claude to re-read SPEC.md.
#
# Does nothing unless the project has a spec-generator SPEC.md (one with the
# "🔲 Not started" legend and a "Current focus" pointer).
# Set SPEC_COMPACT_LOG=<file> to log one line per decision.

set -u

MAX_BLOCKS=3

ASK="Auto-compaction is postponed until SPEC.md is updated. Update SPEC.md now, following its How to Update This Document section: step statuses and Notes, the Current focus pointer, Decisions, guardrail Actual outcome, open questions, and anything learned in this session that is not written down yet. Make all SPEC.md edits in one message, then continue the task."
NOTE="This project is driven by SPEC.md (spec-generator). In the summary, name the SPEC.md step being worked on by its step ID and state that SPEC.md is the source of truth for progress and decisions."
REREAD="Context was just compacted. Before continuing, re-read SPEC.md: the Current focus pointer, the status tables and Decisions. Continue from there."

input="$(tr '\n' ' ')"

# A subagent's hook input has the main session's session_id plus agent_id
# (before hook_event_name). Its compaction and tool calls are not ours.
case "${input%%\"hook_event_name\"*}" in *'"agent_id"'*) exit 0 ;; esac

# field <name>: the first value of "name": "value" (or a bare true/false) in
# the hook input. Common fields such as session_id come first in it.
field() {
	printf '%s' "$input" |
		grep -o "\"$1\"[[:space:]]*:[[:space:]]*\"\{0,1\}[^\",}]*" |
		head -n 1 |
		sed 's/^[^:]*:[[:space:]]*"\{0,1\}//; s/[[:space:]]*$//'
}

sid="$(field session_id)"
sid="$(printf '%s' "$sid" | tr -c 'A-Za-z0-9_-' '_')"
[ -n "$sid" ] || exit 0

state="${TMPDIR:-/tmp}"
state="${state%/}/spec-compact"
since="$state/$sid.since"
blocks="$state/$sid.blocks"
remind="$state/$sid.remind"

log() {
	if [ -n "${SPEC_COMPACT_LOG:-}" ]; then
		echo "$(date +%H:%M:%S) $* $sid" >> "$SPEC_COMPACT_LOG"
	fi
}

# Sets $spec; true when the project's SPEC.md was written by spec-generator.
find_spec() {
	local dir="${CLAUDE_PROJECT_DIR:-$PWD}" top
	top="$(git -C "$dir" rev-parse --show-toplevel 2> /dev/null)" && dir="$top"
	spec="$dir/SPEC.md"
	[ -f "$spec" ] && grep -q '🔲 Not started' "$spec" && grep -q 'Current focus' "$spec"
}

spec_updated() { [ "$spec" -nt "$since" ]; }
clear_state() { rm -f "$since" "$blocks" "$remind" 2> /dev/null; }

# record_block <n>: save the n-th postponement. False when the state can't be
# written; then the caller lets compaction through instead of blocking forever.
record_block() {
	mkdir -p "$state" &&
		{ [ -e "$since" ] || touch "$since"; } &&
		echo "$1" > "$blocks" &&
		touch "$remind"
} 2> /dev/null

case "$(field hook_event_name)" in
	PreCompact)
		find_spec || exit 0
		if [ "$(field trigger)" = "auto" ]; then
			n="$(cat "$blocks" 2> /dev/null || echo 0)"
			if [ -e "$since" ] && spec_updated; then
				log allow updated
			elif [ "$n" -ge "$MAX_BLOCKS" ]; then
				log allow cap
			elif record_block $((n + 1)); then
				log block
				echo "spec-generator: auto-compaction postponed until SPEC.md is updated ($((n + 1))/$MAX_BLOCKS)" >&2
				exit 2
			else
				log allow unwritable
			fi
			clear_state
		fi
		echo "$NOTE"
		;;
	PostToolUse)
		[ -e "$remind" ] || exit 0
		# Parallel tool calls run this at once; only the one that wins the
		# rename sends the reminder.
		mv "$remind" "$remind.$$" 2> /dev/null || exit 0
		rm -f "$remind.$$"
		find_spec || exit 0
		spec_updated && exit 0
		log remind
		printf '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"%s"}}\n' "$ASK"
		;;
	Stop)
		[ -e "$since" ] || exit 0
		[ "$(field stop_hook_active)" = "true" ] && exit 0
		find_spec || exit 0
		spec_updated && exit 0
		rm -f "$remind"
		log ask
		printf '{"decision":"block","reason":"%s"}\n' "$ASK"
		;;
	SessionStart)
		[ "$(field source)" = "compact" ] || exit 0
		clear_state
		find_spec || exit 0
		log reread
		printf '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$REREAD"
		;;
esac
exit 0
