# Style and state rules

Full guide: `00-guide-en.md`, section 6. New v3.6–v3.8 signatures and
implementation-specific caveats: [Version 3.8](06-version-3.8.md).

## Options and objects

- Write only options that differ from defaults.
- Check each method's defaults in the source and matching manual for the user's
  specified version or, if none, the version the document loads. Never carry
  a default from one method to another. The examples below cite the v3.8
  snapshot: `luadraw-v3.8/files/` (including `extensions/`) and
  `luadraw-v3.8/doc/src/body-en/`.
- When a method's header comment and its code disagree, the code wins.
  For example, the `addFacet` header in `luadraw-v3.8/files/luadraw_graph3d.lua`
  advertises `hiddenstyle="dotted"` and `twoside=false`; the method body uses
  `hiddenstyle = args.hiddenstyle or ld.Hiddenlinestyle` and defaults
  `twoside` to `true`.
- A default may be a mutable global: `ld.Hiddenlinestyle` starts as
  `"dotted"` and the graph3d constructor resets it
  (`luadraw-v3.8/files/luadraw_graph3d.lua`, constructor). Set overrides
  after creating the graph, not before. The spherical extension also
  temporarily replaces and restores this global (`luadraw_spherical.lua`).
- If a default cannot be found, pass the option explicitly or ask. The v3.5
  guide warned against specifying the same style twice. In `addFacet`, a
  per-call `hiddenstyle` overrides the global fallback; the two do not cancel.
- In `DlinprogHalfPlanes`, `inverse` starts at `true` and its value carries
  over to later constraint/option pairs in that call. Do not assume every
  omitted option resets to the method's initial default.
- Put structural options in Lua tables.
- Put TikZ appearance in `draw_options` or the method's documented style
  string.
- Write a TikZ line width that lands on a shorthand step as the shorthand
  (`thick`, not `line width=0.8pt`); use the numeric form only off-step.
- Put the shared node style in the constructor
  (`pictureoptions="every node/.append style={fill=white,inner sep=1.75pt}"`),
  not in `node_options` on every label.
- Treat `nil` as the optional-argument sentinel when the API does so.
- Use semantic graph names only when multiple graph objects need distinction;
  otherwise use local `g`.
- Keep option strings inline when used fewer than three times. For repeated
  styles, use a style factory, loop, or data table.

## Computation and drawing layers

- `ld.*` is the computation layer and should not depend on a graph object.
- `g:D*` is the drawing layer.
- `g:add*` collects scene elements.
- Inside graph methods, use `self:Dxxx(...)`, not a captured `g:` object.
- Normalize optional inputs and guard nil results from numerical solvers.
- Search for an existing Luadraw function before writing a replacement.

## Numeric and geometric conventions

- High-level angles are degrees; use `ld.deg` and `ld.rad` for conversions.
- Use the package's vector and complex helpers: `pt3d.prod`, `pt3d.dot`,
  `pt3d.normalize`, `pt3d.abs`, `cpx.normalize`, and related functions.
- Prefer operator-overloaded geometry such as `(A+B)/2` and `2*A1-H`.
- Localize used `math.*` functions in the opening section; keep the body free
  of unnecessary `math.` prefixes.
- Guard root-finding results before iterating.
- Absolute values are multiples of 0.5 and angles multiples of 5, unless the
  mathematics requires otherwise.
- Chain same-family short statements with `;`; no space after commas in calls.

## Comments and structure

- Comments explain why, not what.
- Keep comments for numerical tricks, performance traps, and framework markers.
- Separate computation from rendering.
- Collect `(object, options)` pairs and unpack them at the drawing boundary
  when that is the established API pattern.
- Balance all state and environment pairs before considering visual refinements.

## Encapsulation and scene structure

The target shape is a short script that states what exists, not how to paint it.

- Define geometry as data first (`P`, `C`, `S`, `ld.facetedges(P)`), then hand
  it to the renderer (`Dscene3d`, or `Classifyfacet` plus ordered `Dfacet`).
  Let the library decide occlusion.
- The goal is short, readable code. Avoid ineffective and excessive
  encapsulation: inline any wrapper that does not make the file shorter.
- Wrap drawing code in a local function only when three or more things are
  drawn. With two, write both blocks out.
- A helper's parameter is data (`drawScene(solid)`). Never pass a drawing
  callback (`draw_common(shape)`), and never let a helper capture many outer
  locals through a closure.
- Do not wrap a single call just to rename it (`label` around `Dlabel3d`).
  Batch `(text, anchor, options)` triples in one `g:Dlabel3d`; put the shared node
  style in `pictureoptions`.
- Do not hand-compute label or annotation offsets, and do not `Rotate3d` the
  whole scene when `viewdir` is enough.
- Draw only what was requested. Extra axes, dimension arrows and captions are
  added only on request.
