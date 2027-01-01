# Short names for the Python commands, which also work without Make.
ifeq ($(OS),Windows_NT)
PYTHON ?= python
else
PYTHON ?= python3
endif

.PHONY: all setup extract check test

# Build build/obiwan.gbc.
all: | build/content
	$(PYTHON) tools/build.py

# Download RGBDS and verify its checksum, needed once.
setup:
	$(PYTHON) tools/setup.py

# Build again and compare with the original, item by item.
check: | build/content
	$(PYTHON) tools/check.py

# Test the check itself, move code and data to new places, look for game data in Git.
test: | build/content
	$(PYTHON) tools/check.py --controls
	$(PYTHON) tests/shift.py --static
	$(PYTHON) tests/private.py

# Runs by itself only the first time, because it overwrites game data that you edited in build/.
build/content:
	$(PYTHON) tools/extract.py

extract:
	$(PYTHON) tools/extract.py
