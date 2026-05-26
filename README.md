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

```sh
# Per-user (typical):
mkdir -p ~/.zsh/completions
cp completions/_vsearch ~/.zsh/completions/_vsearch
# Add to ~/.zshrc, before `compinit`:
#   fpath=(~/.zsh/completions $fpath)

# System-wide:
sudo cp completions/_vsearch /usr/local/share/zsh/site-functions/_vsearch
```

### fish

```sh
# Per-user:
cp completions/vsearch.fish ~/.config/fish/completions/vsearch.fish

# System-wide:
sudo cp completions/vsearch.fish /usr/share/fish/vendor_completions.d/
```

## What you get

- All 46 action commands suggested as top-level options
- Context-aware option suggestions: once a command is on the line,
  only the options that command accepts are offered (per the C++
  parser's `valid_options` table)
- Enum values completed where applicable (`--qmask`, `--dbmask`,
  `--strand`)
- Filename arguments filtered by extension where applicable
  (FASTA/FASTQ inputs, including `.gz`/`.bz2`; UDB; SFF)
- Hidden / deprecated options (e.g. `--fulldp`, `--pattern`,
  `--band`, ...) are accepted by the parser but never suggested

## Regenerating

```sh
make           # rebuild all three
make bash      # rebuild just bash
make check     # syntax-check each generated script
make clean
```

Requires Python 3 with `PyYAML`.

## Status

- [x] Spec drafted from `vsearch --help`
- [x] Undocumented options added from the C++ `long_options` table
- [x] `command_options` mapping populated from the C++ `valid_options`
      table (46 commands, 1700 entries)
- [x] bash generator
- [x] zsh generator
- [x] fish generator
