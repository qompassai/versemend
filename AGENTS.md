# AGENTS.md — versemend

## What this repo is

Versemend: a fantasy role-playing game where you mend a kingdom's
failing magic by writing real Lua. You are the Apprentice, a young
spellwright who takes commissions at the guildhall, one domain of
the language at a time; inscription repairs hand you a real program
with a seam in it to fix in the game's embedded Lua interpreter, and
each domain ends in a guild trial that must run under the real
interpreter and pass its full gate.

Built with Lua 5.5, Rust, and Neovim (README badges). Made with Rust
and vendored Lua 5.5 (via mlua), with a two-process LuaJIT strand.
Licence: Apache-2.0. Free on release.

## Curriculum and conventions the evidence states

- A fourteen-domain curriculum, from first values and control flow
  through tables, closures, metatables, coroutines, and on to the
  C API and embedding — each domain a region of the kingdom with its
  own master, commissions, and trial.
- What you learn is Tiger Style Lua: contracts stated before code,
  every loop bounded by a named constant, errors returned as values
  and never swallowed.
- Real programs, really run: repairs and trials execute in an
  embedded Lua 5.5 interpreter (with a LuaJIT strand in the endgame
  wing), gated by the programs' own test suites — half validation,
  half adversarial.
- Deterministic by design: runs are proven, checksummed, and
  replayable, the same way on the desktop host and the Android
  build.

## Status

In development. The first two domains are built and fully gated —
147 automated checks, zero failures, with identical proof
transcripts across the in-process, system-Lua, and LuaJIT-strand
routes — and the remaining domains are being built one at a time,
in curriculum order. This repo carries the Rust host, the Android
packaging, and the game itself.

## Layout and entry points (evidence: repo root listing)

- `host/`, `jitrunner/`, `tris/` — directories at the root, alongside
  the game and packaging.
- Root scripts named in the listing: `android-build.sh`,
  `rebuild-apk.sh`, `ime-rebuild.sh`, `drive-a.sh`, `drive-e.sh`,
  `drive-full.sh`, `gate2.sh`, `gui-smoke.sh`, `stage1-gates.sh`.
  The evidence pack does not describe each script's contract, so
  read a script before running it; do not assume its purpose from
  its name alone beyond what its name and this listing show.
- `flake.nix` provides a reproducible dev environment (fleet pin);
  its dev shell's native build inputs are listed as `git` only.

The evidence pack shows no root `Cargo.toml`, `package.json`, or
Makefile/justfile, so no cargo/package build command is stated here.

## Agent memory and skills

- Repo memory, if present, lives under `.agents/memory/`; check it
  before starting.
- Skills slots, if present, are `.claude/skills/` for Claude Code;
  the evidence pack lists no skills entries for this repo.
