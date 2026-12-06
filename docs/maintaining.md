# Maintenance guide

## Order of changes

When the Luadraw API, examples, or the full guide change:

1. Update `skills/luadraw-coding/references/00-guide-en.md`. It is the source of the English guide.
2. Copy it to `docs/guide-en.md`. The two files must stay byte-identical:

   ```bash
   cp skills/luadraw-coding/references/00-guide-en.md docs/guide-en.md
   ```

3. Update the matching `references/01-06` page; release-specific APIs live in `06-version-3.8.md`.
4. Update `SKILL.md` only when an entry-level rule changes.
5. Run the structural check and the affected LuaLaTeX examples.
6. Update `docs/guide-cn.md` as needed.

## Local environment

Use the requested package or the one the user's document loads. The repository's
reproducible test snapshot is `luadraw-practice/luadraw-v3.8/`, not an installation
requirement. Keep each example's PDF, recorder output and cache together under
`build/skill-verification/<example-stem>/`, independent of the package release.
Put private source copies for comparison under the git-ignored `.local/`,
not in the installable skill or over the recorded snapshot. `build/` and
`_luadraw/` are ignored too.

## Verification

Structural check:

```bash
lua skills/luadraw-coding/scripts/check-skill.lua
luac -p skills/luadraw-coding/scripts/check-skill.lua
cmp skills/luadraw-coding/references/00-guide-en.md docs/guide-en.md
```

Compile against the installed package from the repository root:

```bash
example="$PWD/skills/luadraw-coding/examples/minimal-2d.tex"
out=build/skill-verification/minimal-2d
mkdir -p "$out"
(cd "$out" && lualatex -recorder -interaction=nonstopmode -halt-on-error "$example")
```

This produces `minimal-2d.pdf`; the figure's `name=skill-minimal-2d` names
the saved `.tkz`, not the PDF. For a 3D check, use `glass-box-3d.tex` and look
for the cylinder and sphere between their boxes' back and front faces.

To use the supplied v3.8 sources instead of the installed version, set both
the TeX and Lua search paths. Run from the repository root. In Git Bash:

```bash
example="$(pwd -W)/skills/luadraw-coding/examples/minimal-2d.tex"
source_dir="$(pwd -W)/luadraw-practice/luadraw-v3.8/files"
out=build/skill-verification/minimal-2d
mkdir -p "$out"
(cd "$out" && TEXINPUTS="$source_dir//;${TEXINPUTS:-}" LUAINPUTS="$source_dir//;${LUAINPUTS:-}" \
  lualatex -recorder -interaction=nonstopmode -halt-on-error "$example")
```

PowerShell:

```powershell
$example = (Resolve-Path skills/luadraw-coding/examples/minimal-2d.tex).Path
$source = "$(Get-Location)/luadraw-practice/luadraw-v3.8/files//"
$out = New-Item -ItemType Directory -Force build/skill-verification/minimal-2d
$oldTex, $oldLua = $env:TEXINPUTS, $env:LUAINPUTS
Push-Location $out.FullName
try {
  $env:TEXINPUTS = "$source;$env:TEXINPUTS"
  $env:LUAINPUTS = "$source;$env:LUAINPUTS"
  lualatex -recorder -interaction=nonstopmode -halt-on-error $example
} finally {
  $env:TEXINPUTS, $env:LUAINPUTS = $oldTex, $oldLua
  Pop-Location
}
```

On Unix, use `pwd` instead of Git Bash's `pwd -W`, and `:` instead of `;`.
Inspect `.log` for the release actually loaded and `.fls` for the selected `.sty` and
Lua module paths. Inspect the resulting PDF, not only the exit status.
Keep `exec=true` while checking: cache reuse does not execute the example.
For cache-only builds, use unstarred `luadraw` with `exec=false` or explicitly
input the saved `.tkz`. In the supplied v3.8 source, starred `luadraw*` with
`exec=false` fails with undefined `\luaDraw@depstar`; the package's skip branch
does not define its starred delimiters.

Run every `skills/luadraw-coding/examples/*.tex` and `luadraw-practice/assets/*.tex`
in its own output directory for release compatibility checks. Preserve inherited
examples (including `version-3.7.tex`) and their requirements. If a result differs,
record the responsible API and observed output before proposing a code change.

## Agent trigger check

After installing, send a request without a version number, for example:
"Create a LuaLaTeX 2D circle-and-radius example with Luadraw. Give complete
compilable code and the verification command."
Repeat with an explicitly requested release. The first request should use
the loaded package; the second should use the requested release or report
that it is unavailable, not substitute the installed version.

A good response:

- uses LuaLaTeX and the requested or actually loaded Luadraw release;
- uses `local ld = luadraw` and existing APIs;
- gives a complete `luadraw` environment;
- does not invent APIs;
- states the verification actually run.

## Release

The skill release version is recorded in `README.md`, `CHANGELOG.md`, and the
git tag. Keep `SKILL.md` front matter limited to `name` and `description` for
standard skill validation. The skill release and the tested Luadraw release are separate.
The installable directory carries a copy of the repository `LICENSE`; keep
both in sync. Check the package after extracting it into an empty directory:
invoke its own `scripts/check-skill.lua` by path, without the repository or
the optional corpus alongside it.

1. Update the release version in `README.md` and `CHANGELOG.md`.
2. Run the verification above.
3. Commit and tag:

   ```bash
   git tag -a vX.Y.Z -m "Luadraw coding skill vX.Y.Z"
   ```
