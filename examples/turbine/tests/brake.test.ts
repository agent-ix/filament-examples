// Runs the controller at 17, 18 and 19 RPM and checks each resulting state with
// the rule BrakeAt18. FSL names the driver; the default is `fsl` on your path.
import { test } from "node:test";
import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { cpSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import { update, type Turbine } from "../src/turbine.ts";
import { trace } from "./trace.ts";

const example = fileURLToPath(new URL("..", import.meta.url));

// Puts the controller's state into a copy of the example and runs the rule on it.
function checkRule(turbine: Turbine) {
  const work = mkdtempSync(join(tmpdir(), "turbine-"));
  try {
    for (const dir of ["model", "rules", "requests", "data"]) {
      cpSync(join(example, dir), join(work, dir), { recursive: true });
    }
    const file = join(work, "data", `at-${turbine.rpm}.json`);
    const snapshot = JSON.parse(readFileSync(file, "utf8"));
    const fields = snapshot.populations[0].objects[0].fields;
    fields.rpm.integer = String(turbine.rpm);
    fields.braking.boolean = turbine.braking;
    writeFileSync(file, JSON.stringify(snapshot));
    const run = spawnSync(process.env.FSL ?? "fsl", ["run", join("requests", `at-${turbine.rpm}.json`)], {
      cwd: work,
      encoding: "utf8",
    });
    assert.ifError(run.error);
    return run.status;
  } finally {
    rmSync(work, { recursive: true, force: true });
  }
}

for (const [rpm, braking] of [[17, false], [18, true], [19, true]] as const) {
  test(`at ${rpm} RPM the brake is ${braking ? "on" : "off"} and BrakeAt18 holds`, () => {
    trace("FR-001-AC-1");
    const turbine: Turbine = { rpm: 0, braking: false };
    update(turbine, rpm);
    assert.equal(turbine.braking, braking);
    assert.equal(checkRule(turbine), 0);
  });
}
