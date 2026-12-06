# History rewrite of 2026-12-06

On 6 December 2026 the kit's history was rewritten once to remove AI-tool attribution lines
from commit and tag messages. Nothing else changed.

## What changed

- 116 commit messages lost a `Claude-Session: https://claude.ai/code/session_...` trailer, and
  9 annotated tag messages lost the same line. No `Co-Authored-By` lines were present.
- Because a commit's hash covers its message, **every commit from the first changed one onward
  has a new hash.** `history-map.txt` lists old -> new for all 140 commits, with the tags on each.

## What did not change

- Every file tree is byte-identical: each old commit and its new twin have the same tree hash.
- Authors, committers and both dates are the same on every commit; taggers and tag dates too.
- All 47 tags point at the twin of the commit they pointed at before; each `verified/vX` still
  equals `vX`. Branches: `main` and `fr/compaction-docs`.
- Issues, their comments and the repository URL on Codeberg are the same.

## If you have a clone

- **A home that vendors the kit with `git subtree --squash`** needs nothing: the next pull works
  (rehearsed). Its old `git-subtree-split:` hashes no longer exist upstream; the map resolves them.
- **A plain clone** should take the new history and drop the old:
  `git fetch origin --tags --force` then `git reset --hard origin/main` (local work first saved
  elsewhere). Do not push old history back.

## Old hashes in text

Issues, the CHANGELOG and homes' own logs cite old hashes. They stay as written; look them up in
`history-map.txt` (the first 12 characters are enough). Old commits may stay reachable by exact
hash on the forge for a while, but no branch or tag leads to them.
