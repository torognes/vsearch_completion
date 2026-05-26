# vsearch shell completion

Shell completion scripts for [vsearch](https://github.com/torognes/vsearch).
The bash, zsh and fish scripts are generated from a single YAML spec, so
adding or changing an option is a one-place change.

## Layout

```
spec/vsearch.yaml          Canonical option spec (source of truth)
generators/                Python generators (one per shell)
completions/               Generated completion scripts
Makefile                   `make` regenerates everything
```

## Spec

`spec/vsearch.yaml` is the single source of truth. It contains:

- **`enums`** — reusable value lists (`mask_method`, `strand`)
- **`file_types`** — extension filters for input filename arguments
  (`fasta`, `fastq`, `fastx`, `fasta_or_udb`, `sff`, `udb`); compressed
  forms (`.gz`, `.bz2`) are included where the underlying format supports
  them
- **`commands`** — the 46 action flags that select what vsearch does
  (e.g. `--cluster_fast`, `--usearch_global`, `--sintax`)
- **`options`** — every option declared once, with its argument type
  (`flag`, `int`, `real`, `string`, `file`, `outfile`, `enum`,
  `int_list`, `real_list`); options marked `hidden: true` are accepted
  by vsearch but should not be suggested by completion
- **`command_options`** — exhaustive mapping of each command to the
  options vsearch accepts alongside it, derived from the C++ parser
  source

Completion is context-aware: once a command flag is on the line, only
the options valid for that command are suggested.

## Status

Work in progress.

- [x] Spec drafted from `vsearch --help`
- [x] Undocumented options added from the C++ `long_options` table
- [x] `command_options` mapping populated from the C++ `valid_options`
      table (46 commands, 1700 entries)
- [ ] bash generator
- [ ] zsh generator
- [ ] fish generator

## Regenerating

```sh
make
```
