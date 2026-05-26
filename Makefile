SPEC := spec/vsearch.yaml
GEN  := generators

PY ?= python3

# Run generators from inside the generators/ directory so that `import spec`
# resolves locally without needing a package layout.
GEN_CMD = cd $(GEN) && $(PY)

OUTPUTS := completions/vsearch.bash completions/_vsearch completions/vsearch.fish

.PHONY: all bash zsh fish check clean
all: $(OUTPUTS)

bash: completions/vsearch.bash
zsh:  completions/_vsearch
fish: completions/vsearch.fish

completions/vsearch.bash: $(SPEC) $(GEN)/gen_bash.py $(GEN)/spec.py
	$(GEN_CMD) gen_bash.py > ../$@.tmp && mv ../$@.tmp ../$@

completions/_vsearch: $(SPEC) $(GEN)/gen_zsh.py $(GEN)/spec.py
	$(GEN_CMD) gen_zsh.py > ../$@.tmp && mv ../$@.tmp ../$@

completions/vsearch.fish: $(SPEC) $(GEN)/gen_fish.py $(GEN)/spec.py
	$(GEN_CMD) gen_fish.py > ../$@.tmp && mv ../$@.tmp ../$@

# Syntax-check the generated scripts. Skips silently when a shell is not
# available.
check: $(OUTPUTS)
	@which bash >/dev/null && bash -n completions/vsearch.bash && echo "bash: ok" || true
	@which zsh  >/dev/null && zsh  -n completions/_vsearch    && echo "zsh:  ok" || true
	@which fish >/dev/null && fish -n completions/vsearch.fish && echo "fish: ok" || true

clean:
	rm -f $(OUTPUTS)
