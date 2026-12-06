# luadraw API 速查表

本表给出查找绘图接口的线索。所有签名、默认值和示例均依据随附 `luadraw-v3.8/files/`（`luadraw.sty` 声明 `2026/12/06 version 3.8`）；History 标记功能的历史变化，不证明其他版本的行为。使用时，先定位用户指定版本或项目实际加载的包，在同版手册中查用法，再到对应源码核实函数、扩展和选项是否存在。两者不符时按目标实现，不以本表代替核对。

## 目录

1. [调用约定与权威来源](#1-调用约定与权威来源)
2. [命名空间与初始化](#2-命名空间与初始化)
3. [2D 绘图](#3-2d-绘图)
4. [3D 绘图](#4-3d-绘图)
5. [数学、曲面与路径](#5-数学曲面与路径)
6. [数据读取](#6-数据读取)
7. [颜色与调色板](#7-颜色与调色板)
8. [扩展模块](#8-扩展模块)
9. [LaTeX 环境与输出](#9-latex-环境与输出)
10. [版本变化索引](#10-版本变化索引)

## 1. 调用约定与权威来源

- `ld` 表示 `luadraw`，`g` 是图形实例。普通函数用点号，实例方法用冒号。
- 下文 `options` / `args` 表示**命名字段表**，如 `{x={-3,3}, nbdots=80}`，不是 `{起点,终点,点数}`。
- `draw_options`、`mark_options`、`node_options` 是 **TikZ 选项字符串**，如 `"blue,line width=0.8pt"`，不能擅自替换成 Lua 表。
- `{A,B}`、`{x1,x2}`、`{O,u}` 等是**按位置解释的列表**。列表与命名字段表虽都使用花括号，含义不同。
- 表中列出完整形参顺序；可选参数的默认值或省略方式在说明中给出。需要跳过中间参数时传 `nil`。可变参数方法只展示明确可用的单组调用形式，不用省略号伪装签名。
- 2D 点是复数或可转为复数的实数；3D 点/向量是 `pt3d` 对象，不是普通 `{x,y,z}` 列表。`L` 通常是点列，`F` 是面片点列或面片列表；多面体 `P` 使用 `{vertices=顶点列表, facets=顶点索引列表}`。
- 几何旋转角通常用度；`math.sin`、`math.cos` 及 `pt3d.Ms` 的角度用弧度。具体参数仍以对应函数为准。

### 本地来源导航

以下路径相对本文件；每节注明实现文件，可在文件中按函数名定位。

| 主题 | 权威来源 |
|---|---|
| 版本变化 | [History](../luadraw-v3.8/doc/src/body-en/luadraw-doc-en-History.tex) |
| 命名空间、环境、缓存 | [luadraw.sty](../luadraw-v3.8/files/luadraw.sty)、[2D Introduction](../luadraw-v3.8/doc/src/body-en/luadraw-doc2d-en-section-1-Introduction.tex) |
| 2D 方法、坐标轴 | [graph](../luadraw-v3.8/files/luadraw_graph.lua)、[graph2d](../luadraw-v3.8/files/luadraw_graph2d.lua)、[2D Graphics Methods](../luadraw-v3.8/doc/src/body-en/luadraw-doc2d-en-section-2-Graphics-Methods.tex) |
| 3D 方法、投影 | [graph3d](../luadraw-v3.8/files/luadraw_graph3d.lua)、[3D Introduction](../luadraw-v3.8/doc/src/body-en/luadraw-doc3d-en-section-1-Introduction.tex)、[3D Graphics Methods](../luadraw-v3.8/doc/src/body-en/luadraw-doc3d-en-section-3-Graphics-Methods.tex) |
| 曲面、多面体、数据表 | [build3d](../luadraw-v3.8/files/luadraw_build3d.lua)、[Faceted Solids](../luadraw-v3.8/doc/src/body-en/luadraw-doc3d-en-section-4-Faceted-Solids.tex) |
| 圆柱、圆锥、圆台、球 | [frustum_and_co](../luadraw-v3.8/files/luadraw_frustum_and_co.lua) |
| 扩展 | [扩展源码目录](../luadraw-v3.8/files/extensions/)、[Extensions 手册入口](../luadraw-v3.8/doc/src/body-en/luadraw-doc-en-Extensions.tex) |

## 2. 命名空间与初始化

```lua
local ld = luadraw
local cpx = ld.cpx
local Z, I = cpx.Z, cpx.I
local pt3d = ld.pt3d               -- 需要加载 3D
local M = pt3d.M
local O = pt3d.Origin
local ex, ey, ez = pt3d.vecI, pt3d.vecJ, pt3d.vecK
```

来源：[complex](../luadraw-v3.8/files/luadraw_complex.lua)、[point3d](../luadraw-v3.8/files/luadraw_point3d.lua)。

| 写法 | 含义 |
|---|---|
| `Z(x,y)` / `x+y*I` | 2D 点 `(x,y)`；虚数单位是 `ld.cpx.I`，不是 `ld.I` |
| `pt3d.M(x,y,z)` / `pt3d:new(x,y,z)` | 构造 3D 点 |
| `pt3d.Origin` | 原点 |
| `pt3d.vecI` / `pt3d.vecJ` / `pt3d.vecK` | 三个坐标轴单位向量 |
| `P+Q`、`P-Q`、`k*P`、`P/k` | 向量运算；不要调用不存在的 `pt3d.add/sub/scale` |
| `pt3d.dot(P,Q)` | 点积 |
| `pt3d.prod(P,Q)` | 叉积，不是 `cross` |
| `pt3d.abs(P)` | 欧氏长度，不是 `norm` |
| `pt3d.normalize(P)` | 单位向量；零向量没有有效结果 |
| `pt3d.isobar3d(L)` | 3D 点列重心 |

### 构造图形

```lua
local g = ld.graph:new{
    window = {-3,3,-2,2},
    size = {8,6},
    margin = {0.5,0.5,0.5,0.5},
    bg = "white"
}
```

构造选项依据 [base:new](../luadraw-v3.8/files/luadraw_base.lua)：

| 字段 | 类型与默认值 |
|---|---|
| `window` | `{x1,x2,y1,y2,xscale,yscale}`；默认 `{-5,5,-5,5,1,1}`，后两项可省略 |
| `size` | `{width,height,ratio}`，尺寸单位 cm；可省略。`ratio` 默认采用原坐标缩放比，`0` 表示不约束两轴比例 |
| `margin` | `{top,right,bottom,left}`，单位 cm，默认各 `0.5`；也可用一个数统一设置。不是左右下上的顺序 |
| `bg` | TikZ 颜色字符串，默认 `""` |
| `border` / `bbox` | 布尔值，默认分别为 `false` / `true` |

```lua
local g = ld.graph3d:new{
    window3d = {-2,2,-2,2,-2,2},
    viewdir = {"ortho",30,60},
    adjust2d = true,
    size = {8,8}
}
```

3D 增加 `window3d={xmin,xmax,ymin,ymax,zmin,zmax}`、`viewdir`、`adjust2d`；后者默认 `false`。`viewdir` 默认 `{"ortho",30,60}`：两个角是方位角 θ 和从正 z 轴量起的极角 φ，**不是方位角与仰角**。中心投影可写 `{"central",theta,phi,distance,target}`；扩展投影见第 10 节。3D 默认窗口各轴为 `[-5,5]`。

## 3. 2D 绘图

来源：`luadraw_graph.lua`、`luadraw_graph2d.lua`。除明确注明外，本节不要求装饰扩展。

| 调用 | 参数与用途 |
|---|---|
| `g:Dcartesian(f,args)` | 实函数 `f(x)`；`args={x={a,b},nbdots=40,discont=false,nbdiv=4,draw_options=""}`。默认区间为当前 x 窗口；另可设 `clip` |
| `g:Dparametric(p,args)` | `p(t)` 返回复数；参数表用 `t={a,b}`，其余采样默认值同上；默认追加圆角连接 |
| `ld.implicit(f,{xs,ys})` | **3.8**；按两轴坐标列表采样 `f(x,y)=0`，返回合并后的点列，未找到曲线时返回 `nil`；坐标不必等距 |
| `g:Dimplicit(f,{grid={xs,ys},draw_options="blue"})` | 方法用命名字段 `grid`，不能像函数那样直接传裸网格；指定坐标时不从 `view` 生成网格。旧计数形式 `{nx,ny}` 在 3.8 实现中生成列表时对调了计数；两轴计数不同时请用坐标列表 |
| `g:Dpolyline(L,close,draw_options,clip)` | 点列或点列列表；`close=false`。`clip=nil` 按当前窗口裁剪，`false` 不裁剪，矩形列表指定裁剪范围 |
| `g:Dpolyline2(L,close,draw_options)` | **3.7**；允许点列中混入 `"(A.south)"` 这样的 TikZ 节点字符串，不支持 luadraw 数值裁剪 |
| `g:Dpath(P,draw_options,clip)` | 绘制路径指令表，不是路径类对象 |
| `g:Ddots(L,mark_options)` | 点列；标记样式是字符串 |
| `g:Dseg({A,B},scale,draw_options)` | 线段；`scale` 默认 `1`；可写 `g:Dseg({A,B},"->,blue")` 绘制箭头 |
| `g:Dline(A,B,draw_options,scale)` | 过两点的直线；也可写 `g:Dline({A,u},nil,draw_options,scale)`，其中 `u` 为方向向量 |
| `g:Dcircle(C,r,nil,draw_options)` | 圆心和半径；第三个几何参数存在时是三点圆。明确传 `nil` 可避免混淆 |
| `g:Darc(B,A,C,r,sens,draw_options)` | 以 `A` 为中心，从 `AB` 方向到 `AC` 方向；半径 `r`，`sens=1` 为逆时针，`-1` 为顺时针，默认 `1` |
| `g:Dellipse(C,rx,ry,inclin,draw_options)` | 中心、两半轴、倾角（度，默认 `0`） |
| `g:Dbezier(L,draw_options)` | `L={A,c1,c2,B}` 为一段三次 Bézier；多段可连续追加控制点与终点 |
| `g:Daxes({A,xstep,ystep},options)` | 经过 `A` 的二维坐标轴；第一个参数省略时原点为 `0`、步长均为 `1` |
| `g:Dgradbox({A,B,xstep,ystep},options)` | 左下角 `A`、右上角 `B` 的刻度框 |
| `g:Dgrid({A,B},options)` | 两角点限定网格范围；不是 `{dx,dy}` |
| `g:Dlabel(text,A,options)` | 文字在前、位置在后；`options` 可含 `pos="N"`、`dist=0`、`dir`、`node_options=""`。可连续传入多组这三个参数 |

填充二维多边形使用 `g:Dpolyline(L,true,"fill=blue!20")`，不是 `g:Dpoly`。不存在原速查表中的 `Dfunction`、`Dparamcurve`、`Ddot`、`Dsegment`、`Darrow`、`Dboxaxes`；分别使用上表的实际方法。`Dcurve` 也不是这里的 Bézier 绘制方法。

### 图形状态与裁剪

| 调用 | 说明 |
|---|---|
| `g:Show()` | LaTeX 包提供：向 TeX 输出并保存 `.tkz` |
| `g:Sendtotex()` | 仅发送图形代码，不替代 `Show` 的保存步骤 |
| `g:Cleargraph()` | 清空图形输出缓冲，不是创建新对象 |
| `g:Saveattr(scope_options)` / `g:Restoreattr()` | 保存、恢复属性与变换；`scope_options` 默认空字符串，传给 TikZ scope；必须配对 |
| `g:Beginclip(P,inverse)` / `g:Endclip(showpath,path_options)` | 按路径裁剪；`inverse=false`，`showpath=false`，需要绘制裁剪边界时传字符串 `path_options` |

### 3.6 新增的切线绘制

| 调用 | 命名字段 |
|---|---|
| `g:Dcommon_tangent(p1,p2,options)` | `t1={-5,5}`、`t2={-5,5}`、`grid={50,50}`、`draw_options=""`、`scale=1`；`out={}` 接收接触点对 |
| `g:Dparallel_tangent(p,t0,options)` | `t={-5,5}`、`draw_options=""`、`len`、`dp`；`out={}` 接收参数解。实现读取 `len`，不要照旧注释传 `scale` |

`t0` 为数值时指定参考切点的参数；为非零复数对象时指定方向。需要水平方向向量时可传 `Z(1,0)`，不要传会被当作参数值的实数 `1`。

## 4. 3D 绘图

来源：`luadraw_graph3d.lua`。3D 类继承 2D 方法，但继承不意味着 2D 方法可以直接接受 3D 点。

| 调用 | 说明 |
|---|---|
| `g:Dpolyline3d(L,close,draw_options,clip)` | 3D 点列；`close=false`、`clip=false`。裁剪开关为布尔值，裁剪到当前 3D 窗口 |
| `g:Dseg3d({A,B},scale,draw_options,clip)` | 3D 线段；`scale=1`、`clip=false` |
| `g:Dline3d(A,B,draw_options,clip)` | 两点直线；也支持 `{A,u}` 形式 |
| `g:Ddots3d(L,mark_options,clip)` | 3D 点；`clip=false` |
| `g:Dlabel3d(text,A,options)` | 单组标签调用；可重复传入文字、点、选项三元组 |
| `g:Dparametric3d(p,args)` | `p(t)` 返回 3D 点；字段 `t`、`nbdots`、`nbdiv`、`discont`、`draw_options`、`clip` |
| `g:Dpoly(P,args)` | 多面体对象，不是 2D/3D 多边形点列 |
| `g:Dfacet(F,args)` | 绘制面片或面片列表 |
| `g:Dboxaxes3d(args)` | 3D 刻度框；`grid=false`、`gridcolor="black"`、`gridwidth=1`、`fillcolor=""`、`drawbox=false` |
| `g:Dellipse3d(C,r1,r2,dir1,normal,draw_options,clip)` | 第一半轴方向 `dir1` 与平面法向量 `normal` 必须正交；`clip=false` |
| `g:Dellipticarc3d(B,A,C,r1,r2,sign,dir1,normal,draw_options,clip)` | 以 `A` 为中心，从 `AB` 到 `AC` 的椭圆弧；`dir1` 指定第一半轴方向 |
| `g:Dmarkseg3d(A,B,V,n,long,space,angle,draw_options)` | **3.7**；`V` 不得平行于 `B-A`，共同确定刻线所在平面。默认 `n=1`、`long=0.25` cm、`space=0.125` 图形单位、`angle=45` 度 |
| `g:BeginOnPlane({A,u,v},options)` / `g:EndOnPlane()` | 在指定平面坐标系内调用 2D 方法，必须配对 |

没有通用 `g:Daxes3d` 方法。可使用 `Dboxaxes3d`，或用 `Dseg3d` 绘制指定轴；球面扩展另有 `DSaxes`。

`BeginOnPlane` 的字段包括 `view={x1,x2,y1,y2}`、`labeldir`、`out={}`、`lowlevel=false`。**3.6 新增** `border=false`、`border_options=""`、`tikzmatrix=true`；`lowlevel=true` 强制启用 TikZ 变换矩阵。

### Dfacet / Dpoly 选项

| 字段 | `Dfacet` 实际默认值与类型 |
|---|---|
| `mode` | 数值 `3`；`0` 线框，`1/2` 平涂，`3/4` 明暗着色，`5` 明暗着色且不画边 |
| `color` | `"white"`；颜色字符串或 RGB 表 |
| `edgestyle` / `edgecolor` / `edgewidth` | 当前线型、线色、线宽；边宽为数值，沿用 luadraw 线宽体系 |
| `opacity` / `contrast` | 均为数值 `1` |
| `backcull` / `clip` / `reverse` | 均为 `false`；`clip` 是布尔开关 |
| `twoside` | **`true`**，不是 `false` |
| `usepalette` | 默认不设置；`{palette,mode,minmax}`，见第 7 节 |

`Dpoly` 的基本着色字段与上表相同，另有 `hiddenstyle`、`hiddencolor`；其模式 `2/4` 包含隐藏边。不能把 `Dfacet` 的 `clip` 当作 `Dpoly` 支持的字段。`edge`、`obj` **不是这两个方法的选项**；无边着色用 `mode=5`，`obj` 用于几何构造函数。

### 圆柱、圆锥、圆台与球

来源：`luadraw_frustum_and_co.lua`。下表列完整形式及直形简写；`V` 是底面法向量，`B` / `A` 是另一端中心或顶点，不是高度向量。

| 调用 | 含义 |
|---|---|
| `g:Dcylinder(A,r,V,B,args)` | 底面中心 `A`、半径 `r`、另一端中心 `B`；直圆柱可写 `g:Dcylinder(A,r,B,args)` |
| `g:Dcone(C,r,V,A,args)` | 底面中心 `C`、半径 `r`、顶点 `A`；直圆锥可写 `g:Dcone(C,r,A,args)` |
| `g:Dfrustum(A,R,r,V,B,args)` | 两端中心 `A/B`、半径 `R/r`；直圆台可写 `g:Dfrustum(A,R,r,B,args)` |
| `g:Dsphere(C,r,args)` | 球心 `C`、半径 `r` |
| `g:Dcut_sphere(C,R,{A,n},options)` | 保留平面 `{A,n}` 的法向量一侧球体 |

圆柱、圆锥、圆台：`mode=0` 为线框，`mode=1` 加网格；`color=""` 不填充；`gradient=true`、`opacity=1`。还支持 `edgecolor`、`edgestyle`、`edgewidth`、`hiddenstyle`、`hiddencolor`、`gradsection={25,18,50}`、`gradside={50,10,100}`。圆锥有 `apex=true`。

球：`mode=0` 为轮廓与赤道，`1` 为经纬网，`2` 为仅轮廓；默认 `color=""`、`opacity=1`。3.8 起，`Dsphere`、`Dcut_sphere` 对有颜色的球面默认 `gradient=true`；设为 `false` 可改用纯色。切球另有 `visibletrace=""`、`hiddentrace=""`、`outline=false`、`section=false`、`section_options=""`。`section` 是 3.7 引入的布尔开关；History 写作 `section=""`，实际截面样式放在 `section_options`。

### 轮廓与切点计算

| 调用 | 返回值 |
|---|---|
| `g:Cylinder_outline(B,R,V,H)` | 圆柱轮廓结构；直形可省略 `V`，写 `g:Cylinder_outline(B,R,H)` |
| `g:Cone_outline(B,R,V,H)` | 圆锥轮廓结构；直形可写 `g:Cone_outline(B,R,H)` |
| `g:Frustum_outline(B,R,r,V,H)` | 圆台轮廓结构；直形可写 `g:Frustum_outline(B,R,r,H)` |
| `g:Sphere_outline(C,R)` | `{visible=路径, data={中心,半径,法向量}}` |
| `g:Cylinder_tangency(B,R,V,H)` | 对应圆柱切点列表；同样支持直形简写 |
| `g:Cone_tangency(B,R,V,H)` | 对应圆锥切点列表；同样支持直形简写 |
| `g:Frustum_tangency(B,R,r,V,H)` | 对应圆台切点列表；同样支持直形简写 |
| `g:Sphere_tangency(C,R,P)` | 球与平面 `P={A,n}` 的截面上的可见/隐藏分界切点 |

前三种轮廓结构有 `side`、`section`、`visible`、`hidden`、`tangency`、`angle`；**3.7 新增** `hiddenside`、`hiddensection`。不能无参数调用这些方法。

## 5. 数学、曲面与路径

### 基础计算与变换

来源：[real](../luadraw-v3.8/files/luadraw_real.lua)、[transformations3d](../luadraw-v3.8/files/luadraw_transformations3d.lua)、[matrix](../luadraw-v3.8/files/luadraw_matrix.lua)、[matrix3d](../luadraw-v3.8/files/luadraw_matrix3d.lua)。

| 调用 | 说明 |
|---|---|
| `ld.linspace(a,b,n)` | 含两端点的 `n` 个等距数；这是可变参数函数的一段区间调用形式 |
| `ld.rotate3d(L,angle,{O,u})` | 点或嵌套点列绕有向轴旋转，角度用度 |
| `ld.solve(f,a,b,n,df)` | 区间根搜索；`n` 默认 `25`；`df` 可提供导数；**3.6** 支持 `df="bisection"` |
| `ld.getmatrix(T1,T2)` | **3.6**；从三角形 `T1` 到 `T2` 的仿射矩阵；每个列表三个 2D 点，`T1` 不共线 |
| `ld.getmatrix3d(T1,T2)` | **3.6**；四面体间仿射矩阵；每个列表四个 3D 点，`T1` 不共面 |

### 曲面与实体构造

来源：`luadraw_build3d.lua`。参数函数返回 `pt3d` 点；默认返回面片的函数可以直接配合 `Dfacet`。

| 调用 | 关键参数、默认值 |
|---|---|
| `ld.surface(f,u1,u2,v1,v2,grid)` | 参数曲面，`grid={25,25}`；也支持 `ld.surface(f,{uvalues,vvalues})`，这里是两个采样数列，不是边界范围 |
| `ld.obj_surface(f,u1,u2,v1,v2,grid)` | 返回带 `vertices`、`normals`、三角形索引 `facets` 的对象；也支持 `ld.obj_surface(f,{uvalues,vvalues})` |
| `ld.curve2cone(f,t1,t2,S,args)` | 以曲线为底、`S` 为顶点；`nbdots=15`、`nbdiv=0`、`ratio=0`、`obj=false`。不是旋转曲线 |
| `ld.curve2cylinder(f,t1,t2,V,args)` | 沿向量 `V` 拉伸曲线；`nbdots=15`、`nbdiv=0`、`obj=false` |
| `ld.section2tube(section,L,args)` | 截面点列中心在 `L[1]`；`close=false`、`hollow=false`、`obj=false`、`addwall=0`、`opensection=false` |
| `ld.line2tube(L,r,args)` | 半径 `r`；支持上一行字段，另有 `nbfacet=3`、`angle={0,360}`。源码旧注释写 `4`，实际默认是 `3` |
| `ld.rotcurve(p,t1,t2,axe,angle1,angle2,args)` | 绕 `axe={O,u}` 旋转参数曲线；角度默认 `-180,180`；`grid={25,25}`、`obj=false`、`addwall=0` |
| `ld.rotline(L,axe,angle1,angle2,args)` | 旋转点列；角度默认 `-180,180`；`nbdots=25`、`close=false`、`obj=false`、`addwall=0` |
| `ld.frustum(C,R,r,V,A,nb,open)` | 面片圆台；直形可写 `ld.frustum(C,R,r,A,nb,open)`；不要把这个构造函数与绘制方法混用 |
| `ld.poly2graph(P,mode)` | **3.7**；`mode="facet"` 默认生成面邻接表；`"vertex"` 生成顶点邻接表 |
| `ld.cutfacet2(F,f,sign)` | **3.7**；`f(x,y,z)` 为实函数，`sign` 必须是 `">"` 或 `"<"`；返回符合符号侧及另一侧两组面片 |
| `ld.inside3d(S,P)` | **3.8**；`S`、`P` 各用面片列表或多面体。`P` 须凸且面法线朝外。逐面检查 `S` 是否有面片伸到外侧 |
| `ld.outside3d(S,P)` | **3.8**；`ld.clip3d(S,P)` 没有留下任何面片时为真。不是 `not ld.inside3d(S,P)`，也不判断两实体体积是否相交：若 `S` 的表面完全包围 `P` 而不碰到它，仍可返回真 |

`obj=true` 改变相关构造函数的返回格式，不是绘图选项。`close` 闭合中心线；`hollow` 控制端口是否敞开；**3.6 的 `opensection=true`** 不连接截面末点与首点，形成侧面开口。`line2tube` 的 **3.6 新字段 `angle`** 指定圆截面的起止角，单位度。

`cutfacet2` 要求 `f` 连续，且每条面片边上最多变号一次。3.7 已有中点恰好为根时交点错误的记录；3.8 源码的二分循环仍只检查 `fa*fc < 0`，未在 `fc == 0` 时返回。平面裁切请用 `ld.cutfacet`，不要用 `cutfacet2` 代替精确布尔求交。

### 椭圆、路径与平面几何

来源：[lines](../luadraw-v3.8/files/luadraw_lines.lua)、[lines3d](../luadraw-v3.8/files/luadraw_lines3d.lua)、[curves](../luadraw-v3.8/files/luadraw_curves.lua)。

| 调用 | 说明 |
|---|---|
| `ld.ellipse3d(C,r1,r2,dir1,normal)` | 3D 椭圆采样点列；两方向正交 |
| `ld.ellipse3db(C,r1,r2,dir1,normal)` | 同一椭圆的 Bézier 路径 |
| `ld.ellipticarc3d(B,A,C,r1,r2,sign,dir1,normal)` | 3D 椭圆弧采样点列 |
| `ld.ellipticarc3db(B,A,C,r1,r2,sign,dir1,normal)` | 同一椭圆弧的 Bézier 路径 |
| `ld.path(P,nbdots)` / `ld.path3d(P,nbdots)` | 将 2D/3D 路径指令表采样为点列；不是创建路径对象的构造器 |
| `ld.convpath(P)` | 将 2D 路径改写为直线与 Bézier 指令 |
| `ld.polyline2path(L,close)` / `ld.polyline2path3d(L,close)` | 点列或点列列表转路径；`close=false` |
| `ld.cutpolyline2(L,f,sign,close)` | 按实函数图像 `y=f(x)` 切割二维区域；符号为 `">"` / `"<"`，不是二维隐式函数 |
| `ld.pq_gonreg(C,S,{p,q})` | **3.6**；正星形多边形，中心 `C`、一个顶点 `S`，需 `2*q<p`；返回点列列表 |
| `ld.parabola(A,B,C)` | **3.6**；从 `A` 经 `B` 到 `C` 的抛物线弧，返回 Bézier 路径 |
| `ld.param_path(P)` | **3.6**；返回 `t∈[0,1]` 的二维路径参数函数 |
| `ld.splitpath(P,I)` | **3.6**；`I` 必须在路径上；依次返回 `I` 前、后的路径 |
| `ld.common_tangent(p1,u1,u2,p2,v1,v2,grid)` | **3.6**；参数曲线公切线的参数对；实现返回复数点列表，`.re/.im` 对应两个曲线参数 |
| `ld.parallel_tangent(p,t0,t1,t2,dp)` | **3.6**；平行切线的参数值列表；`dp` 可省略 |

路径是带操作码的表，如 `{Z(0,0),Z(1,0),Z(1,1),"l","cl"}`。`"l"` 表示连线，`"cl"` 闭合；更多操作码见源码 `Dpath` / `path`，不要用字符串拼出一个不存在的路径类。

## 6. 数据读取

来源：`luadraw_curves.lua:read_csv_file`、`luadraw_build3d.lua:read_table3d`。

| 调用 | 参数与结果 |
|---|---|
| `ld.read_csv_file(file,options)` | 返回 `data,header`。字段默认：`header=true`、`dic=false`、`sep=","`、`num=true`、`comment="%%"` |
| `ld.read_table3d(data,options)` | 从规则网格数据构建所选结果；可包含 `facets`、`vertices`、`edges`、`bbox`、`func` |

`read_table3d`：`x=1,y=2,z=3` 是列索引；有 `header` 名称列表时可用列名。`mode="xyz"` 默认，也支持 `"y/x"`、`"x/y"`。`facets=true` 默认，`vertices=false`、`edges=false`、`bbox=false`、`triangle=false`；`order` 可指定 `"x"` / `"y"`。`func` 指定附加数值列索引或索引列表，返回用于插值的函数；它不是传给绘制方法的着色函数本身。

随附实现的 `func` 字符串列名分支引用了未定义的 `colnames`（前面建立的是 `colnamed`）；因此这里使用数值列索引，不使用 `func="列名"`。这不影响 `x/y/z` 字段按 `header` 查列名。

```lua
local data, header = ld.read_csv_file(ld.cachedir.."data.csv", {header=true})
local S = ld.read_table3d(data, {header=header, bbox=true, func=4})
local g = ld.graph3d:new{window3d=S.bbox, adjust2d=true, size={8,8}}
g:Dfacet(S.facets, {usepalette={ld.palRainbow,"z"}})
g:Show()
```

此片段要求已有前三列为坐标、第四列为数值的规则网格 CSV。读取器是简单分隔符解析，不应当作支持所有带引号、嵌入分隔符及空字段的通用 CSV 解析器。

## 7. 颜色与调色板

来源：[colors](../luadraw-v3.8/files/luadraw_colors.lua)、`graph3d:define_getcolor`。

- `ld.palRainbow` 是 **RGB 颜色表的列表**。
- `ld.Gray` 是单个 RGB 颜色 `{0.502,0.502,0.502}`，不是灰度调色板。
- TikZ 选项中的 `"blue"`、`"gray!50"` 是颜色字符串。Lua 的 `ld.Blue`、`ld.Gray` 是 RGB 表，不是字符串；不要直接拼接 RGB 表到 TikZ 选项中。
- **3.8**：`ld.color2rgb("blue!40!white")` 在 LuaLaTeX 中调用 xcolor，返回 `[0,1]` 范围的 `{r,g,b}`；反向转换用 `ld.rgb(rgb)`。不要把 `color2rgb` 当成独立 Lua 的颜色解析器，也不要修改它返回的表（首次结果与内部缓存共用）。
- 对应 Lua RGB 颜色名不一定由 xcolor 注册。填充可用 `color=ld.Crimson`；边线和 TikZ 字符串可先用 `ld.rgb(ld.Gold)` 转成 TikZ 颜色表达式，不直接写未定义的 `"Gold"`。
- `usepalette={palette,mode,minmax}` 的 `mode` 可为 `"x"`、`"y"`、`"z"` 或接收面片、返回数值的函数。`minmax={min,max}` 可省略，由实现推导。明确指定 `mode`，不要把它理解为任意格式选项。

```lua
local M = ld.pt3d.M
local S = ld.surface(function(u,v) return M(u,v,u*u-v*v) end,
                     -1,1,-1,1,{15,15})
local g = ld.graph3d:new{
    window3d={-1,1,-1,1,-1,1}, adjust2d=true, size={8,8}
}
g:Dfacet(S, {
    usepalette={ld.palRainbow,function(F) return ld.pt3d.isobar3d(F).z end,{-1,1}},
    edgecolor="gray", reverse=false, mode=3
})
g:Show()
```

## 8. 扩展模块

扩展通常通过 `require` 注册到 `ld` 或图形类；不能假定每个 `require` 都返回独立 API 表。下面的多面体模块明确返回 `poly`。

### 8.1 装饰：luadraw_decorations

来源：[实现](../luadraw-v3.8/files/extensions/luadraw_decorations.lua)、[手册](../luadraw-v3.8/doc/src/body-en/luadraw-doc-en-Ext-decorations.tex)。

```lua
require 'luadraw_decorations'
g:Dpolyline({Z(0,0),Z(2,1)}, {
    close=false, draw_options="blue", label="$s$", node_options="above"
})
```

加载后才有这种 `g:Dpolyline(L,options)` 命名表形式；原位置参数形式仍可用。字段包括 `close`、`draw_options`、`label`、`anchor1d`、`anchor`、`dir`、`node_options`、`clip`。**实现用 `options.clip or nil`，所以表形式的 `clip=false` 会退回默认窗口裁剪**；需要明确关闭裁剪时用位置参数形式 `g:Dpolyline(L,false,"blue",false)`。

**3.7** 增强直角标记：`g:Dangle3d(B,A,C,options)`。字段包括 `radius=0.25`、`sector_options=""`、`arc_options=""`、`label=""`、`node_options=""`、`clip=false`。其中 `sector_options` 控制平行四边形填充，`arc_options` 控制折线。原核心形式 `g:Dangle3d(B,A,C,r,draw_options,clip)` 仍有效。

### 8.2 多面体：luadraw_polyhedrons

来源：[实现](../luadraw-v3.8/files/extensions/luadraw_polyhedrons.lua)。

```lua
local poly = require 'luadraw_polyhedrons'
local P = poly.cube(ld.pt3d.Origin,ld.pt3d.M(1,1,1))
g:Dpoly(P,{color="orange"})
```

| 调用 | 说明 |
|---|---|
| `poly.tetrahedron(C,S,all)` | 正四面体 |
| `poly.cube(C,S,all)` | 正方体 |
| `poly.octahedron(C,S,all)` | 正八面体 |
| `poly.dodecahedron(C,S,all)` | 正十二面体 |
| `poly.icosahedron(C,S,all)` | 正二十面体 |

`C` 是中心，`S` 是一个 **3D 顶点**，不是尺寸数值。省略 `all` 返回多面体；`all=true` 还依次返回顶点、边点列、面片列表。

### 8.3 凸多面体展开：luadraw_cvx_polyhedra_nets

来源：[实现](../luadraw-v3.8/files/extensions/luadraw_cvx_polyhedra_nets.lua)。先执行 `require 'luadraw_cvx_polyhedra_nets'`。

| 调用 | 说明 |
|---|---|
| `ld.unfold_polyhedron(P,options)` | 展开凸多面体；字段有 `opening`（`0..1`）、`root`（起始面编号）、`to2d`、`tabs`、`tabs_wd`、`tabs_lg`、`rotate` |
| `ld.unfold_tree(tree,factor,num)` | 按展开树和开度计算；`num` 可指定面编号 |

这两个函数属于扩展，不能未加载就调用。动画需要调用方按帧改变开度，不是函数自动生成动画。

### 8.4 球面几何：luadraw_spherical

来源：[实现](../luadraw-v3.8/files/extensions/luadraw_spherical.lua)、[手册](../luadraw-v3.8/doc/src/body-en/luadraw-doc-en-Ext-spherical.tex)。先执行 `require 'luadraw_spherical'`。

| 调用 | 说明 |
|---|---|
| `g:Define_sphere(args)` | 只有一个命名表；`center`、`radius` 指定球。初始原点、半径 `3`、颜色 `"orange"`；`back/inside/front` 初始均为 `true`，后续未指定字段保留球状态 |
| `g:DSaxes(O,args)` | 经过 3D 点 `O` 的轴；可设 `legend`、`labels`，以及球面线条选项 |
| `g:DSplane({A,n},options)` | `A` 是平面上一点，`n` 是法向量。**3.8** 可设 `fill="blue"`、`fillopacity=0.4`，默认 `fill=""` 不填充，`fillopacity=1`；随后用 `g:Dspherical()` 绘制 |
| `g:DSfacet(facet,options)` | 球面面片；`fill=""`、`fillopacity=0.3`，另有 `style/color/width/opacity/hidden` |
| `g:DSregion(L,options)` | 球面封闭曲线围成的区域，基本样式同上 |
| `g:Split_facet(facet,sph)` | **3.6**；返回可见和隐藏部分的 3D 路径 |
| `g:Split_region(L,sph,dir)` | **3.6**；返回可见路径、隐藏路径及隐藏部分端点信息 |
| `ld.smidpoint(A,B,x,sph)` | 端点投影到球面后，将线性插值再投影；`x` 必须提供，范围 `0..1`；不是等弧长参数化 |
| `ld.sbarycenter(dotlist,sph)` | `dotlist` 按点、权重交替，如 `{A,1,B,2}`；加权重心再投影 |
| `g:Dspherical()` | 输出已加入球面场景的元素，之后再 `g:Show()` |
| `g:Dhalf_sphere(O,r,dir1,options)` | **3.7**；半球，方向向量 `dir1` |
| `g:Dquater_sphere(O,r,dir1,dir2,options)` | **3.7**；四分之一球，方向向量正交；保留实现中的 `quater` 拼写 |
| `g:Deighth_sphere(O,r,dir1,dir2,dir3,options)` | **3.7**；八分之一球，三个方向两两正交 |

`sph={center,radius}` 可省略，省略时使用当前球；**3.6** 扩展了许多全局球面函数的这一参数。`DSfacet/DSregion` 的 **3.6 新字段 `front={}`、`back={}` 是接收路径的输出表**，不是 `Define_sphere` 中的布尔显示开关。多个绘制方法也增加了标签选项，具体字段见对应扩展方法，不要跨方法套用。

三个部分球方法默认 `color="white"`、`mode=ld.mShaded`、`outline=false`，可设 `opacity`、`edgestyle`、`hiddenstyle`、`edgecolor`、`edgewidth`；透明度与边样式默认沿用当前属性。

3.8 给 `Define_sphere` 和这三个部分球方法加了 `gradient`：`false` 用纯色填球面，`true` 用球面渐变。`Define_sphere` 操作当前球，未指定时保留其状态；部分球的 `gradient` 不会改变平面截面的填色。

### 8.5 PovRay：luadraw_povray

来源：[实现](../luadraw-v3.8/files/extensions/luadraw_povray.lua)、[手册](../luadraw-v3.8/doc/src/body-en/luadraw-doc-en-Ext-povray.tex)。先执行 `require 'luadraw_povray'`。

| 调用 | 说明 |
|---|---|
| `g:Pov_new(options)` | 初始化场景；可设置 `pov_cmd`、`imagescale`、`shadow`、`include` 等 |
| `g:Pov_facet(F,options)` | 面片列表或多面体；`csg` 是布尔选项，`usepalette` 是调色板配置；CSG 有几何限制，见手册 |
| `g:Pov_polyline(L,options)` | 3D 点列；可设 `close`、`width`、`arrows`；`clip` 为当前 3D 窗口的布尔裁剪开关 |
| `g:Pov_save(filename)` | 保存 POV 文件；文件名不含路径和扩展名 |
| `g:Pov_exec(filename)` | 保存并调用外部渲染器；需要安装 POV-Ray 及允许相关外部执行 |
| `g:Pov_show(filename)` | 将已渲染的 PNG 插入当前图形；之后调用 `g:Show()` |

PovRay 的材质/对象选项与 TikZ 的字符串选项不是同一种语法。

### 8.6 线性规划：luadraw_linprog

来源：[实现](../luadraw-v3.8/files/extensions/luadraw_linprog.lua)。先执行 `require 'luadraw_linprog'`。

| 调用 | 说明 |
|---|---|
| `ld.linprogSolve(constraints,x1,x2,y1,y2,objectives)` | 在矩形范围内解 2D 线性规划 |
| `ld.linprogSolve3d(constraints,x1,x2,y1,y2,z1,z2,objectives)` | 3D 版本，需要 3D 类已加载 |
| `g:DlinprogRegion(constraints,options,objectives,objectives_options)` | 绘制二维可行域与目标信息 |
| `g:DlinprogHalfPlanes(constraint,options)` | 成对传入约束与选项。如 `g:DlinprogHalfPlanes("x+y<3",{inverse=false,pattern="fill",color="blue"})`。**3.8** 默认 `inverse=true` 填非解侧，`false` 填解侧；默认 `pattern="none"` 不填。一次调用里后续约束会继承前一对的 `inverse` |

`constraints` 是约束字符串列表，例如 `{"x+y<3","x>0","y>0"}`；`objectives` 是线性表达式字符串列表，例如 `{"2*x+y"}`。不是传入任意布尔函数。

### 8.7 渐变形状：luadraw_shadedforms

来源：[实现](../luadraw-v3.8/files/extensions/luadraw_shadedforms.lua)。先执行 `require 'luadraw_shadedforms'`。

`g:Dshadedrectangle(x1,x2,y1,y2,palette,options)` 绘制着色矩形。字段包括 `grid={15,15}`、`values=function(x,y)`、`bar="none"`、`bardist=1`、`baroptions={}`、`out`。默认数值函数为 `sqrt(x*x+y*y)`。**3.6 新增 `bilinear=true`**，设为 `false` 则不对每个网格单元使用双线性渐变。

### 8.8 向量场：luadraw_fields

先 `require 'luadraw_fields'`。`ld.field(f,x1,x2,y1,y2,grid,length)` 返回线段列表：`f(x,y)` 返回 `{vx,vy}`，`grid={nx,ny}`；`length` 是最后一个位置参数。`g:Dvectorfield(f,{length=...,draw_options="->"})` 和 `g:Dgradientfield(f,options)` 则用命名字段；梯度场的 `f` 返回标量。

3.8 可用 `length="norm"` 或 `length={"norm",scale}` 保留各向量的相对长度。最长线段对应较大的网格步长乘 `scale`（默认 `1`），不是把每个原始向量直接乘 `scale`。采样全为零时源码会除以最大模 `0`；零场请勿用此模式。见 [fields 源码](../luadraw-v3.8/files/extensions/luadraw_fields.lua)。

### 8.9 双曲几何：luadraw_hyperbolicg

3.8 新扩展，用 `require 'luadraw_hyperbolicg'` 加载，普通 2D 图即可。`ld.hg_mode="plane"`（默认）对应上半平面 `Im(z)>0`，`"disc"` 对应单位圆盘内部；它是模块状态，不是 `graph:new` 选项。`ld.hg_plane2disc(z)` 和 `ld.hg_disc2plane(z)` 转换点或点列，不更改当前模式。

| 调用 | 返回值或作用 |
|---|---|
| `ld.hg_dist(A,B)`、`ld.hg_mid(A,B)` | 内点的双曲距离、双曲中点 |
| `ld.hg_line(A,B)`、`ld.hg_polyline(L,close)` | 路径；用 `g:Dpath` 绘制，或直接用 `g:Dhg_line(A,B,"blue")`、`g:Dhg_polyline(L,true,"blue")` |
| `ld.hg_triangle_angles(a,b,c)` | 三内角用弧度，和须小于 π；返回三个顶点组成的列表，无效角返回 `nil`。`0` 或 `"inf"` 表示理想顶点 |
| `ld.hg_polyreg(n,p)`、`g:Dhg_tiling(P,level,options)` | 生成正镶嵌的基本多边形（`(n-2)*(p-2)>4`），再按指定深度绘制。可用 `max_tiles` 限制图块数 |

上半平面无穷远点用字符串 `"inf"`，对应圆盘边界上的 `1`。度量函数 `hg_dist` 只用于内点；不要把理想顶点当作普通内点求距离。见 [双曲几何源码](../luadraw-v3.8/files/extensions/luadraw_hyperbolicg.lua) 和 [手册](../luadraw-v3.8/doc/src/body-en/luadraw-doc-en-Ext-hyperbolicg.tex)。

### 8.10 球棍模型：luadraw_mol

用 `[3d]` 加载 luadraw，再 `require 'luadraw_mol'`。`local mol=g:newMol(R,r)` 的两个半径分别是碳原子的参考半径和键的默认半径，两者都要给。下列 `add` 函数是闭包，用点调用，不传 `self`：

```lua
local mol = g:newMol(0.3,0.08)
mol.addAtom(A,"O")         -- 单个 3D 点；按 ld.CPK 取颜色与相对半径
mol.addAtom({B,C},"H")     -- 或传点列表；第三个参数可覆盖原子半径
mol.addBond({{A,B},{A,C}}) -- 先登记原子，键才能继承两端的颜色与半径
g:Dmol(mol)                -- TikZ 矢量图，下一步 g:Show()
```

`mol.addBond({A,B},color,r,n,v,style)` 的 `n` 可为 `1`、`2`、`3`；`v` 可指定双键所在平面的法向量。`style` 可用 `"dashed:5"` 或 `"dotted:5"`。`g:Dmol_pov(mol,opts)` 则会调用外部渲染器并插入位图，需正交投影、可用的 POV-Ray 和 `--shell-escape`。见 [球棍源码](../luadraw-v3.8/files/extensions/luadraw_mol.lua) 和 [手册](../luadraw-v3.8/doc/src/body-en/luadraw-doc-en-Ext-mol.tex)。

## 9. LaTeX 环境与输出

来源：`luadraw.sty`。使用 LuaLaTeX；纯 2D 可用 `\usepackage{luadraw}`，含 3D 则必须加载 `[3d]`。

```latex
\documentclass{article}
\usepackage[3d]{luadraw}
\begin{document}
\begin{luadraw*}{name=api-sine}
local ld = luadraw
local g = ld.graph:new{window={-3,3,-2,2},size={8,6}}
g:Daxes()
g:Dcartesian(math.sin,{x={-3,3},nbdots=80,draw_options="blue"})
g:Show()
\end{luadraw*}
\end{document}
```

| 环境选项 | 说明 |
|---|---|
| `name=名称` | 缓存文件名，不带路径和扩展名 |
| `exec=true/false` | 是否执行 Lua，默认 `true`；包选项 `noexec` 将默认值改为 `false` |
| `auto=true/false` | 当 `exec=false` 时是否自动插入已有 `.tkz`，默认 `true` |

- 随附 `.sty` 的 `luadraw` 使用 `luacode`，`luadraw*` 使用 `luacode*`；其他实现先查实际环境定义。后者不展开 TeX 宏，但 Lua 短字符串仍会解释反斜杠。前者须先考虑 TeX 如何展开正文，再判断 Lua 收到的字符串；长字符串只能避免 Lua 转义，不能阻止 TeX 展开。
- 复用缓存请用非星号 `luadraw` 配 `exec=false` 或显式 `\input`。3.7 记录的星号缓存问题在 3.8 源码中仍可见：`exec=false` 只设置非星号环境使用的两个宏，未设置 `\luaDraw@depstar`、`\luaDraw@enddepstar`。
- 单独的 `luacode*` 可以做 Lua 定义，但不代替 `luadraw` 环境的命名与缓存管理。
- `Show()` 保存的是 `.tkz`，不是原速查表所写的 `.tex`。`ld.cachedir` 是缓存目录，默认 `_luadraw/`，也可由包选项 `cachedir` 设置。
- 不使用未经实现支持的 `ld.nbimages` 作为计数接口。

## 10. 版本变化索引

版本归属按 History，名称与行为按 3.8 实现。旧文档中的错误签名不代表旧版本曾支持那些写法。

| 版本 | 新增或变化 | 本表位置 |
|---|---|---|
| 3.6 | 正星形多边形 `pq_gonreg`；History 写成 `pg_gonreg` | §5 |
| 3.6 | `parabola`、`param_path`、`splitpath` | §5 |
| 3.6 | 公切线、平行切线计算及绘制 | §3、§5 |
| 3.6 | `solve` 的 `"bisection"`，`getmatrix/getmatrix3d` | §5 |
| 3.6 | 管面 `opensection` 与 `line2tube.angle` | §5 |
| 3.6 | `BeginOnPlane` 的边框及 `tikzmatrix` | §4 |
| 3.6 | 球面外部球参数、分割路径、输出路径及标签选项 | §8.4 |
| 3.6 | `Dshadedrectangle.bilinear` | §8.7 |
| 3.7 | `poly2graph`、隐式曲面切割 `cutfacet2` | §5 |
| 3.7 | 允许 TikZ 节点的 `Dpolyline2` | §3 |
| 3.7 | 轮廓返回值增加 `hiddenside/hiddensection` | §4 |
| 3.7 | 装饰扩展增强 `Dangle3d`；新增 `Dmarkseg3d` | §4、§8.1 |
| 3.7 | `Dcut_sphere` 的截面及轮廓控制 | §4 |
| 3.7 | 部分球；History 的 `Dheighth_sphere` 实际为 `Deighth_sphere` | §8.4 |
| 3.7 | 新增反向投影 `yx/zx/zy/osi/yOx/zOx/zOy` | 下表 |
| 3.8 | 隐式曲线显式坐标网格；`inside3d`、`outside3d`；xcolor 字符串转 RGB | §3、§5、§7 |
| 3.8 | 六种球面方法的 `gradient`；`DSplane` 填充；半平面 `inverse`；向量场按模长缩放 | §4、§8.4、§8.6、§8.8 |
| 3.8 | 新增双曲几何、球棍分子模块 | §8.9、§8.10 |

投影设置采用 `graph3d:new{viewdir=值}`，相关实现为 `luadraw_graph3d.lua` 的 `calc_viewdir`：

| 3.7 新值 | 对应已有模式 | 参数形式 |
|---|---|---|
| `"yx"` / `"zx"` / `"zy"` | `"xy"` / `"xz"` / `"yz"` 的对称斜投影 | `viewdir={"yx",k,alpha}`，或相应模式名；`k` 为缩短系数，`alpha` 为度数 |
| `"osi"` | `"iso"` 的对称等轴测投影 | `viewdir="osi"` |
| `"yOx"` / `"zOx"` / `"zOy"` | `"xOy"` / `"xOz"` / `"yOz"` 的反面正投影 | 直接使用模式字符串 |

选项没有跨方法统一含义：`fill` 在 TikZ 字符串里是填充样式，在球面方法中是颜色字符串；`front/back` 可为布尔值或输出表；`clip` 在 2D 可为矩形，在多数 3D 方法中是布尔值。调用前先查对应方法，不使用所谓通用选项表推断支持范围。
