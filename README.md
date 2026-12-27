# Filament examples

filament-examples is a set of example systems written in the Filament Specification Language (FSL). Each system has a domain model, rules, data, and the recorded result of every check.

You can read a rule, run it against a passing and a failing case, and compare your result with the recorded one. Copy a system folder as the starting point for a model of your own.

## The three families

- **Shop (first steps).** Values, rules about data, and rules about operations, in an online shop.
- **Enterprise and distributed systems.** Rules over a service architecture, and a protocol for a parts-processing saga.
- **Safety systems.** A press guard interlock, robot speed and separation, a pump and valve plant, and a delivery rover with failsafe modes and sensor voting.

## Systems

The table lists each system with its number of running cases and staged cases.

| System | Family | Running | Staged |
| --- | --- | --- | --- |
| [grammar](examples/grammar) | Language | 215 | 0 |
| [types-checking](examples/types-checking) | Language | 204 | 0 |
| [operations-arithmetic](examples/operations-arithmetic) | Language | 312 | 0 |
| [declarations-models](examples/declarations-models) | Language | 126 | 2 |
| [claims](examples/claims) | Language | 162 | 0 |
| [docs-captures](examples/docs-captures) | Language | 7 | 0 |
| [docs-values](examples/docs-values) | Language | 15 | 0 |
| [language-values](examples/language-values) | Language | 44 | 0 |
| [engines](examples/engines) | Language | 64 | 0 |
| [shop](examples/shop) | Shop | 165 | 0 |
| [architecture](examples/architecture) | Enterprise | 56 | 0 |
| [parts-saga](examples/parts-saga) | Distributed | 35 | 0 |
| [cell](examples/cell) | Safety | 15 | 0 |
| [rover](examples/rover) | Safety | 89 | 1 |
| [turbine](examples/turbine) | Safety | 4 | 0 |
| [run-inputs](examples/run-inputs) | Language | 38 | 0 |
| [lock](examples/lock) | Safety | 27 | 0 |
| [plant](examples/plant) | Safety | 8 | 0 |
| [library](examples/library) | Shop | 8 | 0 |
| [robot-routes](examples/robot-routes) | Planning | 4 | 0 |
| [cloud-bills](examples/cloud-bills) | Planning | 15 | 0 |
| [cold-chain-fulfillment](examples/cold-chain-fulfillment) | Planning | 5 | 0 |
| [production-schedule](examples/production-schedule) | Planning | 5 | 0 |
| [site-battery](examples/site-battery) | Planning | 6 | 0 |
| [real-rust-next](examples/real-rust-next) | Language | 0 | 2 |
| [domain-units](examples/domain-units) | Language | 11 | 0 |
| [spec-documents](examples/spec-documents) | Language | 5 | 0 |

## Beyond FSL

[quoin-first-spec](quoin-first-spec) is a small Python project with a user story, a functional requirement and tests, written with Quoin and validated with Quire. The Quoin documentation builds its "Get started" tutorial from it.

[quire-first-document](quire-first-document/README.md) is a small Node.js project with a user story, a requirement, code and tests, checked with `quire`. The Quire documentation builds its "Get started" tutorial and how-tos from it.

[assurance](assurance/README.md) is a small shop service whose refund rule is written as requirements, tested with `node --test`, and backed by test runs, a change record and a measurement recorded with Quoin. The Assurance documentation builds its guides from it. [assurance/go-steps.md](assurance/go-steps.md) is its Go version: a tagged test, the run, its recording and a failing run that binds nothing.

[verification/tl-examples](verification/tl-examples/steps.md) is a small Rust project that uses the four temporal logic crates (tl-syntax, tl-parse, tl-rewrite and tl-mltl): it builds a formula, parses text, rewrites a formula, evaluates it on a trace and runs the whole chain. The temporal logic pages of the Verification documentation draw their programs and output from it.

[Layer H acceptance design](verification/ir-1774-layer-h-acceptance.md) defines the future exhaustive shape × rule-kind × tool matrix for the released FSL proof CLI. It is a specification of cases and evidence to collect; it makes no claim that the code-proof fixtures or measured protocol/refinement records have run.

[quire-library](quire-library/steps.md) is a small Rust project that uses the `quire-rs` library and the `@agent-ix/quire-wasm` package: it loads a module, validates a document, reads and edits it, queries a corpus and runs the same checks from Node.js and Python. The Quire documentation builds its library pages from it.

## Getting started

You can run the examples in the toolchain image or with a driver you build yourself.

### In the image

You need Docker. The image has the driver, Node.js, `make` and a copy of the examples. Run every running and staged case with one command:

```
docker run --rm ghcr.io/agent-ix/filament-toolchain make check staged
```

To run a clone of this repository, or your own changes, mount the folder:

```
docker run --rm --volume "$PWD:/work" --workdir /work ghcr.io/agent-ix/filament-toolchain make check staged
```

The [image folder](image/README.md) describes the image. 

### With a release binary

You need `make`, `curl` and Rust 1.100.0: the example runner in [tools/fsl-examples](tools/README.md) is a Rust program that `make check` builds on its first run. Each [filament-driver release](https://github.com/agent-ix/filament-driver/releases) has an archive for Linux and macOS on x86_64 and arm64, and a `SHA256SUMS.txt` file. The [install steps](install-test/steps.md) list every command for a clean Ubuntu 26.04 machine: they download the archive for your platform, check its checksum and put `fsl` and its sibling `fsl-plugin-launch` on your path. A manual workflow runs them in bash and zsh. The Makefile reads the driver path from one variable, `FSL`, set in [config.mk](config.mk). Its default is `fsl`.

```
make check staged
```

### From source

You need a Rust toolchain and `make`. Build the driver from the public [filament-driver](https://github.com/agent-ix/filament-driver) repository. Pass the path of the program it builds:

```
git clone https://github.com/agent-ix/filament-driver
cargo build --profile dist --locked -p fsl-cli -p filament-plugin-host --manifest-path filament-driver/Cargo.toml
make check staged FSL=$PWD/filament-driver/target/dist/fsl
```

The build places `fsl-plugin-launch` beside `fsl` in `filament-driver/target/dist`.

The npm package `@agent-ix/quire-cli` installs a Markdown tool named `quire`. It cannot run these examples.

## Usage

Run every running case and compare it with its recorded result:

```
make check FSL=/path/to/driver
```

Run every staged case and confirm it still fails the way its manifest says:

```
make staged FSL=/path/to/driver
```

Run one system with `make -C examples/shop check FSL=/path/to/driver`.

The runner can also check selected cases directly. Use a case id, a `<system>/<id>` name, or `*` and `?` wildcards; repeat `--case` to select more than one:

```
cargo run --quiet --manifest-path tools/fsl-examples/Cargo.toml -- check shop --case paid-short
cargo run --quiet --manifest-path tools/fsl-examples/Cargo.toml -- check --case 'shop/paid-*' --case 'rover/safe-stop-late'
```

`regenerate` refreshes the selected cases' expected records. `record` remains an alias. Add `--dry-run` to print the proposed file changes without writing them:

```
cargo run --quiet --manifest-path tools/fsl-examples/Cargo.toml -- regenerate shop --case 'paid-*' --dry-run
```

Each case prints a line such as `shop/paid-short: exit 10 ok`. The exit code is the verdict: 0 holds, 10 violated, 11 undecided in a finite observation window, 20 refused, 21 unsupported, 22 incomplete or inconclusive, 30 internal failure.

A case passes when its exit code and the structure of its outcome match the record: the category, the result value (a packaged compile result by its kind only, since its byte count depends on the build), the last stage, the code and cause of the first diagnostic, and the items with their witness fields. The message text of the diagnostics is kept apart and is not compared, so a reworded message does not fail a case.

## How staging works

A staged case is an example whose driver result differs from its intended result. It is kept in the repository and run, and the docs and landing page show it only after it passes.

Every case has an entry in its system's `example.toml`. A staged entry records the exit code the driver gives (`expect_exit`) and the exit code of the intended result (`ready_exit`). It also records the ticket it waits on, a short phrase for what it needs, and a one-line reason.

- `make staged` fails a staged case that no longer fails as recorded.
- A staged case that now gives its ready exit code makes the target fail with `promote <case>`.
- `make promote CASE=<system>/<case>` flips the manifest entry to running and records the output.
- `make record` re-records every `expected/` file from the driver. Never edit those files by hand.
- `make readme` rewrites the recorded output shown in each system README from `expected/` and updates the Systems table counts from the manifests. `make index` rewrites [index.json](index.json). `make check` fails when any generated file is stale.

Review the recorded output of a promoted case before you commit it. A failing case must fail for the reason it is meant to show.

## Folder layout

Each system folder holds the following.

| Path | Contents |
| --- | --- |
| `example.toml` | One entry per case |
| `model/` | The domain model, as Semantic IR JSON |
| `rules/` | FSL source, with each requirement as a comment |
| `data/`, `requests/` | Snapshots and one request file per case |
| `expected/` | For each case, `<id>.json` with the recorded outcome structure and, when the outcome has diagnostics, `<id>.messages.txt` with their message text |

## Index

[index.json](index.json) has one entry per case. An entry gives the system, case id, status, rule file, data files, request file and recorded output file. It also gives the verdict, the exit code and a one-line statement of the rule. A staged case adds the ticket it waits on and a plain-language phrase for what it needs. The docs site and landing page read it. All paths are relative to the repository root.

## Models

The models are Semantic IR JSON documents. The generator in [tools](tools/README.md) writes them from short descriptions. The generated models are committed, so you do not need the generator to run an example.

## Building and testing

The runner tests use a stand-in driver and need no FSL binary. The author of an examples pull request runs them before asking for a merge (the check workflow also runs them when it is dispatched):

```
make runner-test
```

`make test` runs the tests of the Node tools and of the tutorial projects.

The install test runs the commands of [install-test/steps.md](install-test/steps.md) on a bare `ubuntu:26.04` container. It needs Docker and a few minutes:

```
make install-test
```

The assurance test runs the commands of [assurance/steps.md](assurance/steps.md) against the [assurance example](assurance/README.md), a small spec repository checked with `quire` and `quoin`. It needs Node.js, npm and git, and installs the tools into a temporary folder:

```
make assurance-test
```

The temporal logic test builds and runs the Rust programs of [verification/tl-examples/steps.md](verification/tl-examples/steps.md). It needs cargo and network access to github.com and crates.io, and is skipped when cargo is missing:

```
make tl-examples-test
```

The Quire library test builds and runs the programs of [quire-library/steps.md](quire-library/steps.md). It needs cargo, Node.js and npm, and network access to github.com, crates.io and npmjs.org, and is skipped when cargo is missing:

```
make quire-library-test
```

The Python page of the same documentation has its own test, which builds the `quire` wheel from the quire-rs tag that its [steps](quire-library/python/steps.md) pin (a few minutes, and it needs Python, Rust and git as well):

```
make quire-library-python-test
```

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) before you open a pull request: every contribution needs a signed Contributor License Agreement (CLA). [CONTENT_RIGHTS.md](CONTENT_RIGHTS.md) lists what may be committed.

## License

MIT. See [LICENSE](LICENSE).
