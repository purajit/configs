PANDOC ?= pandoc
PANDOC_DEFAULTS ?= pdf

MARKDOWN := $(wildcard *.md)
PDFS := $(MARKDOWN:.md=.pdf)
DEFAULTS_FILE := $(wildcard $(PANDOC_DEFAULTS))

.PHONY: all
all: $(PDFS)

%.pdf: %.md $(DEFAULTS_FILE)
	$(PANDOC) -d "$(PANDOC_DEFAULTS)" "$<" -o "$@"
