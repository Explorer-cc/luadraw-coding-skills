---
name: luadraw-coding
description: >
  Use when writing, reviewing, debugging, or explaining LuaLaTeX code that
  uses Luadraw for 2D or 3D drawings, geometric figures,
  visibility, rendering routes, animations, or Luadraw extension modules.
---

# Luadraw coding skill

Plan the geometry first, separate computation from drawing, choose a rendering
method, and verify the result. For the full workflow see `references/00-guide-en.md`.

## Scope

- Use the Luadraw release requested by the user; otherwise use the one their document loads.
- Target document engine: LuaLaTeX.
- Target surfaces: 2D, 3D, animations, visibility/occlusion, and Luadraw
  extension modules.
- Do not silently substitute generic TikZ, PGFPlots, or another Luadraw
  version.

## Resources

Use source and manual from the same release. The skill does not bundle Luadraw.

- Find the local package with `kpsewhich luadraw.sty` and its manual with
  `kpsewhich luadraw-doc-en.pdf`. Compile with `-recorder`: the `.log` gives
  the loaded release and `.fls` identifies the actual `.sty` and Lua modules.
  In TeX Live, look beside the `.sty` for `extensions/`. If the PDF lookup
  misses, use `texdoc -l luadraw`; when the manual sources are installed,
  its example chapters are in `src/body-en/` beside the PDF.
- Check the required method, options and extension in those sources. If the
  requested release is unavailable, report the mismatch rather than silently
  switching. If a feature is absent, offer a supported approach.
- For reproducing the repository's examples, its documented source snapshot is
  `luadraw-practice/luadraw-v3.8/`. This is test evidence, not a prerequisite.
- Cite source files by module and symbol; line numbers are only navigation
  hints, not stable API identifiers.
- Full guide: `references/00-guide-en.md`; release-specific APIs and source
  pointers: `references/06-version-3.8.md`.
- Optional corpus archive `corpus/` (official demos, StackExchange answers,
  GitHub Discussions): not shipped with this skill. File names such as
  `corpus/luadraw-doc-en/torus.tex` are provenance; open them only if the
  archive exists in the repository that contains this skill. Without it, use
  the manual source and `references/05-corpus-techniques.md`.
- Paths beginning `luadraw-v3.8/` in references cite the repository snapshot.
  `corpus/luadraw-doc-en/` contains excerpts from that v3.8 manual; the
  community collections are historical. Use the implementation for defaults.

## Required workflow

1. Classify the task as 2D, 3D, animation, extension-module, rendering, or
   TeX-integration work.
2. Read the relevant topic in `references/`.
3. Search the matching Luadraw manual and source (see Resources) before
   inventing an API; read `references/06-version-3.8.md` for release changes
   and check `references/05-corpus-techniques.md` for an existing
   one-call form.
4. Use the optional `corpus/` archive (StackExchange answers, GitHub Discussions)
   only when it exists and the official documentation does not answer the
   question; otherwise skip this step.
5. Prefer the existing two-layer design: `ld.*` computes; `g:D*` draws.
6. Produce a complete LuaLaTeX example when the user asks for runnable code.
7. Check standalone Lua syntax with `luac -p`; compile a representative
   LuaLaTeX example against the selected package, then inspect the PDF.
   Force execution while verifying; a cached `.tkz` does not exercise Lua.
8. Report the source example, loaded package version, exact verification command and result.

## Non-negotiable coding rules

- Start a Luadraw block with `local ld = luadraw` and localize only used
  shortcuts.
- Use `\usepackage[3d]{luadraw}` for 3D. Where supported, prefer `luadraw*` for
  literal Lua; use `luadraw` when TeX macro expansion is needed. The star does not control
  the TikZ wrapper.
- Check the selected release's execution and inclusion options before reusing
  a cache. In the repository snapshot, `exec=true` (default) executes Lua;
  `exec=false` skips it, and `auto=true` includes the saved `.tkz` when execution
  is disabled. `window`, `size`, `margin`, and `bbox` belong in the graph options.
- In the supplied v3.8 release, `luadraw*` with `exec=false` fails because
  the skip branch does not define `\luaDraw@depstar`. Reuse caches with
  unstarred `luadraw` and `exec=false`, or explicitly `\input` the `.tkz`.
- Keep the graph object local, normally named `g`.
- Pass one options table to graph constructors.
- Keep computation in `ld.*` and drawing in `g:D*`/`g:add*`.
- Keep `Save`/`Restore` and `Begin`/`End` pairs balanced.
- Keep expensive geometry outside animation frame functions.
- End ordinary figures with `g:Show()` (display and save) or `g:Save()`
  (save only); animation frames end with `g:Sendtotex()` and `g:Cleargraph()`.
- Do not invent a function name when an official source can settle the API.
- Look option defaults up on the spot in the Luadraw manual and source
  (the installed Luadraw source, see Resources), per method, every time. Never rely on
  experience, memory or example code. When a header comment and the code
  disagree, the code wins. If a default cannot be found, pass the option
  explicitly or ask. Where `hiddenstyle` falls back to `ld.Hiddenlinestyle`,
  set a shared style once; override it per call only for a deliberate exception.
- The goal is short, readable code: avoid ineffective and excessive
  encapsulation. Inline any wrapper that does not make the file shorter.
- Encapsulate only when three or more things are drawn by the same routine.
  Pass data, not a drawing callback; inline pure pass-throughs such as a
  wrapper around `Dlabel3d`. For helpers that transform inputs or construct
  reusable geometry, see the exceptions in `references/05-corpus-techniques.md`.
- Define geometry as data, then render it declaratively (`Dscene3d`,
  `Classifyfacet`). Do not hand-compute annotation offsets, and do not draw a
  whole enclosing solid in one call when its back and front facets must sit on
  either side of the objects inside it.
- Place two figures side by side with `g:Shift`; use `Viewport` only for
  genuinely independent panels.
- Draw only what was requested; do not add axes, dimensions or captions unasked.
- Do not present an unverified code fragment as a complete example.

## Rendering-route defaults

Choose by geometry first; use the named API or extension only if the target provides it.

- Ordinary facets or surfaces: `Dfacet`/`Dmixfacet`.
- Real solid intersections and partition walls: `Dscene3d` with `addWall`.
- Spherical drawings: `luadraw_spherical`.
- Hyperbolic constructions in the Poincaré disk or half-plane: `luadraw_hyperbolicg`.
- Ball-and-stick molecules: `luadraw_mol`.
- Very large point/facet sets: consider `luadraw_pdfliteral`.
- CSG, complex transparency, or heavy rendering: consider the POV-Ray route.
- Hidden lines: separate visible and hidden paths before resorting to
  translucent overlays.
- Object inside a transparent box: `Classifyfacet` (draw hidden facets, the
  solid, then visible facets) or one `Dscene3d`; see `examples/glass-box-3d.tex`.
- Split a solid with `g:Classifyfacet` into visible and hidden facets and draw
  back to front (hidden, inner objects, visible); details and corpus pointers in
  `references/03-rendering-and-patterns.md`.

## Reference selection

- Skeleton, animation, and state handling: `references/01-skeleton-and-workflow.md`.
- Options, naming, math, and encapsulation: `references/02-style-and-state.md`.
- Rendering routes and reusable patterns: `references/03-rendering-and-patterns.md`.
- Corpus navigation and validation: `references/04-sources-and-validation.md`.
- Compute-side constructors, 3D primitives, scene elements, projections and 2D
  helpers from the original v3.5 corpus survey, with later additions:
  `references/05-corpus-techniques.md`.
- APIs added in v3.6–v3.8, migration traps, and upstream source map:
  `references/06-version-3.8.md`; runnable v3.8 example:
  `examples/version-3.8.tex`.
- Full prose and complete checklist: `references/00-guide-en.md`.
