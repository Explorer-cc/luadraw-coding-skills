# Luadraw 3.8: APIs and migration

This page records the repository's v3.8 snapshot for API lookup and migration of older examples. For actual code, check the user's specified version or, if none, the package the document loads. Source paths below are relative to `luadraw-practice/luadraw-v3.8/`;
`files/luadraw.sty` declares `2026/12/06 version 3.8`. The English manual is
under `doc/src/body-en/`. Earlier version numbers mark when an API was introduced.

## Contents

- [What's new in 3.8](#whats-new-in-38)
- [Environment and migration rules](#environment-and-migration-rules)
- [2D paths, stars, tangents, and matrices](#2d-paths-stars-tangents-and-matrices)
- [3D projection and annotations](#3d-projection-and-annotations)
- [Polyhedron graphs, cuts, and tubes](#polyhedron-graphs-cuts-and-tubes)
- [Analytic outlines and cut spheres](#analytic-outlines-and-cut-spheres)
- [Spherical extension](#spherical-extension)
- [Shaded rectangles](#shaded-rectangles)
- [Source map and release coverage](#source-map-and-release-coverage)

## What's new in 3.8

The [v3.8 example](../examples/version-3.8.tex) uses both new extensions:
two neighboring tiles in the Poincaré disk and a water molecule rendered in
TikZ, without an external renderer. The inherited [v3.7 example](../examples/version-3.7.tex) shows
[`Dpolyline2` with TikZ nodes](#2d-paths-stars-tangents-and-matrices) and
[segment and right-angle marks](#3d-projection-and-annotations).

### Hyperbolic constructions (`luadraw_hyperbolicg`)

Use `require 'luadraw_hyperbolicg'` on a 2D graph. Set **`ld.hg_mode`** to
`"plane"` (default: `Im(z)>0`) or `"disc"` (Poincaré disk: `|z|<1`).
This is Lua state, not a graph option; set it explicitly when switching between
figures. `ld.hg_plane2disc(L)` and `ld.hg_disc2plane(L)` convert points or
nested point lists, not the active mode. The half-plane's ideal point `"inf"`
corresponds to `ld.cpx.Z(1,0)` in the disk. Use interior points for distances
and midpoints, not ideal vertices.

| Task | Calls and return values |
| --- | --- |
| Draw geodesic edges | `g:Dhg_polyline(L,close,style)` joins complex vertices (closure defaults to `false`). `ld.hg_polyline(L,close)` instead returns a Luadraw path for `g:Dpath`. Use `g:Dhg_line(A,B,style)` for a whole geodesic, or `g:Dhg_iline(A,B,style)` for two ideal endpoints. |
| Measure or construct | `ld.hg_dist(A,B)` returns a number; `ld.hg_mid(A,B)` a point. `g:Dhg_circle(C,r,style)` uses a **hyperbolic** radius; use ordinary `g:Dcircle` for the disk boundary. |
| Reflect a polygon | `ld.hg_sym(L,{A,B})` returns the reflection across the geodesic through `A,B`. `ld.hg_rotate(L,angle,C)` uses **degrees**. |
| Construct a tile | `ld.hg_polyreg(n,p)` returns the vertices of a regular `{n,p}` tile, with `(n-2)*(p-2)>4`; `p` is the number of tiles per vertex. Alternatively use `ld.hg_polyreg(center,vertex,n)`. `ld.hg_triangle_angles(a,b,c)` takes **radians** with sum less than π; `0` or `"inf"` denotes a zero angle. |
| Draw a tiling | `g:Dhg_tiling(vertices,max_level,options)` bounds reflection depth; `g:Dhg_tiling(vertices,options)` stops by projected `min_size` (default 0.05 cm). Bound `max_tiles` for small drawings. Use `mode=2,fill="blue",fill2="orange"` for alternating colors of a two-colorable tiling; around an odd-`p` regular vertex use wireframe (`fill="none",draw="black"`) instead. |

Source: `files/extensions/luadraw_hyperbolicg.lua`; manual:
`luadraw-doc-en-Ext-hyperbolicg.tex` (including ideal vertices, isometries,
perpendiculars and reflection-tiling conditions).

### Ball-and-stick molecules (`luadraw_mol`)

Enable `\usepackage[3d]{luadraw}` and `require 'luadraw_mol'`. On a 3D graph:

1. `local mol = g:newMol(R,r)` supplies **both** the reference carbon radius
   and the default bond radius. Positions and connectivity are supplied by the
   caller; the module does not infer a molecule from a chemical formula.
2. `mol.addAtom(A,color,rOverride)` takes a `pt3d` point or list of points.
   A symbol in `ld.CPK` (e.g. `"O"`) supplies color and relative radius;
   an xcolor string uses the reference radius. `rOverride` is optional.
3. `mol.addBond(segments,color,radius,n,v,style)` takes `{A,B}` or a list
   of such pairs. Register atoms **before** bonds so each end picks up its
   atom's color/radius. Only `segments` is required. `n` is 1, 2 or 3
   (default 1); `v` orients multiple bonds; `"dashed:4"` / `"dotted:4"` can
   represent a weak interaction. The molecule's two add functions use **dot**
   syntax, unlike graph methods.
4. `g:Dmol(mol)` draws shaded vector geometry; `g:Show()` emits the graph.
   `g:Dmol_pov(mol,options)` is the alternative raster backend: orthographic
   projection, a working POV-Ray installation, and `--shell-escape` are required.

Source: `files/extensions/luadraw_mol.lua`; manual: `luadraw-doc-en-Ext-mol.tex`.

### New core APIs and options

- **Explicit mesh for `f(x,y)=0`:** `ld.implicit(f,{X,Y})` returns polygonal
  components, or nil if no segments are found. `X` and `Y` are strictly
  increasing numeric coordinate lists with at least two values each; they
  need not be uniform or the same length. Draw directly with
  `g:Dimplicit(f,{grid={X,Y},draw_options="blue"})`; the coordinate lists
  determine the domain, not `view`. This samples for edge sign changes, so
  refine the mesh around small features. For unequal subdivision counts,
  prefer explicit lists: the v3.8 numeric-bounds branch constructs the
  x and y lists with the opposite counts (`files/luadraw_curves.lua`,
  `ld.implicit`; wrapper in `files/luadraw_graph.lua`).
- **Colors:** `ld.color2rgb("blue!30")` asks xcolor for a numeric `{r,g,b}`
  in `[0,1]`; this is a LuaLaTeX call, not a pure-Lua color parser. Define
  custom xcolor names before calling it. Treat the returned table as read-only:
  the first result is itself stored in the cache by string. `ld.rgb(...)`
  goes the other way and returns a TikZ color string (`files/luadraw_colors.lua`).
- **Convex containment:** `ld.inside3d(S,P)` and `ld.outside3d(S,P)` accept
  facet lists or indexed polyhedra and return booleans. Use a convex `P` with
  outward-oriented facets. `inside3d` tests `S` against every face plane;
  `outside3d` asks whether clipping **the facets of `S`** to `P` leaves none.
  They are not complements: for a crossing both can be false. Do not use
  `outside3d` as a volume-disjointness test when `S` could enclose `P`
  without crossing it, or rely on strict boundary/contact classification
  (`files/luadraw_build3d.lua`: `inside3d`, `outside3d`, `clip3d`, `cutfacet`).
- **Variable-length field arrows:** after `require 'luadraw_fields'`, use
  `ld.field(f,x1,x2,y1,y2,grid,length)` to return segments, or draw with
  `g:Dvectorfield(f,{length={"norm",0.8},draw_options="->"})`. A vector
  function returns `{vx,vy}`; `g:Dgradientfield(f,options)` takes a scalar
  function and estimates derivatives. A numeric `length` fixes segment length;
  `"norm"` or `{"norm",scale}` scales it by the sampled magnitude relative to
  the sampled maximum (longest arrow = scale × larger grid spacing; scale
  defaults to 1). Avoid norm mode for an all-zero sampled field: v3.8 divides
  by that maximum (`files/extensions/luadraw_fields.lua`).
- **Half-plane shading:** after `require 'luadraw_linprog'`, use e.g.
  `g:DlinprogHalfPlanes("x+y<2",{pattern="fill",color="blue",inverse=false})`.
  `inverse=true` (initial default) shades the **non-solution** side;
  `false` shades the satisfying side. Pass alternating constraint strings and
  options tables. `inverse` carries over between pairs in one call if omitted;
  set it explicitly when mixing sides. It changes the shading, not the
  constraints (`files/extensions/luadraw_linprog.lua`).
- **Sphere shading:** `g:Dsphere(C,R,options)` and
  `g:Dcut_sphere(C,R,{A,n},options)` accept `gradient=false` for a flat fill
  instead of ball shading (default true); supply `color` to request filling.
  The spherical extension also accepts `gradient` on `g:Define_sphere(options)`
  and on `g:Dhalf_sphere`, `g:Dquater_sphere`, `g:Deighth_sphere` with the
  [signatures below](#half-quarter-and-eighth-spheres-37). It affects the
  spherical surface, not the cut-plane style.
- **Plane fill:** after `require 'luadraw_spherical'` and `g:Define_sphere(...)`,
  `g:DSplane({A,n},{fill="blue",fillopacity=0.3})` queues a finite patch
  of the plane through `A` with normal `n`. `fill` is a **color string**
  (default `""`, no fill), `fillopacity` defaults to 1; `trace=false` omits
  the intersection circle. Flush with `g:Dspherical()` before `g:Show()`.
  See `files/luadraw_frustum_and_co.lua` and `files/extensions/luadraw_spherical.lua`.

## Environment and migration rules

- Use `g:Show()` or `g:Save()`, not a global `Save()`.
- `luadraw` allows TeX macro expansion; `luadraw*` uses literal `luacode*`.
  The star does not select a different TikZ picture wrapper.
- `exec=true` runs Lua on every compile; there is no automatic source-change
  cache. In unstarred `luadraw`, `exec=false` skips Lua and `auto=true` inputs
  the existing named `.tkz` file; `auto=false` suppresses that input.
  Package `noexec` changes the default.
- **Starred cache caveat:** skipping execution raises an undefined-starred-helper error on v3.8.
  The v3.8 `exec=false` branch still defines only unstarred comment helpers,
  while `luadraw*` invokes `\luaDraw@depstar` and `\luaDraw@enddepstar`.
  Do not use the starred environment to skip Lua. Use unstarred `luadraw`
  with `exec=false` or `\input{_luadraw/name.tkz}` (adjust for `cachedir`).
- Environment keys are `name`, `exec`, `auto`. Graph constructors take `margin`
  and `bbox`; the implemented margin order is `{top,right,bottom,left}` (or a
  single number). See [workflow](01-skeleton-and-workflow.md).
- Treat release History and header comments as discovery aids, not API truth:
  History's `pg_gonreg` is implemented as **`pq_gonreg`**, and its
  `Dheighth_sphere` is implemented as **`Deighth_sphere`**. The unusual
  **`Dquater_sphere`** spelling is the real API; do not correct it to `Dquarter_sphere`.

Sources: `files/luadraw.sty` (environment definitions),
`luadraw_base.lua:new`, `luadraw_lines.lua:ld.pq_gonreg`, and
`extensions/luadraw_spherical.lua` (sphere-part methods).

## 2D paths, stars, tangents, and matrices

Here `A`, `B`, `C`, `S` are 2D points (complex numbers; real numbers also work
where the underlying operation accepts them), `P` is a Luadraw 2D path, and
`p(t)` returns a complex point. These computation functions do not draw.

| API | Inputs and result |
| --- | --- |
| `ld.pq_gonreg(C,S,{p,q})` | Center, one vertex, positive integer vertex count/step with `2*q < p`. Returns a list of polygonal components; draw with `g:Dpolyline(result,true,style)`. Not `pg_gonreg`. |
| `ld.parabola(A,B,C)` | Returns the cubic Bézier path from `A` through `B` to `C`, encoded `{A,c1,c2,C,"b"}`. This is a path, not a callable interpolation function. |
| `ld.param_path(P)` | Returns `p(t)` for `0 <= t <= 1`, from the first to the last path point. Do not assume constant speed over the whole path. |
| `ld.splitpath(P,I)` | `I` is a point on the path, not a parameter. Returns two paths: before and after `I`. |
| `ld.common_tangent(p1,u1,u2,p2,v1,v2,grid)` | Search both parameter intervals; `grid` is `{nb1,nb2}`. Result entries are **complex parameter pairs**: use `z.re` on `p1`, `z.im` on `p2`, not `z[1]`/`z[2]`. Guard a nil result. |
| `ld.parallel_tangent(p,t0,t1,t2,dp)` | `t0` is a numeric parameter, or a nonzero complex direction vector. Optional `dp(t)` is the derivative. Returns a list of parameter values, or nil. Use a complex value even for a horizontal direction, e.g. `ld.cpx.Z(1,0)`, to avoid the numeric-parameter interpretation. |
| `ld.solve(f,a,b,n,"bisection")` | Scalar real function and search interval; `n` is the number of subdivisions (default 25). Returns a roots list or nil. The method string occupies the **fifth** argument; use `nil` fourth to keep the default. Bisection locates bracketed sign changes; it does not guarantee detection of tangential roots. |
| `ld.getmatrix(T1,T2)` | Two lists of three 2D points, with `T1` non-collinear. Returns the affine matrix sending corresponding vertices of `T1` to `T2`. |
| `ld.getmatrix3d(T1,T2)` | Two lists of four `pt3d` points, with `T1` non-coplanar. Returns the corresponding 3D affine matrix. |

Drawing wrappers:

- `g:Dcommon_tangent(p1,p2,options)` accepts `t1={u1,u2}` and `t2={v1,v2}`
  (both default `{-5,5}`), `grid={50,50}`, `draw_options=""`, `scale=1`.
  `out={}` receives pairs of **contact points**, not parameter pairs.
- `g:Dparallel_tangent(p,t0,options)` accepts `t={t1,t2}` (default `{-5,5}`),
  `draw_options=""`, optional `dp`, and `len` to draw finite tangent segments.
  Without `len`, it draws tangent lines. `out={}` receives parameter values.
  Use **`len`**, not the stale header comment's `scale` or `long` option.
- v3.7 `g:Dpolyline2(L,close,draw_options)` also accepts node strings such as
  `"(A.south)"` among the points. `L` may be a point list or list of components;
  `close=false`, `draw_options=""` by default. The shorter `(L,draw_options)`
  form is supported. Create named TikZ nodes before referring to them.
  Unlike `Dpolyline`, this method cannot Lua-clip node coordinates: TikZ resolves
  them later. It has no `clip` parameter.
  Keep the Lua transform at identity when mixing in node strings; the
  non-identity branch sends the entire component to `Mtransform`.

Example inside an existing 2D graph:

```lua
local Z = ld.cpx.Z
local P = ld.parabola(Z(-2,0),Z(0,2),Z(2,0))
local p = ld.param_path(P)
local before,after = ld.splitpath(P,p(0.5))
g:Dpath(before,"blue,thick")
g:Dpath(after,"red,thick")
g:Dpolyline(ld.pq_gonreg(Z(3,0),Z(3,1),{5,2}),true)
```

Sources under `files/`: `luadraw_lines.lua` (`pq_gonreg`,
`common_tangent`, `parallel_tangent`, `splitpath`), `luadraw_curves.lua`
(`parabola`, `param_path`), `luadraw_graph.lua` (drawing wrappers, `Dpolyline2`),
`luadraw_real.lua` (`solve`, `solveBisec`), `luadraw_matrix.lua:getmatrix`,
`luadraw_matrix3d.lua:getmatrix3d`.

## 3D projection and annotations

Set `viewdir` on the graph constructor, or pass the same form to `g:Setviewdir`.
Use plane-view names as **strings**, not one-element mode tables.

| Existing view | Opposite/symmetric view added in v3.7 | Form |
| --- | --- | --- |
| `"xy"` | `"yx"` | Cavalier: `viewdir={"yx",k,alpha}` |
| `"xz"` | `"zx"` | Cavalier: `viewdir={"zx",k,alpha}` |
| `"yz"` | `"zy"` | Cavalier: `viewdir={"zy",k,alpha}` |
| `"iso"` | `"osi"` | Isometric: `viewdir="osi"` |
| `"xOy"` | `"yOx"` | Orthographic plane view: `viewdir="yOx"` |
| `"xOz"` | `"zOx"` | Orthographic plane view: `viewdir="zOx"` |
| `"yOz"` | `"zOy"` | Orthographic plane view: `viewdir="zOy"` |

Cavalier defaults are `k=0.5`, `alpha=45` degrees. Ordinary angular
orthographic projection remains `viewdir={theta,phi}` (default `{30,60}`).

- `g:Dmarkseg3d(A,B,V,n,long,space,angle,draw_options)` marks segment `AB`.
  `A`, `B`, `V` are `pt3d` values; `V` must not be parallel to `B-A`, because
  it selects the marking plane. Defaults forwarded to `Dmarkseg` are `n=1`,
  `long=0.25`, `space=0.125`, `angle=45` degrees, `draw_options=""`.
- After `require "luadraw_decorations"`,
  `g:Dangle3d(B,A,C,options)` draws the right-angle parallelogram mark at `A`.
  Points are `pt3d` values. Key options: `radius=0.25`, `sector_options=""`
  (TikZ fill style), `arc_options=""` (mark outline style), `label=""`,
  `node_options=""`, `clip=false`. The core positional signature
  `g:Dangle3d(B,A,C,r,draw_options,clip)` remains available.
- `g:BeginOnPlane({A,u,v},options)` uses an origin and two 3D basis vectors.
  Added options: `border=false`, `border_options=""`, `tikzmatrix=true`.
  `view={x1,x2,y1,y2}` selects the 2D window; `border` outlines it.
  `tikzmatrix=false` uses Luadraw post-processing rather than a TikZ transform;
  `lowlevel=true` forces `tikzmatrix=true`. Always pair with `g:EndOnPlane()`.

Sources: `files/luadraw_graph3d.lua` (`perspective`, `calc_viewdir`,
`Dmarkseg3d`, `BeginOnPlane`), `luadraw_graph.lua:Dmarkseg`, and
`extensions/luadraw_decorations.lua:Dangle3d`.

## Polyhedron graphs, cuts, and tubes

- `ld.poly2graph(P,mode)` requires a polyhedron with `.vertices` and indexed
  `.facets`. Default `mode="facet"` returns one neighbor-index list per facet;
  `mode="vertex"` returns one neighbor-index list per vertex, using polyhedron
  edges. These are adjacency lists, not geometry or a drawable graph object.
- `ld.cutfacet2(F,f,sign)` accepts one facet (list of `pt3d` points), a list of
  facets, or a polyhedron. `f(x,y,z)` returns a real number; pass `sign=">"`
  or `"<"` explicitly. It returns **two facet lists**: the selected sign side,
  then the other side. Unlike `cutpoly`, it does not return or construct a cap.
  **Restrictions:** `f` must be continuous and change sign at most once along
  each edge. The algorithm works from vertex signs and edge intersections;
  it is not a general implicit-surface mesher. Refine/repartition the input
  when an edge crosses twice or a cut is enclosed entirely inside a face.
  **Exact-midpoint bug:** the v3.8 solver still sets `a=midpoint` and `fa=0`
  on an exact zero; subsequent `fa*fc < 0` tests cannot restore the bracket.
  For example, on the supplied v3.8 solver, take
  `F={M(-1,0,0),M(1,0,0),M(0,1,0)}` with `M=ld.pt3d.M`,
  `f=function(x,y,z) return x-0.25 end`, `sign=">"`; the selected side
  returned a vertex at `x ≈ 0` on the selected side, violating `x >= 0.25`.
  Use `ld.cutfacet` for planar cuts; for nonlinear cuts, verify the returned
  intersection coordinates and side signs before relying on the geometry.
  Checking only the number of returned facets does not detect this failure.
  Source: `files/luadraw_build3d.lua:471-481` (v3.8).
- `ld.section2tube(section,L,args)` takes a 3D cross-section centered at the
  first point of a 3D polyline `L`. Added `opensection=false`: `true` omits the
  wall between the section's last and first points, creating a lateral opening.
- `ld.line2tube(L,r,args)` builds the cross-section with radius `r`.
  Added `angle={0,360}` in degrees and `opensection=false`; use both to make
  a partial circular section. **Implemented `nbfacet` default is 3**, despite
  a header comment saying 4. Both tube constructors default `close=false`,
  `hollow=false`, `obj=false`, `addwall=0`. `hollow` controls end caps, not the
  lateral seam; `obj=true` selects polyhedron output instead of facet lists.

Sources: `files/luadraw_build3d.lua` (`poly2graph`, `cutfacet2`,
`section2tube`, `line2tube`); restrictions and cutting examples in
`doc/src/body-en/luadraw-doc3d-en-section-4-Faceted-Solids.tex`,
“Cutting a solid: cutpoly, cutfacet and cutfacet2”.

## Analytic outlines and cut spheres

Signatures: `g:Cone_outline(B,R,V,H)`, `g:Cylinder_outline(B,R,V,H)`, and
`g:Frustum_outline(B,R,r,V,H)`. `B` is the base center, `H` the apex (cone) or
second base center; `V` is the base-plane normal (all `pt3d` values), and radii
are numbers. Omitting `V` gives `(B,R,H)` / `(B,R,r,H)` with `V=H-B`.

| Result field | Type and meaning |
| --- | --- |
| `side` | One 3D path outlining the visible lateral surface. |
| `hiddenside` (v3.7) | One 3D path outlining the hidden lateral surface. |
| `section` | List of 3D paths for visible circular bases. |
| `hiddensection` (v3.7) | List of 3D paths for hidden circular bases. |
| `visible`, `hidden` | 3D paths for visible and hidden edge outlines. |
| `tangency` | 3D tangent points when computed; may be absent in axial/degenerate views. |
| `angle` | Projected axis angle in degrees (useful for shading). |

Empty path/list fields are valid. Pass individual paths to `g:Dpath3d`; loop
through `section` / `hiddensection` rather than treating them as flat paths.

`g:Dcut_sphere(C,R,{A,n},options)` keeps the part of the sphere on the side of
the cutting plane pointed to by `n` when the plane intersects the sphere. v3.7 controls:

- `section=false` is a **boolean**, not History's `section=""` style string;
  set `section=true` to draw a visible circular section, and put its TikZ style
  in `section_options="..."` (default empty).
- `outline=false` controls outlining the clipped spherical part.
  `visibletrace=""` and `hiddentrace=""` separately style the intersection
  traces; the visible trace style is also used for the clip outline.
- Existing `Dsphere` options still control the sphere itself.

Source: `files/luadraw_frustum_and_co.lua` (the named methods).
Manual: `doc/src/body-en/luadraw-doc3d-en-section-3-Graphics-Methods.tex`,
outline methods and `Dcut_sphere`.

## Spherical extension

Load with `require "luadraw_spherical"` after enabling graph3d. The usual
queued drawing workflow remains `g:Define_sphere(options)`, `g:DS...(...)`,
then `g:Dspherical()`. The v3.7 solid-part methods below draw directly.

### Alternate spheres and visibility paths (3.6)

The optional sphere argument has the form `sph={center,radius}`, where the
center is a `pt3d` value. Omitting it uses the currently defined sphere.
Checked helper signatures include:

- `ld.sM(x,y,z,sph)` normalizes a Cartesian direction onto the sphere;
  `ld.sM(theta,phi,sph)` uses angles in **degrees**.
- `ld.toSphere(A,sph)` radially projects `A` (undefined at the sphere center).
- `ld.interSphericalC(P1,P2,sph)` intersects two plane-defined spherical circles.
- `ld.smidpoint(A,B,x,sph)` takes interpolation fraction `x` in `[0,1]`.
- `ld.sbarycenter({A,weightA,B,weightB,...},sph)` takes alternating points/weights.

Do not infer that every helper supports an alternate sphere: for example,
`interGreatC(AB,CD,sph)` accepts `sph` but the supplied implementation does not
forward it to `interSphericalC`. Use the latter with explicit planes when
working on a sphere different from the current one.

`g:Split_facet(facet,sph)` returns `front,back`, two 3D paths. Supply an ordered
list of points **on** the sphere; this method does not project them first.
`g:Split_region(L,sph,dir)` takes a closed sampled 3D curve on the sphere and
returns `front,back,out`; `out` contains endpoints of hidden pieces.
`dir={1,1}` is the default pair of horizon-arc traversal signs; use a two-item
table when calling `Split_region` directly.

`g:DSfacet(facet,{front=front,back=back,...})` and
`g:DSregion(L,{front=front,back=back,...})` **append** the split path tokens to
caller-supplied tables. These options are not visibility booleans (unlike
`Define_sphere`'s `front` / `back`). The queued methods still use the current sphere.

Most spherical drawing elements now support labeling. Shared options include
`label`, explicit 3D `anchor`, numeric `anchor1d`, complex `anchor2d`, `pos`,
`dist`, `dir`, and `node_options`; support remains method-specific. Use an
explicit `anchor` for `DSfacet` labels: its automatic-anchor branch in the
supplied source references undeclared `Ct` / `R` rather than local sphere data.

### Half, quarter, and eighth spheres (3.7)

```lua
g:Dhalf_sphere(O,r,dir1,options)
g:Dquater_sphere(O,r,dir1,dir2,options)
g:Deighth_sphere(O,r,dir1,dir2,dir3,options)
```

`O` is a 3D center, `r` a radius, and directions are nonzero 3D vectors;
multiple directions must be mutually orthogonal. They select the retained
portion of the sphere. Common implemented defaults: `color="white"`,
`mode=ld.mShaded`, `outline=false`, `opacity=g.param.fillopacity`;
`edgestyle`, `edgewidth`, `edgecolor` inherit current line attributes and
`hiddenstyle` inherits `ld.Hiddenlinestyle`. Supported modes here are
`ld.mWireframe`, `ld.mShaded`, `ld.mShadedOnly`, `ld.mShadedHidden`.
These methods include planar closing sections; they are not queued `DS*` calls.

Sources: `files/extensions/luadraw_spherical.lua` (named helpers,
`Split_facet`, `Split_region`, `DSfacet`, `DSregion`, `addLabel`, sphere-part
methods); manual `doc/src/body-en/luadraw-doc-en-Ext-spherical.tex`.

## Shaded rectangles

After `require "luadraw_shadedforms"`, call
`g:Dshadedrectangle(x1,x2,y1,y2,pal,options)` with numeric bounds, a color
palette, and options such as `values=function(x,y) return x*x+y*y end` and
`grid={15,15}`. Added `bilinear=true` shades each grid cell bilinearly;
`bilinear=false` disables that interpolation. This is a positional-bounds API,
not `g:Dshadedrectangle{...}`. The default values function is the distance to
the origin. For bilinear shading, load the TikZ `shadings` library as in the
matching manual example.

Source: `files/extensions/luadraw_shadedforms.lua:Dshadedrectangle`;
manual `doc/src/body-en/luadraw-doc-en-Ext-shadedforms.tex`.

## Source map and release coverage

`doc/src/body-en/luadraw-doc-en-History.tex` lists the v3.8 additions first,
then the v3.7 and v3.6 changes covered here. Its generic “Bug fixes...” entries
are not a compatibility guarantee. For examples, use the corresponding
v3.8 manual sections; for guidance on third-party examples, see
[source priority and validation](04-sources-and-validation.md).
