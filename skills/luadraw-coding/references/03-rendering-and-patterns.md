# Rendering routes and practical patterns

Full guide: `00-guide-en.md`, sections 7.1–7.9. Choose a route by geometry
and visibility; check its methods and options in the user's specified version
or, if none, the one the document loads. [Version 3.8](06-version-3.8.md)
records cut, outline, projection and spherical methods and restrictions in that snapshot.

## Route selection

- Ordinary polyhedra and surfaces: `Dfacet` or `Dmixfacet`.
- Real solid intersections: `Dscene3d` plus `addWall` where partition walls
  are needed.
- Clean analytic silhouettes: `Dsphere`, `Dcylinder`, `Dcone`, or an outline
  followed by a gradient.
- Spherical geometry: load `luadraw_spherical`, queue `DS*` elements, then call
  `Dspherical()`.
- Large point/facet sets: consider `luadraw_pdfliteral`.
- Hyperbolic geodesics: `require 'luadraw_hyperbolicg'`, select the half-plane
  or disc with `ld.hg_mode`, and draw with `g:Dhg_line`. Ball-and-stick
  molecules: use `luadraw_mol` with a 3D graph and `g:Dmol(model)`.
- For flat sphere fill use `gradient=false`; for a colored spherical plane
  use `g:DSplane(P,{fill="blue",fillopacity=0.3})` before `g:Dspherical()`.
- Complex CSG or rendering-heavy scenes: consider `luadraw_povray`.
- Manual painter ordering: collect, sort, then draw.

## Reusable patterns

- Surface of revolution: `rotcurve(...,{grid=...,addwall=2})`.
- Partial solids: construct, cut with `cutfacet`/`cutpoly`, then draw the
  resulting visible and hidden outlines separately.
- Implicit-surface cuts: `ld.cutfacet2(F,f,sign)` requires continuous `f`
  changing sign at most once per facet edge. The supplied v3.8 solver also
  mishandles exact-zero midpoints; see `06-version-3.8.md` before using it.
  Use `cutfacet` for planar cuts; `cutfacet2` is not general-purpose CSG.
- Sections: use `Intersection3d` instead of solving the intersection manually.
- Planar geometry in 3D: use `Savematrix`/`Setmatrix` or the documented plane
  frame helpers, then restore the matrix.
- Holes: combine outer and inner contours and use the documented even-odd fill
  convention.
- Convex polyhedra: use `luadraw_polyhedrons` and the existing polyhedron
  constructors.
- Unfoldings: use `luadraw_cvx_polyhedra_nets` and
  `unfold_polyhedron`/`Dpolyhedron_net`.
- Text on geometry: use the compile-TeX and compiled-path pipeline rather than
  hand-converting glyphs.

## Visibility and occlusion

- Prefer explicit visible/hidden path separation.
- Use `g:Edges(P)` or `g:Outline(C)` when the API provides the required split.
- Cone/cylinder/frustum outlines now include `hiddenside` (one path) and
  `hiddensection` (a list of paths). Do not confuse those with `hidden`
  (the hidden edge outline); see the field table in `06-version-3.8.md`.
- Use `Intersection3d(...).visible` and `.hidden` rather than rebuilding a
  visibility test.
- For lines lying on facets, use the documented small geometric offset to
  avoid z-fighting.
- Use transparency only after the correct visible geometry has been selected.
- Declare the scene instead of scripting the painting: define geometry data,
  then render it with `Dscene3d`, or with `Classifyfacet` and an explicit
  back-to-front order. Never draw a whole enclosing solid in one call when
  objects inside it must show through or in front.
- Object inside a transparent box: `local V,H = g:Classifyfacet(P)`, then draw
  `H`, the solid, and `V` (low opacity) in that order. If the box only
  needs edges rather than translucent faces, render it in one scene:
  `g:Dscene3d(g:addPoly(solid,{...}), g:addPolyline(ld.facetedges(P),{hidden=true,...}))`.
  The [glass-box example](../examples/glass-box-3d.tex) shows the facet route.
- Split a solid with `local V,H = g:Classifyfacet(S)` (facet list or polyhedron;
  the v3.8 `luadraw_graph3d.lua` uses the current 3D transform to classify
  but returns the facets in their original coordinates). Classify again if
  the view or object orientation changes; a 2D `g:Shift` alone needs no new split.
  `local V = g:Classifyfacet(S)` keeps only the visible facets. Draw back to
  front: hidden part, objects behind or inside, visible part. Use
  `Dfacet(H/V,...)` for shaded facets, or `Dpolyline3d(border(H),"...color...")`
  for a gradient silhouette. For a cut solid, `ld.cutfacet` first, then
  classify each piece. Official v3.8 demos: `rotcurve.tex`,
  `spherical_strip.tex` and `Dandelin.tex` in `corpus/luadraw-doc-en/`.
  Third-party variants: `corpus/github-discussions/d127-*`, `d330-*` and
  `corpus/stackexchange/a764304-*`. Check third-party helpers and argument
  conventions against the matching implementation before reuse.
