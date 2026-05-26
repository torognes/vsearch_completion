# vsearch shell completion

Shell completion scripts for [vsearch](https://github.com/torognes/vsearch).
The bash, zsh and fish scripts are generated from a single YAML spec.

## Layout

```
spec/vsearch.yaml          Canonical option spec (source of truth)
generators/                Python generators (one per shell)
completions/               Generated completion scripts
Makefile                   `make` regenerates everything
```

## Status

Work in progress.

- [x] Spec drafted from `vsearch --help`
- [ ] `command_options` mapping populated from C++ source
- [ ] bash generator
- [ ] zsh generator
- [ ] fish generator

## Regenerating

```sh
make
```
