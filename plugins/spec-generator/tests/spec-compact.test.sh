#!/usr/bin/env bash
# Tests for scripts/spec-compact.sh. Run: bash plugins/spec-generator/tests/spec-compact.test.sh
# Each test gets its own project dir (with a space in its path), its own
# TMPDIR for hook state, and feeds the hook the JSON Claude Code would send.

set -u

HOOK="$(cd "$(dirname "$0")/.." && pwd)/scripts/spec-compact.sh"
ROOT="$(mktemp -d "${TMPDIR:-/tmp}/spec-compact-test.XXXXXX")"
BASH_BIN="${BASH_BIN:-/bin/bash}"

ASK="Auto-compaction is postponed until SPEC.md is updated"
NOTE="SPEC.md is the source of truth"
REREAD="re-read SPEC.md"

fail() { echo "  FAIL: $*" >&2; exit 1; }
assert_eq() { [ "$1" = "$2" ] || fail "${3:-value}: expected [$2], got [$1]"; }
assert_contains() { case "$1" in *"$2"*) ;; *) fail "[$1] does not contain [$2]";; esac; }
assert_empty() { [ -z "$1" ] || fail "${2:-output} should be empty, got [$1]"; }
assert_file() { [ -e "$1" ] || fail "missing: $1"; }
assert_no_file() { [ ! -e "$1" ] || fail "should not exist: $1"; }
assert_json() {
	command -v python3 > /dev/null 2>&1 || return 0
	printf '%s' "$1" | python3 -c 'import json,sys; json.load(sys.stdin)' 2> /dev/null || fail "not valid JSON: [$1]"
}

setup() {
	T="$ROOT/$1"
	mkdir -p "$T/tmp" "$T/my project"
	export TMPDIR="$T/tmp"
	export CLAUDE_PROJECT_DIR="$T/my project"
	git -C "$CLAUDE_PROJECT_DIR" init -q
	STATE="$TMPDIR/spec-compact"
	SPEC="$CLAUDE_PROJECT_DIR/SPEC.md"
	SID=s1
}

spec_fixture() {
	printf '# Spec\n\n### Status legend\n\n🔲 Not started · 🔄 In progress · ✅ Done\n\n> **Current focus:** S1\n' > "$SPEC"
}

# Claude edits SPEC.md some time after the first block.
update_spec() {
	touch -t 200001010000 "$STATE/$SID.since"
	echo "edited" >> "$SPEC"
}

# run_hook <json>: sets OUT, ERR, RC.
run_hook() {
	OUT="$(printf '%s' "$1" | (cd "$CLAUDE_PROJECT_DIR" && "$BASH_BIN" "$HOOK") 2> "$T/err")"
	RC=$?
	ERR="$(cat "$T/err")"
}
pre() { run_hook "{\"session_id\":\"$SID\",\"hook_event_name\":\"PreCompact\",\"trigger\":\"${1:-auto}\",\"custom_instructions\":null}"; }
post() { run_hook "{\"session_id\":\"$SID\",\"hook_event_name\":\"PostToolUse\",\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}"; }
stop() { run_hook "{\"session_id\":\"$SID\",\"hook_event_name\":\"Stop\",\"stop_hook_active\":${1:-false}}"; }
start() { run_hook "{\"session_id\":\"$SID\",\"hook_event_name\":\"SessionStart\",\"source\":\"${1:-compact}\"}"; }

assert_no_state() {
	assert_no_file "$STATE/$SID.since"
	assert_no_file "$STATE/$SID.blocks"
	assert_no_file "$STATE/$SID.remind"
}

# ---------------------------------------------------------------- tests

test_no_spec_is_silent() {
	pre; assert_eq "$RC" 0 "PreCompact rc"; assert_empty "$OUT"
	post; assert_eq "$RC" 0 "PostToolUse rc"; assert_empty "$OUT"
	stop; assert_eq "$RC" 0 "Stop rc"; assert_empty "$OUT"
	start; assert_eq "$RC" 0 "SessionStart rc"; assert_empty "$OUT"
	assert_no_state
}

test_foreign_spec_is_silent() {
	echo "# Some other spec" > "$SPEC"
	pre
	assert_eq "$RC" 0 "rc"
	assert_empty "$OUT"
	assert_no_state
}

test_precompact_auto_blocks_first() {
	spec_fixture
	pre
	assert_eq "$RC" 2 "rc"
	[ -n "$ERR" ] || fail "stderr should explain the block"
	assert_file "$STATE/$SID.since"
	assert_eq "$(cat "$STATE/$SID.blocks")" 1 "blocks"
	assert_file "$STATE/$SID.remind"
}

test_precompact_allows_after_spec_update() {
	spec_fixture
	pre; assert_eq "$RC" 2 "first rc"
	update_spec
	pre
	assert_eq "$RC" 0 "second rc"
	assert_contains "$OUT" "$NOTE"
	assert_no_state
}

test_precompact_allows_after_three_blocks() {
	spec_fixture
	pre; assert_eq "$RC" 2 "block 1"
	pre; assert_eq "$RC" 2 "block 2"
	pre; assert_eq "$RC" 2 "block 3"
	pre
	assert_eq "$RC" 0 "fourth rc"
	assert_contains "$OUT" "$NOTE"
	assert_no_state
}

test_precompact_manual_never_blocks() {
	spec_fixture
	pre manual
	assert_eq "$RC" 0 "rc"
	assert_contains "$OUT" "$NOTE"
	assert_no_state
}

test_posttooluse_reminds_once() {
	spec_fixture
	pre
	post
	assert_eq "$RC" 0 "rc"
	assert_contains "$OUT" '"additionalContext"'
	assert_contains "$OUT" '"PostToolUse"'
	assert_contains "$OUT" "$ASK"
	assert_json "$OUT"
	post
	assert_empty "$OUT" "second PostToolUse"
}

test_posttooluse_silent_after_spec_update() {
	spec_fixture
	pre
	update_spec
	post
	assert_empty "$OUT"
}

test_stop_blocks_until_updated() {
	spec_fixture
	pre
	stop false
	assert_contains "$OUT" '"decision":"block"'
	assert_contains "$OUT" "$ASK"
	assert_json "$OUT"
	stop true
	assert_empty "$OUT" "with stop_hook_active"
	update_spec
	stop false
	assert_empty "$OUT" "after update"
}

test_sessionstart_compact_rereads_and_clears() {
	spec_fixture
	pre
	start startup
	assert_empty "$OUT" "startup"
	start compact
	assert_contains "$OUT" "$REREAD"
	assert_contains "$OUT" '"SessionStart"'
	assert_json "$OUT"
	assert_no_state
}

test_spaced_json() {
	spec_fixture
	run_hook "{ \"session_id\": \"$SID\", \"hook_event_name\": \"PreCompact\", \"trigger\": \"auto\" }"
	assert_eq "$RC" 2 "rc"
	assert_eq "$(cat "$STATE/$SID.blocks")" 1 "blocks"
}

test_sessions_are_independent() {
	spec_fixture
	pre
	SID=s2
	post
	assert_empty "$OUT" "other session"
	stop false
	assert_empty "$OUT" "other session stop"
}

test_debug_log() {
	spec_fixture
	export SPEC_COMPACT_LOG="$T/log"
	pre
	post
	update_spec
	pre
	start compact
	assert_eq "$(cut -d' ' -f2 "$T/log" | tr '\n' ' ')" "block remind allow reread " "log events"
}

# A subagent's hook input has the main session's session_id plus agent_id,
# which comes before hook_event_name.
sub() { run_hook "{\"session_id\":\"$SID\",\"cwd\":\"/x\",\"agent_id\":\"a1\",\"agent_type\":\"general-purpose\",\"hook_event_name\":\"$1\",\"trigger\":\"auto\",\"tool_name\":\"Read\",\"tool_input\":{\"file_path\":\"/x\"}}"; }

test_subagent_precompact_is_ignored() {
	spec_fixture
	sub PreCompact
	assert_eq "$RC" 0 "rc"
	assert_empty "$OUT"
	assert_no_state
}

test_subagent_does_not_take_the_reminder() {
	spec_fixture
	pre
	sub PostToolUse
	assert_empty "$OUT" "subagent PostToolUse"
	post
	assert_contains "$OUT" "$ASK"
}

test_agent_id_inside_tool_input_is_not_a_subagent() {
	spec_fixture
	pre
	run_hook "{\"session_id\":\"$SID\",\"hook_event_name\":\"PostToolUse\",\"tool_name\":\"mcp__x__stop\",\"tool_input\":{\"agent_id\":\"x\"}}"
	assert_contains "$OUT" "$ASK"
}

test_parallel_tool_calls_get_one_reminder() {
	spec_fixture
	pre
	local i n=0
	for i in 1 2 3 4 5 6 7 8; do
		(post; printf '%s' "$OUT" > "$T/par.$i") &
	done
	wait
	for i in 1 2 3 4 5 6 7 8; do
		grep -q "$ASK" "$T/par.$i" && n=$((n + 1))
	done
	assert_eq "$n" 1 "reminders"
}

test_unwritable_state_fails_open() {
	spec_fixture
	chmod 555 "$TMPDIR"
	pre
	chmod 755 "$TMPDIR"
	assert_eq "$RC" 0 "rc"
	assert_contains "$OUT" "$NOTE"
}

# ---------------------------------------------------------------- runner

passed=0
failed=0
for t in $(declare -F | awk '{print $3}' | grep '^test_'); do
	if (setup "$t" && "$t") > "$ROOT/$t.out" 2>&1; then
		passed=$((passed + 1))
		echo "ok   $t"
	else
		failed=$((failed + 1))
		echo "FAIL $t"
		sed 's/^/     /' "$ROOT/$t.out"
	fi
done
echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ] && rm -rf "$ROOT"
[ "$failed" -eq 0 ]
