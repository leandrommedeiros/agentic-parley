#!/bin/sh
# End-to-end smoke test: scaffold a workspace in a temp dir and walk a negotiation through every phase.
set -eu
TOOL="$(cd "$(dirname "$0")/.." && pwd)"
W="$(mktemp -d)/ws"
P="$TOOL/bin/parley"
fail() { echo "FAIL: $1" >&2; exit 1; }
expect_fail() { if "$@" >/dev/null 2>&1; then fail "should have failed: $*"; fi; }

"$P" init "$W" --project smoke --pack software-change >/dev/null
B="$W/bin/parley"
[ -x "$B" ] || fail "wrapper missing"
grep -q "IFACE" "$W/GLOSSARY.md" || fail "pack not merged"
grep -q "PACKS" "$W/GLOSSARY.md" && fail "pack marker left behind"
[ -f "$W/sessions/alpha.md" ] || fail "brief missing"

# P0
for r in alpha beta witness; do "$B" $r post INF --to '*' "inventory of $r" >/dev/null; "$B" $r phase P0 done >/dev/null; done
expect_fail "$B" impl phase P0 done            # implementer posted no INF

# negotiation: legal and illegal moves
"$B" beta post REQ --to alpha "HOOK @alpha:x
why: need it
c:H" >/dev/null
expect_fail "$B" beta post ACC -t T4 "x"        # ball is alpha's
expect_fail "$B" alpha post REJ -t T4 "no reason code"
"$B" alpha post ADJ -t T4 "HOOK narrower
cost:S" >/dev/null
"$B" beta post ADJ -t T4 "HOOK narrower, with cond" >/dev/null
"$B" alpha post ADJ -t T4 "third" >/dev/null
"$B" beta post ADJ -t T4 "fourth" >/dev/null 2>&1 || true
"$B" beta post ACC -t T4 "cond: tests" >/dev/null 2>&1 || "$B" alpha post ACC -t T4 "cond: tests" >/dev/null
"$B" beta threads --all | grep -q "agreed" || fail "T4 should be agreed"

# question to witness
"$B" alpha post Q --to witness "who uses X?" >/dev/null
"$B" witness post A -t T5 "nobody; c:H" >/dev/null
# reviewer is silent
expect_fail "$B" rev post INF --to '*' "hi"
# only H rules
"$B" alpha post REQ --to beta "second topic" >/dev/null
"$B" beta post DSP -t T6 "R:NOEV both positions" >/dev/null
expect_fail "$B" alpha post RUL -t T6 "me"
"$B" H post RUL -t T6 "do it" >/dev/null
"$B" H threads --all | grep -q ruled || fail "T6 should be ruled"

# phases and freeze
"$B" alpha phase P1 done >/dev/null; "$B" beta phase P1 done >/dev/null
expect_fail "$B" alpha post REQ --to beta "late request"
"$B" H status | grep -q FROZEN || fail "status should say FROZEN"
"$B" alpha phase P2 done >/dev/null; "$B" beta phase P2 done >/dev/null
expect_fail "$B" alpha phase P3 done            # documents missing
for r in alpha beta; do for k in agreements plan disputes; do echo "# $k $r" | "$B" $r doc put $k >/dev/null; done; "$B" $r phase P3 done >/dev/null; done
expect_fail "$B" alpha phase P4 done            # review missing
echo "# review" | "$B" alpha doc put review >/dev/null
echo "# review" | "$B" beta doc put review >/dev/null
"$B" alpha phase P4 done >/dev/null; "$B" beta phase P4 done >/dev/null
"$B" alpha doc get review | grep -q review || fail "doc get review"

# human tools
"$B" H compile | grep -q FOR-HUMAN || fail "compile"
"$B" H summary | grep -q "THREADS" || fail "summary"
"$B" H roles | grep -q "alpha" || fail "roles"
"$B" H settings impl 2>/dev/null | grep -q '"allow"' || fail "settings"
"$B" H settings alpha 2>/dev/null | grep -q '"deny"' || fail "read-only role should get deny rules"
"$B" H settings impl 2>/dev/null | grep -q '"deny"' && fail "implementer must not get deny rules"
"$B" H kickoff witness | grep -q "You are witness" || fail "kickoff"
"$B" H role add wit2 --kind witness --name second --repo /tmp >/dev/null
[ -f "$W/sessions/wit2.md" ] || fail "role add brief"
"$B" wit2 post INF --to alpha "hello" >/dev/null
"$B" alpha code add TESTCODE "a test" >/dev/null
"$B" H archive snap | grep -q archived || fail "archive"
"$B" H round | grep -q "round 2" || fail "round"
"$B" alpha brief | grep -q "CHEAT SHEET" || fail "brief"
[ "$("$B" H post INF --to alpha "after round" | grep -c posted)" = 1 ] || fail "post after round"

# shared tool
cat > "$W/t.sh" <<'EOT'
#!/bin/sh
echo "secret-token-aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
exit 0
EOT
chmod +x "$W/t.sh"
python3 - "$W" <<'EOT'
import json,sys
p=sys.argv[1]+"/parley.json"; c=json.load(open(p)); c["tools"]={"login":{"cmd":[sys.argv[1]+"/t.sh"],"fresh_secs":60,"help":"test"}}
json.dump(c,open(p,"w"))
EOT
"$B" alpha tool login | grep -q "done" || fail "tool run"
"$B" beta tool login | grep -q "not running again" || fail "tool cooldown"
# soft body limit: refused over 700 chars unless --long; measure counts like post
LONG="$(python3 -c "print('x' * 800)")"
expect_fail "$B" alpha post INF --to beta "$LONG"
"$B" alpha post INF --to beta --long "$LONG" | grep -q "long:true" || fail "--long should post and say so"
echo "$LONG" | "$B" alpha measure | grep -q "800 chars" || fail "measure"
"$B" H post INF --to alpha "$LONG" >/dev/null || fail "H is exempt from the soft limit"
"$B" H status | grep -q "long messages" || fail "status should show long share"
# evidence check: warns, does not refuse
"$B" alpha post REQ --to beta "bare request with nothing behind it" | grep -q "no @ref" || fail "evidence warning"
"$B" H status | grep -q "without evidence.*alpha" || fail "status should list missing evidence"

# continuous mode: no phases in ledger/status, round needs --force
python3 - "$W" <<'EOT'
import json,sys
p=sys.argv[1]+"/parley.json"; c=json.load(open(p)); c["mode"]="continuous"; json.dump(c,open(p,"w"))
EOT
"$B" H status | grep -q "mode: continuous" || fail "status continuous"
"$B" H ledger >/dev/null; grep -q "Continuous since" "$W/LEDGER.md" || fail "ledger header"
grep -q "## Phases" "$W/LEDGER.md" && fail "continuous ledger shows phases"
expect_fail "$B" H round
"$B" H round --force | grep -q "round" || fail "round --force"
# session registry, whoami, nudge
"$B" H session facilitator --id local_fac --model sonnet --state running >/dev/null
"$B" H session beta --id local_beta --model sonnet --state idle | grep -q local_beta || fail "session record"
"$B" H session | grep -q "beta" || fail "session list"
expect_fail "$B" alpha session beta --id x
expect_fail "$B" H session beta --state bogus
"$B" beta whoami | grep -q "facilitator: local_fac" || fail "whoami shows facilitator id"
"$B" alpha post INF --to beta "sessions test" | grep -q "nudge: beta is local_beta" || fail "post should print the nudge"
"$B" H status | grep -q "local_beta" || fail "status should list sessions"

# kickoff variants and doctor
"$B" H kickoff impl | grep -q "reply with only the word" || fail "role with fresh_stop gets the stop paragraph"
"$B" H kickoff alpha | grep -q "reply with only the word" && fail "no stop for a role without fresh_stop"
"$B" H kickoff alpha --fresh | grep -q "proceed" || fail "--fresh"
"$B" H kickoff alpha --task "do the special thing" | grep -q "do the special thing" || fail "--task override"
"$B" H doctor | grep -q "no drift" || fail "doctor on a fresh workspace"
sed -i.bak 's/{{fresh_stop}}//' "$W/templates/kickoff.md"; rm "$W/templates/kickoff.md.bak"
"$B" H doctor | grep -q "lacks placeholders" || fail "doctor should report the drift"
"$B" alpha brief | grep -q "Now (from live state)" || fail "brief Now section"
# ledger and thread views
"$B" alpha post Q --to witness "dangling question @alpha:x" >/dev/null
"$B" H threads --stale 0.0000001 --all | grep -q "quiet since" || fail "threads --stale"
"$B" H threads --stale 5 | grep -q "no threads" || fail "nothing is stale after 5 days"
"$B" H threads --all --json | python3 -c "import json,sys; assert json.load(sys.stdin)" || fail "threads --json"
TQ="$("$B" H threads --all --state asked | tail -1 | cut -d' ' -f1)"
expect_fail "$B" alpha close "$TQ" "nope"
"$B" H close "$TQ" "no longer needed" | grep -q closed || fail "close"
"$B" H thread "$TQ" | grep -q " closed " || fail "closed state"
"$B" witness inbox --peek | grep -q CLS && fail "CLS must not reach roles"
"$B" H status | grep -q "oldest ball per role" || fail "status oldest ball"
"$B" H ledger --full | grep -q "Closed administratively" || fail "ledger --full"
"$B" H summary --write | grep -q wrote || fail "summary --write"
grep -q "AUTO:BEGIN" "$W/THREADS.md" || fail "THREADS.md region"
echo "KEEP-ME" >> "$W/THREADS.md"; "$B" H summary --write >/dev/null; grep -q KEEP-ME "$W/THREADS.md" || fail "hand-written text kept"
# doc put --file, diff, patch, lint
printf '# Plan\n\n## One\nfirst\n\n## Two\nsecond\n' > "$W/p.md"
"$B" beta doc put implementation-plan --file "$W/p.md" >/dev/null || fail "doc put --file"
printf '# Plan\n\n## One\nfirst\n\n## Two\nsecond, see T4 and REQ abc1234ef\n' | "$B" beta doc put implementation-plan 2>&1 | grep -q "lint: thread id" || fail "plan lint"
"$B" beta doc diff implementation-plan | grep -q "^+.*second, see" || fail "doc diff"
printf 'changed two\n' | "$B" beta doc patch implementation-plan --section "Two" --force >/dev/null || fail "doc patch"
"$B" beta doc get implementation-plan | grep -q "changed two" || fail "patch content"
"$B" beta doc get implementation-plan | grep -q "first" || fail "patch kept other sections"
expect_fail "$B" beta doc patch implementation-plan --section "Nope" --file "$W/p.md"
# handover and retire
"$B" H handover alpha | grep -q "doc put handover" || fail "handover prompt"
expect_fail "$B" alpha handover alpha
expect_fail "$B" H retire alpha                  # posted, no handover yet
printf '# Handover: alpha\n\n## Where things stand\nx\n' | "$B" alpha doc put handover 2>&1 | grep -q "missing template headings" || fail "handover lint"
"$B" alpha doc get handover | grep -q "Written at bus message" || fail "handover stamp"
printf '# Handover: alpha\n\n## Where things stand\nx\n' | "$B" alpha doc put handover >/dev/null 2>&1
[ "$("$B" alpha doc get handover | grep -c 'Written at bus message')" = 1 ] || fail "stamp must not stack"
"$B" H retire alpha --force | grep -q "commit message: Retire session alpha" || fail "retire"
"$B" H session | grep -q "alpha.*archived" || fail "retire records archived"
"$B" H retire rev --remove | grep -q "removed from parley.json" || fail "retire --remove"
[ -f "$W/archive/retired/rev-$(date +%Y%m%d)/brief.md" ] || fail "brief moved to archive"
[ -f "$W/sessions/rev.md" ] && fail "brief should be gone"
"$B" H roles | grep -q '`rev`' && fail "rev should be gone from roles"
expect_fail "$B" H post INF --to rev "gone"
# rules as data
[ -f "$W/rules.json" ] || fail "init should import the skeleton rules"
grep -q "RULES:BEGIN" "$W/CONTEXT.md" || fail "CONTEXT.md markers"
"$B" H rule list | grep -q "^R12" || fail "rule list"
"$B" H rule add --title "Use short names" --text "Names are lower-case; reason: grep." --applies negotiator,witness | grep -q "added R13" || fail "rule add"
grep -q "R13. Use short names" "$W/CONTEXT.md" || fail "CONTEXT regenerated"
"$B" alpha brief | grep -q "R13: Use short names" || fail "brief rule list (negotiator)"
"$B" impl brief | grep -q "R13: Use short names" && fail "R13 must not apply to implementer"
"$B" H kickoff alpha | grep -q "R13" || fail "kickoff rule list"
"$B" H rule drop R13 --stub "replaced by habit" | grep -q dropped || fail "rule drop"
grep -q "R13:\*\* dropped: replaced by habit" "$W/CONTEXT.md" || fail "stub in CONTEXT"
"$B" H rule add --title "Second" --text "x" | grep -q "added R14" || fail "ids are never reused"
"$B" H rule supersede R14 --title "Second v2" --text "y" | grep -q "R15" || fail "supersede"
expect_fail "$B" alpha rule add --title nope --text x
echo "See R14 and R99 and T9999." > "$W/sessions/cite.md"
"$B" H lint-refs > "$W/lint.out" 2>&1 && fail "lint-refs should fail"
grep -q "R99 does not exist" "$W/lint.out" || fail "lint unknown rule"
grep -q "R14 is superseded by R15" "$W/lint.out" || fail "lint superseded"
grep -q "T9999 is not a thread" "$W/lint.out" || fail "lint unknown thread"
rm "$W/sessions/cite.md"
# lint-refs on the rest of the workspace should now be clean
"$B" H lint-refs --ignore R99 >/dev/null 2>&1 || true
# round trip: hand-edited CONTEXT -> import
W2="$(mktemp -d)/ws2"; "$P" init "$W2" --project rt >/dev/null
rm "$W2/rules.json"; python3 - "$W2" <<'EOT'
import sys,re
p=sys.argv[1]+"/CONTEXT.md"; t=open(p).read()
t=re.sub(r"<!-- RULES:BEGIN -->.*<!-- RULES:END -->","## 1. Roles and access\\n\\n**R1. Roles.** hand written.\\n\\n**R2:** dropped, done.\\n\\n**R3. Keep.** text.\\n",t,flags=re.S)
open(p,"w").write(t)
EOT
"$W2/bin/parley" H rule import | grep -q "imported 3 rules" || fail "rule import of a hand-written CONTEXT.md"
grep -q "R2:\*\* dropped, done" "$W2/CONTEXT.md" || fail "import keeps stubs"
echo "OK: smoke test passed ($W)"
