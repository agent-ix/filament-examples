export type Turbine = { rpm: number; braking: boolean };

// FR-001-AC-1: the controller updates the brake on every speed reading.
export function update(turbine: Turbine, rpm: number): void {
  turbine.rpm = rpm;
  turbine.braking = rpm >= 18;
}
