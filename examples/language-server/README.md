---
type: reference
---

# FSL language server in Helix

`fsl-lsp` serves diagnostics, formatting, go to definition, references and completion over stdio. Install it from the Driver revision that includes the server:

```sh
git clone https://github.com/agent-ix/filament-driver.git
cd filament-driver
git checkout d206757f9083f65de3ef063329d3724767e2821c
cargo install --path fsl-lsp --locked
```

Add this to Helix's `languages.toml` (either the user config or this project's `.helix/languages.toml`):

```toml
[language-server.fsl-lsp]
command = "fsl-lsp"

[[language]]
name = "fsl"
scope = "source.fsl"
file-types = ["fsl"]
language-servers = ["fsl-lsp"]
```

Open [`working.fsl`](working.fsl). The server reads the editor buffer, including unsaved changes. Try go to definition on `label`, references on the same name, and completion after typing `lab` in a new expression. Helix's default `gd` and `gr` keys navigate to definitions and references; use its completion menu after typing. Change `label()` to `label(1)` to see the type diagnostic, then undo the edit. To format the buffer, invoke Helix's `:format` command; `fsl-lsp` provides formatting when requested.

The file is also a standalone valid FSL source document. Check it with `fsl check examples/language-server/working.fsl` from the repository root.

For Helix's `languages.toml` locations and configuration fields, see the [Helix language configuration guide](https://docs.helix-editor.com/languages.html).
