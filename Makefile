# Runs every example. The driver binary comes from FSL and the runner from FSL_EXAMPLES (config.mk).
include config.mk

NODE ?= node
RUN = $(FSL_EXAMPLES)

.PHONY: tutorial-test tutorial-first-rule-test tutorial-write-model-test tutorial-business-rules-test tutorial-values-and-types-test tutorial-values-and-types-drift tutorial-battery-test tutorial-maintenance-test tutorial-fulfillment-test tutorial-process-steps-test tutorial-trace-evidence-test tutorial-check-a-design-test tutorial-check-a-rollout-plan-test
.PHONY: tutorial-control-loop-timing-test tutorial-control-loop-timing-drift
.PHONY: tutorial-choreographies-test tutorial-events-test tutorial-refinement-test tutorial-probability-test
tutorial-test: tutorial-first-rule-test tutorial-write-model-test tutorial-business-rules-test tutorial-values-and-types-test tutorial-interlocks-test tutorial-pump-and-valve-test tutorial-process-steps-test tutorial-trace-evidence-test tutorial-check-a-design-test tutorial-check-a-rollout-plan-test tutorial-control-loop-timing-test tutorial-battery-test tutorial-maintenance-test tutorial-fulfillment-test tutorial-choreographies-test tutorial-events-test tutorial-refinement-test tutorial-probability-test
tutorial-first-rule-test:
	$(NODE) tools/steps.mjs run tutorials/first-rule/steps.md --host --copy examples/shop
tutorial-write-model-test:
	$(NODE) tools/steps.mjs run tutorials/write-a-model/steps.md --host --copy .
tutorial-business-rules-test:
	$(NODE) tools/steps.mjs run tutorials/business-rules/steps.md --host --copy examples/shop
tutorial-values-and-types-test: tutorial-values-and-types-drift
	$(NODE) tools/steps.mjs run tutorials/values-and-types/steps.md --host --copy examples/shop --expected tutorials/values-and-types/expected
tutorial-values-and-types-drift:
	@$(RUN) check examples/shop --case shop/price-money-correct --case shop/price-money-wrong-total --case shop/price-money-inexact
tutorial-battery-test:
	$(NODE) tools/steps.mjs run tutorials/battery/steps.md --host --copy examples/site-battery
tutorial-maintenance-test:
	$(NODE) tools/steps.mjs run tutorials/maintenance/steps.md --host --copy examples/production-schedule
tutorial-fulfillment-test:
	$(NODE) tools/steps.mjs run tutorials/fulfillment/steps.md --host --copy examples/cold-chain-fulfillment
tutorial-process-steps-test:
	$(NODE) tools/steps.mjs run tutorials/process-steps/steps.md --host --copy examples/parts-saga --expected tutorials/process-steps/expected
tutorial-trace-evidence-test:
	$(NODE) tools/steps.mjs run tutorials/trace-evidence/steps.md --host --copy examples/rover --expected tutorials/trace-evidence/expected
tutorial-check-a-design-test:
	$(NODE) tools/steps.mjs run tutorials/check-a-design/steps.md --host --copy examples/architecture --expected tutorials/check-a-design/expected
tutorial-check-a-rollout-plan-test:
	$(NODE) tools/steps.mjs run tutorials/check-a-rollout-plan/steps.md --host --copy examples/architecture --expected tutorials/check-a-rollout-plan/expected

.PHONY: tutorial-interlocks-test tutorial-pump-and-valve-test tutorial-interlocks-drift tutorial-pump-and-valve-drift
tutorial-interlocks-test: tutorial-interlocks-drift
	$(NODE) tools/steps.mjs run tutorials/interlocks/steps.md --host --copy examples/cell
tutorial-pump-and-valve-test: tutorial-pump-and-valve-drift
	$(NODE) tools/steps.mjs run tutorials/pump-and-valve/steps.md --host --copy examples/plant
tutorial-interlocks-drift:
	@$(RUN) check examples/cell --case cell/arm-interlock --case cell/arm-interlock-faulty
tutorial-pump-and-valve-drift:
	@$(RUN) check examples/plant --case plant/pump-open-valve --case plant/pump-closed-valve --case plant/level-below-limit --case plant/level-at-limit --case plant/close-guarded --case plant/close-unguarded

tutorial-control-loop-timing-test: tutorial-control-loop-timing-drift
	$(NODE) tools/steps.mjs run tutorials/control-loop-timing/steps.md --host --copy examples/rover
tutorial-choreographies-test:
	$(RUN) check examples/parts-saga --case 'parts-saga/protocol-compiles'
	$(RUN) staged examples/parts-saga
tutorial-events-test:
	$(RUN) check examples/parts-saga --case 'parts-saga/channels-loss-head' --case 'parts-saga/events-invoice-*'
	$(RUN) staged examples/parts-saga
tutorial-refinement-test:
	$(RUN) check examples/shop --case 'shop/staged-client-charges-once' --case 'shop/refinement-charge-twice'
tutorial-probability-test:
	$(RUN) check examples/architecture --case 'architecture/availability-holds' --case 'architecture/staged-availability-missed'

tutorial-control-loop-timing-drift:
	@$(RUN) check examples/rover --case rover/safe-stop-ms-in-time --case rover/safe-stop-ms-late --case rover/safe-stop-ms-monitor-in-time --case rover/safe-stop-ms-monitor-late --case rover/staged-control-loop-schedulable --case rover/control-loop-overloaded

.PHONY: turbine-test
turbine-test:
	@$(MAKE) -C examples/turbine test

.PHONY: check staged record promote readme index models test runner-test install-test install-test-host assurance-test assurance-record go-assurance-test go-assurance-record quire-test quire-record tl-examples-test tl-examples-record quire-library-test quire-library-record quire-library-python-test quire-library-python-record foundations-examples-test foundations-examples-record contracts-examples-test contracts-examples-record
check:
	@$(RUN) check
staged:
	@$(RUN) staged
record:
	@$(RUN) record
promote:
	@$(if $(CASE),,$(error CASE is required, for example: make promote CASE=rover/vote-two-of-three))
	@$(RUN) promote "$(CASE)" $(if $(VERDICT),--verdict "$(VERDICT)")

# Rewrite the recorded-output regions of the READMEs and index.json from the manifests
# and expected/. make check fails when either is stale.
readme index:
	@$(RUN) $@

# Regenerate the Semantic IR models from tools/models (interim, see tools/README.md).
models:
	$(NODE) tools/model.mjs tools/models/battery.mjs examples/site-battery/model/battery.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/production.mjs examples/production-schedule/model/production.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/fulfillment.mjs examples/cold-chain-fulfillment/model/fulfillment.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/robot-routes.mjs examples/robot-routes/model/fleet.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/cloud-bills.mjs examples/cloud-bills/model/cloud.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/shop.mjs examples/shop/model/shop.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/architecture.mjs examples/architecture/model/architecture.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/parts.mjs examples/parts-saga/model/parts-saga.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/cell.mjs examples/cell/model/cell.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/turbine.mjs examples/turbine/model/turbine.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/cell-interlock.mjs examples/cell/model/cell-interlock.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/plant.mjs examples/plant/model/plant.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/plant-line.mjs examples/plant/model/plant-line.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/rover.mjs examples/rover/model/rover.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/rover-spec.mjs examples/rover/model/rover-spec.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/rover-deadline.mjs examples/rover/model/rover-deadline.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/lock.mjs examples/lock/model/lock.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/two-locks.mjs examples/lock/model/two-locks.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/tank.mjs examples/engines/model/tank.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/coin.mjs examples/engines/model/coin.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/rover-deadline.mjs examples/engines/model/rover-deadline.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/library.mjs examples/library/model/library.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/tank.mjs examples/run-inputs/model/tank.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/payment-spec.mjs examples/shop/model/payment-spec.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/payment-client.mjs examples/shop/model/payment-client.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/shop-outcomes.mjs examples/shop/model/shop-outcomes.semantic-ir.json
	$(NODE) tools/model.mjs tools/models/dial.mjs examples/claims/model/dial.semantic-ir.json

# Tests of the example runner in tools/fsl-examples. They use a stand-in driver and need cargo, not an FSL binary.
runner-test:
	cargo test --locked --manifest-path tools/fsl-examples/Cargo.toml

# Unit tests for the Node tools (steps, licences, identifier rewrite), the Quoin first-spec check (skipped
# when quoin and quire are not installed) and the example projects that run their steps: the temporal logic
# and the Quire library tests build Rust programs from git and need cargo, npm and network access, and skip
# themselves when cargo or npm is missing.
test:
	$(NODE) --test tools/*.test.mjs quoin-first-spec/*.test.mjs quire-first-document/*.test.mjs verification/tl-examples/*.test.mjs verification/foundations-examples/*.test.mjs verification/contracts-examples/*.test.mjs quire-library/*.test.mjs quire-library/python/*.test.mjs

# Run the documented install steps on a bare ubuntu:26.04 container (needs Docker).
# INSTALL_DRIVER=release (default) downloads the driver release; source builds it.
# INSTALL_SHELL=zsh runs the steps in zsh, the macOS default shell.
INSTALL_DRIVER ?= release
INSTALL_SHELL ?= bash
INSTALL_SKIP_release = driver-source,check-source
INSTALL_SKIP_source = driver-target,driver-download,driver-verify,driver-install,check-release
install-test:
	INSTALL_DRIVER=$(INSTALL_DRIVER) $(NODE) tools/steps.mjs run install-test/steps.md --image ubuntu:26.04 --shell $(INSTALL_SHELL) --skip $(INSTALL_SKIP_$(INSTALL_DRIVER))

# Run the release steps on this machine, in zsh (for a macOS runner, which has
# git, make and Rust already). It installs the driver under $HOME.
install-test-host:
	INSTALL_DRIVER=release $(NODE) tools/steps.mjs run install-test/steps.md --host --shell zsh --skip prerequisites,build-tools,rust,$(INSTALL_SKIP_release)

# Run the Assurance steps (assurance/steps.md) on this machine against a fresh
# copy of assurance/project and compare each step's output with
# assurance/expected. Needs Node.js 22.18 or later, npm and git, and network
# access to npmjs.org and github.com. HOME is a new temporary folder and npm
# installs into it, so the tools and spec modules never touch your own. The
# folder is removed when the run ends.
ASSURANCE_ENV = assurance_home="$$(mktemp -d)" && trap 'rm -rf "$$assurance_home"' EXIT && export HOME="$$assurance_home" && export npm_config_prefix="$$HOME/npm" && export PATH="$$HOME/npm/bin:$$PATH" &&
ASSURANCE_RUN = $(NODE) tools/steps.mjs run assurance/steps.md --host --copy assurance/project --expected assurance/expected
assurance-test:
	$(ASSURANCE_ENV) $(ASSURANCE_RUN)

# Record the outputs of the Assurance steps again.
assurance-record:
	$(ASSURANCE_ENV) $(ASSURANCE_RUN) --record

# Run the Go version of the Assurance steps (assurance/go-steps.md) against a fresh copy of
# assurance/go-project and compare with assurance/go-expected. Also needs Go 1.25 or later. The Go
# module cache is in the temporary HOME, writable so that it can be removed.
GO_ASSURANCE_RUN = $(NODE) tools/steps.mjs run assurance/go-steps.md --host --copy assurance/go-project --expected assurance/go-expected
go-assurance-test:
	$(ASSURANCE_ENV) export GOFLAGS=-modcacherw && $(GO_ASSURANCE_RUN)

# Record the outputs of the Go steps again.
go-assurance-record:
	$(ASSURANCE_ENV) export GOFLAGS=-modcacherw && $(GO_ASSURANCE_RUN) --record

# Run the Quire steps (quire-first-document/steps.md) on this machine against a fresh copy of
# quire-first-document/project and compare each step's output with quire-first-document/expected.
# Needs Node.js 22.18 or later, npm and git, and network access to npmjs.org and github.com. HOME is a
# new temporary folder and npm installs into it, so the tools and spec modules never touch your own.
QUIRE_ENV = quire_home="$$(mktemp -d)" && trap 'rm -rf "$$quire_home"' EXIT && export HOME="$$quire_home" && export npm_config_prefix="$$HOME/npm" && export PATH="$$HOME/npm/bin:$$PATH" &&
QUIRE_RUN = $(NODE) tools/steps.mjs run quire-first-document/steps.md --host --skip get-project --copy quire-first-document/project --expected quire-first-document/expected
quire-test:
	$(QUIRE_ENV) $(QUIRE_RUN)

# Record the outputs of the Quire steps again.
quire-record:
	$(QUIRE_ENV) $(QUIRE_RUN) --record

# Run the Rust programs of the temporal logic pages (verification/tl-examples/steps.md) in a
# fresh copy of verification/tl-examples/project and compare each step's output with
# verification/tl-examples/expected. Needs cargo and network access to github.com and crates.io;
# it prints a message and succeeds when cargo is not installed.
TL_EXAMPLES_RUN = $(NODE) tools/steps.mjs run verification/tl-examples/steps.md --host --copy verification/tl-examples/project --expected verification/tl-examples/expected
tl-examples-test:
	@if command -v cargo >/dev/null 2>&1; then $(TL_EXAMPLES_RUN); else echo "tl-examples-test skipped: cargo is not installed"; fi

# Record the outputs of the temporal logic steps again.
tl-examples-record:
	$(TL_EXAMPLES_RUN) --record

# Run the Rust and WebAssembly programs of the Quire library pages (quire-library/steps.md) in a fresh copy of
# quire-library/project and compare each step's output with quire-library/expected. Needs cargo, Node.js and npm,
# and network access to github.com, crates.io and npmjs.org. The build output goes to a temporary folder that is
# removed when the run ends. It prints a message and succeeds when cargo is not installed.
QUIRE_LIBRARY_ENV = quire_library_target="$$(mktemp -d)" && trap 'rm -rf "$$quire_library_target"' EXIT && export CARGO_TARGET_DIR="$$quire_library_target" &&
QUIRE_LIBRARY_RUN = $(NODE) tools/steps.mjs run quire-library/steps.md --host --skip get-project --copy quire-library/project --expected quire-library/expected
quire-library-test:
	@if command -v cargo >/dev/null 2>&1; then $(QUIRE_LIBRARY_ENV) $(QUIRE_LIBRARY_RUN); else echo "quire-library-test skipped: cargo is not installed"; fi

# Record the outputs of the library steps again.
quire-library-record:
	$(QUIRE_LIBRARY_ENV) $(QUIRE_LIBRARY_RUN) --record

# Build the quire wheel from the v0.60.0 tag of quire-rs and run the Python program of the Python page
# (quire-library/python/steps.md). Needs Python 3.9 or later, Rust, git and network access to github.com,
# crates.io and pypi.org, and takes a few minutes. The build output goes to a temporary folder that is removed
# when the run ends.
QUIRE_LIBRARY_PYTHON_RUN = $(NODE) tools/steps.mjs run quire-library/python/steps.md --host --skip get-project --copy quire-library --expected quire-library/python/expected
quire-library-python-test:
	$(QUIRE_LIBRARY_ENV) $(QUIRE_LIBRARY_PYTHON_RUN)

# Record the output of the Python step again.
quire-library-python-record:
	$(QUIRE_LIBRARY_ENV) $(QUIRE_LIBRARY_PYTHON_RUN) --record

# Run the Rust programs of the foundation libraries pages (verification/foundations-examples/steps.md)
# in a fresh copy of verification/foundations-examples/project and compare each step's output with
# verification/foundations-examples/expected. Needs cargo and network access to github.com and
# crates.io; it prints a message and succeeds when cargo is not installed.
FOUNDATIONS_EXAMPLES_RUN = $(NODE) tools/steps.mjs run verification/foundations-examples/steps.md --host --copy verification/foundations-examples/project --expected verification/foundations-examples/expected
foundations-examples-test:
	@if command -v cargo >/dev/null 2>&1; then $(FOUNDATIONS_EXAMPLES_RUN); else echo "foundations-examples-test skipped: cargo is not installed"; fi

# Record the outputs of the foundation libraries steps again.
foundations-examples-record:
	$(FOUNDATIONS_EXAMPLES_RUN) --record

# Run the Rust programs of the contract libraries pages (verification/contracts-examples/steps.md)
# in a fresh copy of verification/contracts-examples/project and compare each step's output with
# verification/contracts-examples/expected. Needs cargo and network access to github.com and
# crates.io; it prints a message and succeeds when cargo is not installed.
CONTRACTS_EXAMPLES_RUN = $(NODE) tools/steps.mjs run verification/contracts-examples/steps.md --host --copy verification/contracts-examples/project --expected verification/contracts-examples/expected
contracts-examples-test:
	@if command -v cargo >/dev/null 2>&1; then $(CONTRACTS_EXAMPLES_RUN); else echo "contracts-examples-test skipped: cargo is not installed"; fi

# Record the outputs of the contract libraries steps again.
contracts-examples-record:
	$(CONTRACTS_EXAMPLES_RUN) --record

.PHONY: tutorial-robot-routes-test tutorial-cloud-bills-test tutorial-robots-never-collide-test
tutorial-robot-routes-test:
	$(NODE) tools/steps.mjs run tutorials/robot-routes/steps.md --host --copy examples/robot-routes --expected tutorials/robot-routes/expected
tutorial-cloud-bills-test:
	$(NODE) tools/steps.mjs run tutorials/cloud-bills/steps.md --host --copy examples/cloud-bills --expected tutorials/cloud-bills/expected
tutorial-robots-never-collide-test:
	$(NODE) tools/steps.mjs run tutorials/robots-never-collide/steps.md --host --copy examples/robot-routes --expected tutorials/robots-never-collide/expected

tutorial-test: tutorial-robot-routes-test tutorial-cloud-bills-test tutorial-robots-never-collide-test
