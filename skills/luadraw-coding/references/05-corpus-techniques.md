# Corpus techniques: look here before hand-writing geometry

Full guide: `00-guide-en.md`, sections 7.10–7.15. Check API contracts in
the user's specified version or, if none, the package the document loads.
The snapshot sources are `luadraw-v3.8/files/` and `luadraw-v3.8/doc/src/body-en/`.
`corpus/luadraw-doc-en/` contains extracts from that manual; Stack Exchange
and Discussions examples are third-party.
See [Version 3.8](06-version-3.8.md) for signatures, defaults and spelling
differences between release notes and implementation.

Contents: [Geometry](#geometry-as-data-compute-side-710) ·
[Drawing](#3d-drawing-primitives-711) ·
[Visibility](#visibility-sections-projection-712) ·
[Helpers](#2d-helpers-spherical-module-options-713714) ·
[Extensions](#extension-modules-found-in-the-corpus-715) ·
[Encapsulation](#encapsulation-exceptions-seen-in-the-corpus-64)

## Geometry as data (compute side, §7.10)

- Solids: `ld.cylinder`, `ld.cone`, `ld.frustum`, `ld.sphere`, `ld.parallelep`,
  `ld.tetra`, `ld.prism`, `ld.pyramid`. Their polyhedra feed `cutfacet`,
  `clip3d`, `Classifyfacet`, `Intersection3d` and `border`. In contrast,
  `ld.tetra_len` returns four separate vertices, not a polyhedron.
- Regular bases: `ld.polyreg(center,vertex,n)` lifted with
  `ld.map(pt3d.toPoint3d, …)`.
- Surfaces: `ld.cartesian3d`, `ld.surface`, `ld.cylindrical_surface`,
  `ld.rotline`, `ld.rotcurve`, `ld.curve2cylinder`. Loft two curves with
  `surface(function(u,v) return (1-v)*A(u)+v*B(u) end,…)`.
- Points: `Mc(r,theta,z)`, `Ms(R,theta,phi)` (radians), `cpx.Zp(r,theta)`.
- Open a solid with `table.remove(P.facets,n)` or keep faces with `ld.getfacet`.
- New in v3.7: `ld.poly2graph(P,"facet")` / `ld.poly2graph(P,"vertex")`
  produces adjacency lists. `ld.cutfacet2(F,f,sign)` cuts by an implicit
  surface, but has edge-crossing restrictions and an exact-midpoint defect;
  see `06-version-3.8.md`. Prefer `cutfacet` for planar cuts.
- In v3.8, `ld.inside3d(S,P)` tests containment in the half-spaces of a
  convex, outward-oriented `P`; `ld.outside3d(S,P)` tests for no surviving
  facets of `S` after clipping. These are not complementary predicates.

## 3D drawing primitives (§7.11)

- `Dpath3d` / `ld.path3d` read the same flat code table as the 2D path, with
  `"c"`, `"ca"`, `"e"`, `"ea"`: one call fills a cap, sector, ring or pierced sphere.
- One call each: `Dcircle3d`, `Darc3d`, `Dangle3d`, `Dellipticarc3d`, `Dplane`,
  `Dline3d`, `Dballdots3d`, `Dcrossdots3d`, `Dboxaxes3d{grid=true,…}`.
- `usepalette={pal,"z"}` (or `"x"`, `"y"`, or a function of the facet) colours
  facets by position.
- `Dscene3d` elements: `addPoly`, `addPolyline`, `addFacet`, `addPlane`,
  `addLine`, `addDots`, `addLabel`, `addAxes`, `addAngle`, `addArc`, `addCircle`,
  `addWall`. Put axes, labels and circles in the scene so the renderer handles
  their occlusion.
- On a sphere build parallels and meridians from `Sphere_tangency`, never from a
  hand-made centre and offset.

## Visibility, sections, projection (§7.12)

- Set a shared policy once after creating the graph, e.g. `ld.Hiddenlines=true; ld.Hiddenlinestyle="dashed"`.
  In the v3.8 `luadraw_graph3d.lua`, `Dedges` and `addFacet` honor `hidden=false`,
  but `addPolyline` uses `args.hidden or ld.Hiddenlines`: `false` cannot disable
  a true global there. For polylines with mixed visibility, leave the global
  off and opt in per element. `Dpoly` selects hidden edges by mode (0, 2 or 4).
- `Classifyfacet` variants: V only, V/H layered, cut then classify, classify then
  cut, `border(V)` with a gradient.
- Curved surface: test `g:Cosine_incidence(N,A)>0` with a finite-difference
  normal, then `ld.split_points_by_visibility`.
- Sections: `Intersection3d` with `Dedges`; `ld.cutpolyline3d`,
  `ld.clippolyline3d(L,g:Box3d())`, `ld.merge3d`.
- Parallel section of a pyramid is `ld.scale3d(base,k,apex)`.
- Tangency: `Cone_tangency`, `Cylinder_tangency`, `Frustum_tangency`,
  `Sphere_tangency` and their `*_outline` twins; `ld.orthoframe`.
- Oblique views: `viewdir={"yz",0.65,50}`; also `"xz"`, `"xy"`, `"iso"`.
- v3.7 adds the corresponding `"zy"`, `"zx"`, `"yx"`, `"osi"` views and
  opposite orthographic plane views `"zOy"`, `"zOx"`, `"yOx"`.
- Several views of one object: `g:Shift` plus `g:Setviewdir` per panel.

## 2D helpers, spherical module, options (§7.13–7.14)

- One call: `g:Dcartesian(f,{discont=true})` for a discontinuous curve;
  `Dparametric`, `Dtcurve`, `Dline`, `Dmed`, `Dcircle(A,B,C)`, `Dinequalities`,
  `Dimplicit` for the other constructions.
- For irregular samples in v3.8, pass explicit coordinate arrays to
  `ld.implicit(f,{xs,ys})` or `g:Dimplicit(f,{grid={xs,ys}})`.
- Data: `ld.polyreg`, `ld.sss_triangle`, `ld.hom`, `ld.cutpolyline2`,
  `ld.line2strip`, `ld.delaunay`, `ld.voronoi`.
- `Filloptions` for hatching and gradients; `Labelangle` and `Labeldir` after a
  rotated system; `BeginOnPlane({O,u,v},{labeldir="auto"})` for 2D axes on a 3D plane.
- Spherical: `Define_sphere{show=false}` as an invisible occluder;
  `DScircle({P,axis})`; `ld.sM`, `ld.toSphere`, `ld.projstereo`.
- New spherical helpers: `Dhalf_sphere`, `Dquater_sphere`, `Deighth_sphere`;
  compute separate paths with `Split_facet` / `Split_region`. Use the
  implemented spellings and signatures in `06-version-3.8.md`.
- Nets: `Dpolyhedron_net(P,{tabs=true,opening=,model=,facet_name=})`.
- `ld.matrix3dof(f)` plus `g:Composematrix3d(m)` turns an affine map into a matrix.

## Extension modules found in the corpus (§7.15)

Each needs its `require`. Try these before hand-writing the equivalent.

- `luadraw_shadedforms`: `Dshadedpolyline`,
  `Dshadedrectangle(x1,x2,y1,y2,pal,{values=...,grid=...,bilinear=false})`,
  `Dshadedregion`; `bilinear` defaults to `true` on `Dshadedrectangle`.
- `luadraw_pdfliteral`: `Dliteralpolyline`, `Dliteraldots`, `Dliteralfacet` for
  very large data.
- `luadraw_hyperbolicg` for
  Poincaré half-plane/disc constructions; `luadraw_mol` for 3D ball-and-stick
  models. `luadraw_fields` accepts `length={"norm",scale}` on 2D vector and
  gradient fields; use nonzero sampled magnitudes for normalization.
- `luadraw_linprog`: `DlinprogHalfPlanes`, `DlinprogRegion`,
  `DlinprogObjectiveLine`, `ld.linprogSolve3d`.
- `luadraw_log_axes`: `Beginlogview` then `Dlogpolyline`, `Dlogdots`, `Dlogline`,
  `Dloglabel`.
- `luadraw_coils_chains`: `Dcoil`, `Dcoil2`, `Dchain`, `Dchain2`.
- `luadraw_decorations`: after the `require`, `Darc` and `Darc3d` take an option
  table (`label`, `sector_options`, `ticks`).
  Its v3.7 `Dangle3d(B,A,C,options)` overload also supports a filled
  parallelogram and label; do not replace the core positional signature
  unless the extension is loaded.
- 2D: `Drectangle`, `Dwedge`, `DplotXY`. 3D: `ld.bezier3d`, `Dfrustum`,
  `Adjust_color` (shading used by `Dfacet`).

## Encapsulation exceptions seen in the corpus (§6.4)

- A reused helper may transform its inputs before calling one method:
  `Dcoord3d` formats coordinates before `Dlabel3d` (Discussions `d182`–`d185`).
  A pass-through wrapper earns nothing.
- A helper that returns data may pay for itself in two calls: `diamon` builds
  a whole bipyramid (`d060-*-c14261455-b1.tex`). Count lines saved, not call
  sites; neither kind of helper needs a drawing callback.
- Hoist a helper copied into many files; do not paste it.
- Panels with identical windows use `g:Shift`; `Viewport` only when each panel
  has its own `Coordsystem`.
- A string written more than three times becomes one loop or one style factory.
