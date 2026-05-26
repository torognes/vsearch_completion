# vsearch shell completion

Shell completion scripts for [vsearch](https://github.com/torognes/vsearch).
The bash, zsh and fish scripts are generated from a single YAML spec, so
adding or changing an option is a one-place change.

## Layout

```
spec/vsearch.yaml          Canonical option spec (source of truth)
generators/                Python generators (one per shell)
  spec.py                  Spec loader / intermediate model
  gen_bash.py              -> completions/vsearch.bash
  gen_zsh.py               -> completions/_vsearch
  gen_fish.py              -> completions/vsearch.fish
completions/               Generated completion scripts (checked in)
Makefile                   `make` regenerates everything
```

## Installing

### bash

```sh
# Per-user:
cp completions/vsearch.bash ~/.local/share/bash-completion/completions/vsearch
# or:
echo 'source /path/to/completions/vsearch.bash' >> ~/.bashrc

# System-wide:
sudo cp completions/vsearch.bash /etc/bash_completion.d/
```

The script uses `_filedir` from the `bash-completion` package when
available and falls back to a `compgen`-based implementation otherwise.

### zsh

zsh discovers completion functions by name: a file called `_vsearch`
placed in any directory listed in zsh's `$fpath` array is picked up
automatically by `compinit`.

**Option A — per-user, in your home directory** (recommended):

1. Copy the file into a directory you control:
   ```sh
   mkdir -p ~/.zsh/completions
   cp completions/_vsearch ~/.zsh/completions/_vsearch
   ```

2. Add the following to `~/.zshrc`. **The `fpath=` line must come
   before `compinit`** — `compinit` scans `$fpath` at the moment it
   runs, not later:
   ```zsh
   fpath=(~/.zsh/completions $fpath)
   autoload -U compinit
   compinit
   ```
   - `fpath=(~/.zsh/completions $fpath)` prepends your directory to
     the existing search path (no leading `$` on the left-hand side
     — that's variable assignment, not expansion).
   - `autoload -U compinit` makes the `compinit` function available
     without executing it. `-U` suppresses alias expansion inside it,
     which is the convention for completion-system functions.
   - `compinit` walks `$fpath`, picks up every file starting with
     `_`, registers it as a completion, and caches the result in
     `~/.zcompdump` for fast subsequent startups.

3. Reload zsh:
   ```sh
   exec zsh
   ```
   `vsearch <TAB>` should now complete.

**Option B — system-wide:**

```sh
sudo cp completions/_vsearch /usr/local/share/zsh/site-functions/_vsearch
```

That directory is already in zsh's default `$fpath` on most systems, so
no `~/.zshrc` change is needed — just start a new shell.

**Troubleshooting:**

- *Completion doesn't appear after install.* The `~/.zcompdump` cache
  may be stale. Delete it and reload:
  ```sh
  rm -f ~/.zcompdump*
  exec zsh
  ```
- *Verify zsh found the file:*
  ```sh
  echo $fpath | tr ' ' '\n' | grep -F "$HOME/.zsh/completions"
  which _vsearch     # should report "_vsearch: function autoloaded from ..."
  ```
- *`compinit` warns about "insecure directories".* Either fix the
  permissions zsh complained about, or, for a quick start, run
  `compinit -u` (skips the security check) — but the safer fix is to
  `chmod 755` and `chown` your completion dir to your user.

### fish

```sh
# Per-user:
cp completions/vsearch.fish ~/.config/fish/completions/vsearch.fish

# System-wide:
sudo cp completions/vsearch.fish /usr/share/fish/vendor_completions.d/
```

## What you get

- All 48 commands (46 action commands + `--help` / `--version`)
  suggested as top-level completions
- Context-aware option suggestions: once a command is on the line,
  only the options that command accepts are offered (per the C++
  parser's `valid_options` table)
- Enum values completed where applicable (`--qmask`, `--dbmask`,
  `--strand`)
- Filename arguments filtered by extension where applicable
  (FASTA / FASTQ inputs, including `.gz` / `.bz2`; UDB; SFF)
- Hidden / deprecated options (e.g. `--fulldp`, `--pattern`,
  `--band`, ...) are accepted by the parser but never suggested

## Regenerating

```sh
make           # rebuild all three
make bash      # rebuild just bash (or zsh / fish)
make check     # syntax-check each generated script with its shell
make clean
```

Requires Python 3 with `PyYAML`.

See `CLAUDE.md` for the workflow when modifying the spec or generators.

## Status

- [x] Spec drafted from `vsearch --help`
- [x] Undocumented options added from the C++ `long_options` table
- [x] `command_options` mapping populated from the C++ `valid_options`
      table (48 commands, 1706 entries)
- [x] bash generator (verified interactively)
- [x] zsh generator (verified interactively)
- [x] fish generator (verified via `complete -C`; interactive
      verification on a real install pending)
