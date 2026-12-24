# Wind turbine brake

A wind turbine controller engages the rotor brake at 18 RPM or above. This example holds the requirement, the rule, the code the rule checks, a test at 17, 18 and 19 RPM, and the hazard "Rotor overspeed".

**This example is illustrative. It makes no physical safety claim.** The 18 RPM limit is made up, nobody has assessed the hazard, and nothing here is evidence about a real turbine.

## Files

| File | What it is |
| --- | --- |
| [FR-001](spec/functional/FR-001-rotor-speed-limit.md) | The requirement, "Rotor speed limit" |
| [rules/turbine.fsl](rules/turbine.fsl) | The rule `BrakeAt18` |
| [CTRL-001](spec/controls/CTRL-001-brake-at-18.md) | The record of the rule. The requirement links to it with `satisfies`, and it links to the hazard with `mitigates` |
| [HAZ-001](spec/hazards/HAZ-001-rotor-overspeed.md) | The hazard "Rotor overspeed" |
| [src/turbine.ts](src/turbine.ts) | The controller |
| [tests/brake.test.ts](tests/brake.test.ts) | The test, tagged with `FR-001-AC-1` |

## Run the test

The test runs the controller, puts each resulting state in a snapshot and runs `BrakeAt18` on it with the FSL driver.

You need Node.js 22.18 or later, built with TypeScript support (the builds from nodejs.org have it), and `fsl` with its sibling `fsl-plugin-launch` from a [filament-driver release](https://github.com/agent-ix/filament-driver/releases) on your path. From this folder:

```
make test
```

It reports three passing tests, one for each of 17, 18 and 19 RPM. With Docker, the toolchain image has both. From the root of the repository:

```
docker run --rm --volume "$PWD:/work" --workdir /work/examples/turbine ghcr.io/agent-ix/filament-toolchain make test
```

The same rule also runs as four cases against fixed snapshots, one of them with the brake off at 18 RPM, which violates it. They are part of `make check` in the [repository README](../../README.md).

## Trace the requirement

Install `quire` and the spec modules it reads:

```
npm install --global @agent-ix/quire-cli @agent-ix/quoin
quoin module ensure-defaults
```

From the requirement to its rule, its test and its code:

```
make trace
```

The first command lists the edge `satisfies` to `CTRL-001`, the rule. The second lists the test under `Claims`. It lists the controller under `Citations`, which names code and is not test evidence.

See which criteria have a test, and which records have the links their types ask for:

```
quire matrix
quire relations
```

`quire matrix` shows `FR-001-AC-1` as `tagged`. In `quire relations`, `hazard-has-mitigation` shows `HAZ-001` as `covered`.

`quire relations` also reports gaps that this small example leaves open, such as a hazard with no hazardous situation and a control with no verification record.

## See the gaps

- Remove the `trace("FR-001-AC-1");` line from the test, or delete the test file, and run `quire matrix`: `FR-001-AC-1` is `untagged`.
- Remove the `relationships` block from `CTRL-001` and run `quire relations`: `hazard-has-mitigation` shows `HAZ-001` as `GAP unmitigated-hazard`.
