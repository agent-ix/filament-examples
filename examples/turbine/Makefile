# Runs this example alone: make check, make test, make trace.
include ../../config.mk

NODE ?= node
QUIRE_MODULES ?= $(HOME)/.ix/filament/modules

.PHONY: check staged test trace
check staged:
	@$(FSL_EXAMPLES) $@ .
# Runs the controller at 17, 18 and 19 RPM and checks each state with the rule.
test:
	$(NODE) --test tests/*.test.ts
# From the requirement to its rule (the `satisfies` edge) and to its test and code.
trace:
	quire --pretty extract spec/functional/FR-001-rotor-speed-limit.md --module $(QUIRE_MODULES)/spec-artifacts-iso
	quire trace --id FR-001 --prefix
