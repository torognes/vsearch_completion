# CLAUDE.md

Guidance for Claude Code working in this repository.

## What this repo is

Shell completion scripts for [vsearch](https://github.com/torognes/vsearch),
generated from a single YAML spec. The spec is the source of truth; the
per-shell scripts in `completions/` are build products.

## Architecture

```
spec/vsearch.yaml          Single source of truth — every option declared once
generators/
  spec.py                  Typed loader (Spec, Option, Arg dataclasses)
  gen_bash.py              Emits completions/vsearch.bash to stdout
  gen_zsh.py               Emits completions/_vsearch to stdout
  gen_fish.py              Emits completions/vsearch.fish to stdout
completions/               Generated; checked in
Makefile                   `make`, `make {bash,zsh,fish}`, `make check`, `make clean`
```

The spec contains:
- `enums` — reusable value sets (`mask_method`, `strand`)
- `file_types` — extension filters for input filenames (compressed
  `.gz` / `.bz2` included where the underlying format supports them)
- `commands` — every option vsearch treats as an action (currently 48,
  including `--help` and `--version` which the C++ source treats as
  commands too)
- `options` — every option declared once with arg type, `command:`
  flag, `hidden:` flag, and description
- `command_options` — exhaustive mapping `command → [accepted options]`,
  derived from the C++ `valid_options` table

## Build & test

```sh
make           # regenerate all three completion files
make check     # syntax-check each generated file with its shell
```

`make check` skips a shell silently if it isn't installed.

There is no automated end-to-end test suite. Functional verification
goes through the actual shells:

```sh
# bash — source and drive _vsearch via COMP_WORDS / COMP_CWORD
bash -c 'source completions/vsearch.bash
  COMP_WORDS=(vsearch --cluster_fast q.fa --i); COMP_CWORD=3
  _vsearch; printf "%s\n" "${COMPREPLY[@]}"'

# fish — use the built-in `complete -C` driver
fish -c 'source completions/vsearch.fish
  complete -C "vsearch --cluster_fast q.fa --i"'

# zsh — _arguments only runs inside the real completion system; the
# best we can do non-interactively is `zsh -n` (already part of `make check`).
```

## Conventions

### When adding or changing an option

1. **Edit `spec/vsearch.yaml`, never the generated files in `completions/`.**
2. If the option is a new action flag, add it to `commands:` as well as
   `options:` (with `command: true`).
3. Add the option to every relevant entry in `command_options:`. The
   mapping is exhaustive — if `--threads` is valid for a command, list
   it explicitly; nothing is added implicitly. (Compare with the C++
   `valid_options` table when in doubt.)
4. Run `make && make check`.
5. Functionally verify in at least bash and fish using the recipes
   above. `zsh -n` is the best you can do for zsh without an interactive
   session.

### `hidden: true`

vsearch accepts a handful of options that completion should not surface
(deprecated, ignored, or experimental). These get `hidden: true` in
`options:`. They still appear in `command_options` wherever the parser
accepts them — generators filter them out when emitting suggestions
but recognise them as valid for "is this option allowed here?" checks.

Current hidden set: `--fulldp`, `--cons_truncate`, `--slots`,
`--pattern`, `--band`, `--hspw`, `--minhsp`, `--xdrop_nw`.

### File-type filters

Input `FILENAME` arguments set `arg.ftype` to a key in `file_types:`
to filter by extension. Output filenames use `type: outfile` and never
filter (the user is choosing a new path). Input files with no useful
extension convention (e.g. `--labels`, `--label_words`) use
`type: file` with no `ftype` — completion accepts any file.

`.faa` is intentionally excluded from the FASTA extensions because
vsearch is nucleotide-only.

### Sourcing the C++

The spec was bootstrapped from two C++ sources:
- `long_options` (the `getopt_long` table) — defines every option name
  and whether it takes a value
- `valid_options` — defines which options are valid for which command

If vsearch adds or renames options, the maintainer typically pastes
the relevant excerpt and we re-derive the spec entries from there.

## Generator design notes

### bash (`gen_bash.py`)

Single `_vsearch` function:
1. Scan `${COMP_WORDS[@]}` for a command flag → `$cmd`
2. `case "$prev"` matches the previous token: enum options yield
   `compgen -W`, file/outfile options call `_vsearch_filedir`, numeric
   / string / list options return without suggestions, then `return`
3. Otherwise, `case "$cmd"` selects the per-command option list and
   `compgen -W "$opts" -- "$cur"` produces the suggestions

`_vsearch_filedir` uses `_filedir` from bash-completion when available
and falls back to a `compgen`-based implementation otherwise.

A bare `<Tab>` (empty `$cur`) suggests options too — we deliberately
diverged from the older bash convention of "only suggest options when
the user has typed a dash" because zsh and fish both show options on
bare Tab.

### zsh (`gen_zsh.py`)

`_arguments`-based dispatcher. One branch per command builds an
`_arguments -s ...` call with native zsh value descriptors:
- enums → `:label:(val1 val2)`
- input files → `:file:_files -g 'glob'`
- output files → `:file:_files`
- numeric / string / list → `:label:` (label only, no completion)

Two-pass escaping: `arg_desc()` escapes characters with meaning inside
the `[...]` description bracket (`[`, `]`, `:`, `\`); `sh_squote()`
then wraps the whole spec in single quotes, escaping inner single
quotes via the standard `'\''` pattern. Don't combine the two — the
description and the action are concatenated first, then shell-quoted.

### fish (`gen_fish.py`)

Declarative — one `complete -c vsearch ...` directive per
(condition, option) pair. Three small helper functions discover which
command (if any) is on the line:
- `__vsearch_current_command` walks `(commandline -opc)` looking for
  any of the 48 command flags
- `__vsearch_no_command` returns true when there's no command yet
- `__vsearch_command_is <cmd>` returns true when that exact command
  is on the line

Per-option flags:
- flag → `-f` (no value, no file completion)
- enum → `-x -a 'v1 v2 v3'`
- input file with ftype → `-rfa '(__fish_complete_suffix .ext1 .ext2 ...)'`
- input file no ftype → `-r` (default file completion)
- output file → `-rF` (force file completion)
- numeric / string / list → `-x` (require non-file arg, no suggestions)

## Git workflow

Branch: `claude/sharp-goldberg-96wmP`. PR #1 tracks the initial work.
Commit messages describe both what changed and why; don't include
session/branding text.
