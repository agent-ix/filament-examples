# Spec documents

Rules written inside Markdown documents.

- `markdown/` holds Markdown specifications. Each `ix:native` fence under a `###` clause heading is one native unit, and `fsl check --markdown` checks every one.
- `artifacts/` holds spec artifacts: `spec/spec.md` names the package, and `spec/objects/account.md` is an entity with invariant fences. `modules/accounts` is the module that types it, and `fsl check --fences` checks each `filament` fence against the entity's fields.
