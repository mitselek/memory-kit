#!/bin/sh
# Tests for lint/hooks/pre-commit: a throwaway git home with the kit linked in at memory-kit/.
# Prints one line per case; exits 1 if any case fails.
set -u
LINT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
KIT=$(dirname "$LINT")
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
pass=0; fail=0
ok()  { pass=$((pass+1)); }
bad() { fail=$((fail+1)); echo "HOOK FAIL  $1"; }

home=$T/home
mkdir -p "$home"
cp -R "$KIT/fixtures/valid/minimal/memory" "$home/memory"
ln -s "$KIT" "$home/memory-kit"
git -C "$home" init -q
git -C "$home" config user.email t@t
git -C "$home" config user.name t
git -C "$home" config core.hooksPath memory-kit/lint/hooks
commit() { git -C "$home" add -A && git -C "$home" commit -q -m "$1" >"$T/out" 2>&1; }

# 1. a clean memory tree commits
commit "clean" && ok || bad "a clean memory tree was refused"

# 2. a failing memory tree is refused when the commit touches memory/, and says why
cp "$KIT/fixtures/invalid/record-over-char-cap/memory/scratchpad.yaml" "$home/memory/scratchpad.yaml"
if commit "bad"; then bad "a failing memory tree was let through"; else
  grep -q 'FAIL' "$T/out" && grep -q 'commit refused' "$T/out" && ok || bad "refusal without the FAIL line"
fi

# 3. a commit outside memory/ goes through while the tree fails (the hook is scoped)
git -C "$home" reset -q
echo x > "$home/notes.txt"
git -C "$home" add notes.txt
git -C "$home" commit -q -m "notes" >"$T/out" 2>&1 && ok || bad "a commit outside memory/ was refused"

# 4. a path that only contains the memory dir name is not in scope
mkdir -p "$home/docs/memory"; echo y > "$home/docs/memory/a.txt"
git -C "$home" add docs
git -C "$home" commit -q -m "docs" >"$T/out" 2>&1 && ok || bad "docs/memory/ was taken for the memory dir"

# 5. gauge mode lets a failing tree through
printf 'mode: gauge\n' > "$home/memory-kit.conf"
commit "gauge" && ok || bad "gauge mode refused a failing tree"

# 6. memory_dir from the conf is honoured
rm "$home/memory-kit.conf"; git -C "$home" add -A; git -C "$home" commit -q --no-verify -m tidy
git -C "$home" mv memory mem >/dev/null
git -C "$home" commit -q --no-verify -m move
printf 'memory_dir: mem\nmode: gate\n' > "$home/memory-kit.conf"
git -C "$home" add memory-kit.conf; git -C "$home" commit -q --no-verify -m conf
echo "# touch" >> "$home/mem/scratchpad.yaml"
if commit "mem"; then bad "memory_dir: mem was ignored"; else ok; fi

echo "pre-commit hook: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
