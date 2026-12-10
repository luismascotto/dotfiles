# Convenience wrappers. Stow flags live in .stowrc.
PACKAGES := $(shell grep -vE '^\s*(#|$$)' PACKAGES)

.PHONY: stow restow unstow dry

stow restow:
	./install.sh

unstow:
	stow -D $(PACKAGES)

dry:
	./install.sh --dry
