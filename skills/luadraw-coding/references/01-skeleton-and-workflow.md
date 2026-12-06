# Skeleton and workflow

Full guide: `00-guide-en.md`, sections 2–5. Target the user's specified version or, if none, the one the document loads. [Version 3.8](06-version-3.8.md) records signatures from the repository snapshot.

Contents: [Corpus](#corpus-entry-path) · [Skeleton](#stable-lualatex-skeleton) ·
[Saved output](#environment-and-saved-output) · [State](#state-management) ·
[Panels](#side-by-side-figures) · [Animation](#animation)

## Corpus entry path

The following demo names come from the official v3.8 English manual (`luadraw-v3.8/doc/src/body-en/`).
In the repository, `corpus/luadraw-doc-en/` extracts its `demo`, `Luacode`
and `TeXcode` blocks. Find the following demos by `name=`:

1. `champ` — 2D skeleton;
2. `orthocentre` — geometric construction;
3. `torus` — surface of revolution, `addWall`, and rendering-route decisions;
4. For a third-party example of multiple views and GIF export, see
   `d137-*-c14894434-b1.tex` in `corpus/github-discussions/`.

## Stable LuaLaTeX skeleton

```latex
\documentclass[border=5pt]{standalone}% compile with lualatex only
\usepackage[svgnames]{xcolor}
\usepackage[3d]{luadraw}% remove 3d for 2D
\usepackage{fourier-otf}
\begin{document}
\begin{luadraw}{name=meaningful-name}
local ld = luadraw
local g = ld.graph3d:new{
    window3d={-2,2,-2,2,-2,2},size={10,10},viewdir={30,60}
}
g:Dpolyline3d({ld.pt3d.M(-1,0,0),ld.pt3d.M(1,0,1)})
g:Show()
\end{luadraw}
\end{document}
```

Rules carried from the full guide:

- Give every figure a meaningful, unique `name=` (a skill convention; the
  package itself provides an automatic name).
- Constructors receive one options table.
- Use `local ld = luadraw` first and localize only required shortcuts.
- Keep the graph object local, normally as `g`.
- Keep pure computation in `ld.*` and drawing in `g:D*`.
- End ordinary figures with `g:Show()` or `g:Save()`, never bare `Save()`.

## Environment and saved output

- `luadraw` permits TeX macro expansion in the Lua block; `luadraw*` uses
  `luacode*` for literal Lua without that expansion. The star does **not**
  remove a `tikzpicture` wrapper.
- Environment keys are `name`, `exec`, and `auto`. Put `margin` and `bbox`
  in `ld.graph:new{...}` / `ld.graph3d:new{...}`, not after `\begin{luadraw}`.
  The implemented margin order is `{top,right,bottom,left}`; a number applies
  the same margin on all sides.
- `exec=true` is the default: Lua executes on **every** compile. There is no
  source-change detector. In the unstarred environment, `exec=false` skips Lua;
  `auto=true` (default) then inputs the existing named `.tkz` file, while
  `auto=false` suppresses that input.
- **Starred skip mode:** the v3.8 skip branch still defines only unstarred
  helpers, but `luadraw*` calls the starred helpers even when `exec=false`.
  Reuse saved output with unstarred `luadraw` and `exec=false`, or explicit
  `\input{_luadraw/name.tkz}` (adjust for `cachedir`), not starred skip mode.
- Package option `noexec` changes the default to `exec=false`; a figure can
  override it with `exec=true`. `cachedir` selects the output directory
  (default `_luadraw`). Generate the file before choosing reuse mode.

Sources: `luadraw-v3.8/files/luadraw.sty` (`exec` key, both environments) and
`luadraw-v3.8/files/luadraw_base.lua` (`new`).

## State management

Every state-opening operation requires its matching close operation:

- `Saveattr` / `Restoreattr`;
- `Savematrix` / `Restorematrix` (on graph3d, both matrices). The original
  v3.5 skill also listed `Savematrix3d`; use `g:Savematrix()` in the v3.8
  snapshot (`luadraw_graph3d.lua`), not a separate 3D save method;
- `Beginclip` / `Endclip`;
- `BeginOnPlane` / `EndOnPlane`;
- `Beginlogview` / `Endlogview`.

Reset matrices after local transformations with `IDmatrix()` or
`IDmatrix3d()`.

## Side-by-side figures

Use `g:Shift(-4)` then `g:Shift(8)` for two figures next to each other. Reserve
`Saveattr` / `Viewport` / `Coordsystem` / `Restoreattr` for genuinely
independent panels with their own coordinate systems. For another view in
the same window, shift and call `g:Setviewdir` before drawing again.

## Animation

Construct the graph and frame-invariant geometry once. The TeX loop calls
`luadraw.makeframe(k)`; the Lua block below defines it through the local alias
`ld`. If you rename it, change the TeX caller too. It is not a package method.

```lua
function ld.makeframe(k)
    -- incremental drawing for frame k
    g:Sendtotex()              -- do not modify
    g:Cleargraph()             -- do not modify
end
```

Use the complete animation skeleton in the full guide before adding a custom
state machine.
