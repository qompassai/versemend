# CLAUDE.md — versemend

Read `AGENTS.md` first: it is the primary instruction file for this
repo. Do not assume another instruction file was auto-loaded. If
anything here conflicts with `AGENTS.md`, surface the conflict
instead of silently weakening the repo rules in `AGENTS.md`.

## Claude Code notes

- Skills discovery: `.claude/skills/` if present; the evidence pack
  lists no skills entries for this repo.
- Memory: repo memory, if present, lives under `.agents/memory/`.
- Verification: the README's status rests on gated proof transcripts
  (147 automated checks across the in-process, system-Lua, and
  LuaJIT-strand routes). Prefer the repo's own gate scripts at the
  root (for example `stage1-gates.sh`, `gate2.sh`) after reading
  them, rather than inventing a new check route.
- Lua written here follows the Tiger Style Lua the game teaches:
  contracts before code, bounded loops, errors as values.
