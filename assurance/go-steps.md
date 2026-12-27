# Assurance steps for Go: tag, run, record and bind shop refunds

These are the commands of the Go version of the [Assurance steps](steps.md). The test runs every fenced block marked `step=<id>`, in order, in one shell, in a fresh copy of [go-project](go-project), and compares the output of each step with [go-expected](go-expected). Run it with `make go-assurance-test`.

The project has one stakeholder requirement, one functional requirement with two acceptance criteria, the function that implements them and two tests. A test names the criteria it verifies with `ixtrace.Verifies`, and code the ones it implements with a `//ix:implements` comment. The steps need Go 1.25 or later, `quire` and `quoin` from npm (`@agent-ix/quire-cli`, `@agent-ix/quoin`), Node.js 22.18 or later, git, and read access to the private `agent-ix/ix-trace-go` repository.

Set up HTTPS authentication for GitHub or configure Git to use your GitHub SSH key. When running `make go-assurance-test`, pass the path to your Git configuration as `GIT_CONFIG_GLOBAL` if it contains the credential helper or URL rewrite you need. The target uses a temporary home directory.

## Install the tools and the spec modules

```bash step=install
npm install --global --silent @agent-ix/quire-cli @agent-ix/quoin
```

```bash step=modules output=ignore
quoin module ensure-defaults
```

`go mod tidy` fetches the trace library and its test runner, [ix-trace-go](https://github.com/agent-ix/ix-trace-go).

```bash step=repo output=ignore
export GOPRIVATE=github.com/agent-ix/ix-trace-go
go mod tidy
git init -q
git add -A
git -c user.name=Shop -c user.email=shop@example.com commit -qm "Shop refunds"
```

## Check the requirements and the tags

`quire coverage` reads the tags in the Go source and shows both criteria backed.

```bash step=validate stderr=hide
quire validate --scope . 'spec/**/*.md'
```

```bash step=coverage stderr=hide
quire coverage --scope .
```

## A failing run binds nothing

A change that turns the refund rule around makes both tests fail. The runner still writes each test's criterion id, with the failure.

```bash step=break-rule
cp refund.go results/refund.go.orig
cp testdata/refund_broken.go refund.go
```

```bash step=run-tests-failing expect-exit=1 output=ignore
go tool ix-trace-go --junit results/junit-failing.xml -- ./...
```

```bash step=junit-file-failing
grep -E '<testcase|<property|<failure' results/junit-failing.xml | sed -E 's/ time="[^"]*"//; s/(<failure message="[^"]*")>.*/\1>/'
```

The run is recorded, and no criterion is bound to it.

```bash step=evidence-record-failing
quoin evidence record --suite SUITE-001 --tool "ix-trace-go 0.1.0" --adapter junit --results results/junit-failing.xml --timestamp 2026-11-14T12:00:00Z
```

```bash step=bindings-failing
node -e 'require("node:assert/strict").deepEqual(require("./spec/evidence/bindings.json").bindings, [])'
```

```bash step=evidence-audit-failing expect-exit=1
quoin evidence audit --strict
```

```bash step=restore-rule
mv results/refund.go.orig refund.go
```

## A passing run binds both criteria

```bash step=run-tests output=ignore
go tool ix-trace-go --junit results/junit.xml -- ./...
```

```bash step=junit-file
grep -E '<testcase|<property' results/junit.xml | sed -E 's/ time="[^"]*"//'
```

```bash step=evidence-record
quoin evidence record --suite SUITE-001 --tool "ix-trace-go 0.1.0" --adapter junit --results results/junit.xml --timestamp 2026-11-14T13:00:00Z
```

```bash step=bindings
cat spec/evidence/bindings.json
```

```bash step=evidence-audit
quoin evidence audit
```
