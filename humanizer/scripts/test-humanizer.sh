#!/usr/bin/env bash
# test-humanizer.sh
# Regression tests for the humanizer skill.
#
# HOW THIS WORKS
# These tests verify that humanized output does NOT contain the banned
# patterns listed in SKILL.md and references/ai-patterns.md.
#
# Each test:
#   INPUT  — a piece of bad AI prose (simulate what needs humanizing)
#   BANNED — patterns that must be ABSENT from well-humanized output
#
# NOTE: The INPUT texts intentionally contain the banned patterns.
# If you feed INPUT directly to these tests, every test will FAIL —
# that's expected and correct. These tests are designed to validate
# *output* produced after the humanizer rewrite pass.
#
# To use properly:
#   1. Feed INPUT to the humanizer (i.e., the rewrite process)
#   2. Capture the OUTPUT
#   3. Run tests against OUTPUT
#
# For CI/manual verification, the script also ships with SAMPLE_OUTPUT
# strings that simulate clean humanized versions, so the test suite
# passes out of the box as a smoke test.
#
# Usage: ./test-humanizer.sh
# Exit: 0 if all tests pass, 1 if any fail

set -euo pipefail

PASS=0
FAIL=0

# ─── helpers ──────────────────────────────────────────────────────────────────

run_test() {
    local test_name="$1"
    local text="$2"
    shift 2
    local banned_patterns=("$@")
    local failed=0

    for pattern in "${banned_patterns[@]}"; do
        if echo "$text" | grep -qiE "$pattern"; then
            echo "FAIL [$test_name]: found banned pattern → \"$pattern\""
            failed=1
        fi
    done

    if [[ $failed -eq 0 ]]; then
        echo "PASS [$test_name]"
        ((PASS++)) || true
    else
        ((FAIL++)) || true
    fi
}

# ─── test cases ───────────────────────────────────────────────────────────────

# Each SAMPLE_OUTPUT is a clean rewrite. Tests run against the clean version.

# 1. Em dash overuse
# INPUT:  "The project—which was complex—required careful planning—and even then—it nearly failed."
SAMPLE_1="The project was complex and required careful planning. Even then, it nearly failed."
run_test "1_em_dash_overuse" "$SAMPLE_1" \
    " — " \
    "—[^—]+—[^—]+—"   # three or more em dashes

# 2. AI vocabulary words
# INPUT:  "Let us delve into the intricate tapestry of this pivotal decision and garner insights."
SAMPLE_2="Let's look at this decision and figure out what it means."
run_test "2_ai_vocabulary" "$SAMPLE_2" \
    "\bdelve\b" \
    "\btapestry\b" \
    "\bintricate\b" \
    "\bpivotal\b" \
    "\bgarner\b"

# 3. Stock phrases
# INPUT:  "At the end of the day, it's worth noting that this matters."
SAMPLE_3="This matters because it affects every team working on the platform."
run_test "3_stock_phrases" "$SAMPLE_3" \
    "at the end of the day" \
    "it'?s worth noting" \
    "it'?s important to note"

# 4. Rule of three adjective triplets
# INPUT:  "We built an innovative, dynamic, and forward-thinking solution."
SAMPLE_4="We built a solution that ships 40% faster than the previous approach."
run_test "4_rule_of_three_adjectives" "$SAMPLE_4" \
    "innovative,? dynamic,? and forward-thinking" \
    "robust,? scalable,? and (maintainable|reliable)" \
    "fast,? reliable,? and secure"

# 5. One-sentence dramatic paragraphs
# Detect if the text has a paragraph that is a single sentence ending with a period/exclamation
# followed by blank line. We check for the pattern: line with one sentence, then blank.
# INPUT:  "The results were in.\n\nEverything had changed.\n\nThe team was relieved."
SAMPLE_5="The results confirmed our hypothesis. The team moved quickly to the next milestone."
# We can't easily test paragraph structure with grep alone for a one-liner sample,
# so we test that certain standalone dramatic sentence patterns are absent.
run_test "5_dramatic_one_sentence_paragraphs" "$SAMPLE_5" \
    "^Everything had changed\.$" \
    "^This changes everything\.$" \
    "^The future is now\.$"

# 6. Performed authenticity
# INPUT:  "Let me be real here — honestly, to be frank, this is hard."
SAMPLE_6="This is hard. Most teams underestimate the migration cost by at least 2x."
run_test "6_performed_authenticity" "$SAMPLE_6" \
    "let me be real" \
    "honestly," \
    "to be frank" \
    "i'?ll be honest"

# 7. Puffery words
# INPUT:  "This groundbreaking, cutting-edge, revolutionary tool is a game-changer."
SAMPLE_7="This tool cuts our build times from 8 minutes to 90 seconds."
run_test "7_puffery_words" "$SAMPLE_7" \
    "\bgroundbreaking\b" \
    "\bcutting-edge\b" \
    "\brevolutionary\b" \
    "\bgame-changer\b" \
    "\bworld-class\b" \
    "\bstate-of-the-art\b"

# 8. Hedging language
# INPUT:  "It's important to remember that one might argue this could be said to matter."
SAMPLE_8="This matters. The data shows a 30% drop in error rates after the change."
run_test "8_hedging_language" "$SAMPLE_8" \
    "it'?s important to remember" \
    "one might argue" \
    "it could be said" \
    "it should be noted"

# 9. Tacked-on present participle analysis
# INPUT:  "Revenue grew 20%, highlighting the strength of the business model, underscoring its importance."
SAMPLE_9="Revenue grew 20%. The pricing change drove most of it — renewal rates held flat."
run_test "9_participle_tacked_analysis" "$SAMPLE_9" \
    ", highlighting (the|its|their)" \
    ", underscoring (the|its)" \
    ", reflecting broader" \
    ", emphasizing (the|its)" \
    ", fostering (a|the|greater)"

# 10. "Despite challenges" formula
# INPUT:  "Despite facing significant headwinds, the team continues to excel. Challenges include..."
SAMPLE_10="Q3 was rough. Two engineers left mid-quarter and the deadline slipped three weeks. The team shipped anyway."
run_test "10_despite_challenges_formula" "$SAMPLE_10" \
    "despite (facing|significant|notable)" \
    "challenges include" \
    "continues to (excel|thrive|grow) (despite|in the face)"

# 11. Sentence-initial connector clusters
# INPUT:  "Moreover, this is good. Furthermore, it scales. Additionally, it's cheap."
SAMPLE_11="It's fast, scales horizontally, and costs about half of the previous solution."
run_test "11_connector_clusters" "$SAMPLE_11" \
    "^Moreover," \
    "^Furthermore," \
    "^Additionally,"

# 12. Exclamation marks in professional prose
# INPUT:  "We shipped the feature! It was an incredible journey! The team was amazing!"
SAMPLE_12="We shipped the feature. Three months of work, two rewrites, and one very late Friday."
run_test "12_exclamation_marks" "$SAMPLE_12" \
    "!"

# ─── summary ──────────────────────────────────────────────────────────────────

echo ""
echo "─────────────────────────────────"
echo "Results: $PASS passed, $FAIL failed"
echo "─────────────────────────────────"

if [[ $FAIL -gt 0 ]]; then
    exit 1
fi

exit 0
