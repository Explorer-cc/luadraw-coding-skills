# Luadraw 代码风格与实战技巧

> **用户指定了 Luadraw 版本，就以该版本为准；未指定时，以文档实际加载的宏包为准。** 接口名称、签名、默认值和行为都要查目标版本的源码和配套手册。本文的作图方法不限定版本，示例也不能证明其他版本兼容。
> 文中的 `luadraw-v3.8/` 指仓库快照 `luadraw-practice/luadraw-v3.8/`。其中的 `files/`（含 `extensions/`）和 `doc/src/body-en/` 分别是本文引用的 v3.8 源码和英文手册源码。
> [语料库索引](../corpus/README.md) 分别列出 v3.8 官方手册摘录和第三方示例。官方示例按名称查找；社区示例中的辅助函数、补丁和选项不能当作库的接口约定。

## 1. Agent 八荣八耻

以暗猜接口为耻，以认真查阅为荣。
以模糊执行为耻，以寻求确认为荣。
以盲想业务为耻，以人类确认为荣。
**以创造接口为耻，以复用现有为荣。**
以跳过验证为耻，以主动测试为荣。
以破坏架构为耻，以遵循规范为荣。
以假装理解为耻，以诚实无知为荣。
以盲目修改为耻，以谨慎重构为荣。

> 工程取向一句话：**以简化、复用代码为荣，以过度设计、自己造轮子为耻**。以下全部章节都是这条的展开。

## 2. 参考代码示例（语料导读）

| 目录 | 内容 | 用法 |
| --- | --- | --- |
| `corpus/luadraw-doc-en/` | v3.8 英文手册中的 `demo`、`Luacode` 和 `TeXcode` 代码块 | 按示例名（如 `torus.tex`）或函数名检索，结合手册上下文阅读。`module-luadraw-doc2d-en-section-81.lua` 是向量场的教学实现，不是安装包中的扩展。 |
| `corpus/luadraw-doc-history/` | 正文与现版不同的旧手册示例 | 对照两个目录中的同名文件。 |
| `corpus/stackexchange/` | TeX Stack Exchange 回答的第三方快照 | `a<回答>-q<问题>-s<票数>-b<代码块>.tex`，可按票数找高票回答。 |
| `corpus/github-discussions/` | GitHub Discussions 讨论的第三方快照 | `d<讨论串>-<标题>-c<评论>-b<代码块>.tex`，可据此定位原帖。 |

入门路线建议：`champ.tex`（2D 骨架）→ `orthocentre.tex`（几何构造）→ `corpus/luadraw-doc-en/torus.tex`（rotcurve+addWall，渲染路线决策的浓缩）→ `d137-*-c14894434-b1.tex`（多视图+GIF）。

官方手册呈现示例的规范（写文档时照抄）：代码用 minted 列出 + 图 + `\captionof{figure}` + `\label`；API 描述固定为"签名行（可选参数 `[...]`）→ 逐选项 `option=default` → 返回值形状"；陷阱用加粗 **WARNING/Caution/NB** 段。

### 2.1 v3.8 快照中的 API 用法

快照中的签名和选项见 **[v3.8 API 参考](../skills/luadraw-coding/references/06-version-3.8.md)**。下文按用途整理，版本清单见 `luadraw-v3.8/doc/src/body-en/luadraw-doc-en-History.tex` 的 Version 3.6 至 Version 3.8 各节。

- **复用新增的 2D 几何工具（3.6）。** `ld.parabola(A,B,C)` 返回从 A 经 B 到 C 的贝塞尔**路径**，不是可调用的插值函数：直接交给 `g:Dpath`，需要参数函数时再用 `ld.param_path`（`luadraw-v3.8/files/luadraw_curves.lua`，`parabola`、`param_path`）。`ld.splitpath` 在指定点拆分路径；`ld.common_tangent` / `ld.parallel_tangent` 及绘制方法 `g:Dcommon_tangent` / `g:Dparallel_tangent` 可替代自写的切线求解器（`luadraw_lines.lua`、`luadraw_graph.lua`）。正星形多边形函数实际叫 **`ld.pq_gonreg`**，不是历史记录中的 `pg_gonreg`（`luadraw_lines.lua`，`pq_gonreg`）。
- **数值求解与仿射映射（3.6）。** 二分法写成 `ld.solve(f,a,b,nil,"bisection")`，方法名在第五个参数，不占用细分数的位置（`luadraw-v3.8/files/luadraw_real.lua`，`solve`）。`ld.getmatrix` 将源三角形映到目标三角形，源三点不能共线；`ld.getmatrix3d` 对四面体做同样的映射，源四点不能共面（`luadraw_matrix.lua`，`getmatrix`；`luadraw_matrix3d.lua`，`getmatrix3d`）。
- **开口管道与平面绘图（3.6）。** `ld.section2tube` / `ld.line2tube` 的 `opensection=true` 不连接截面首尾，形成侧向开口；它与控制端盖的 `hollow` 不同。`line2tube` 还接受 `angle={起始角,终止角}`，单位为度（`luadraw-v3.8/files/luadraw_build3d.lua`，这两个函数）。`g:BeginOnPlane` 新增 `border`、`border_options`、`tikzmatrix`；实现默认 `border=false`、`tikzmatrix=true`，且 `lowlevel=true` 会强制启用 `tikzmatrix`（`luadraw_graph3d.lua`，`BeginOnPlane`）。
- **渐变与球面路径（3.6）。** `g:Dshadedrectangle` 默认 `bilinear=true`，需加载 `\usetikzlibrary{shadings}`；用 `bilinear=false` 可改为每格单色填充（`luadraw-v3.8/files/extensions/luadraw_shadedforms.lua`，`Dshadedrectangle`；手册 `luadraw-doc-en-Ext-shadedforms.tex`）。球面模块新增 `Split_facet` / `Split_region`，以及 `DSfacet` / `DSregion` 的 `front` / `back` 输出表，用于取得可见与隐藏部分的边界路径。许多球面计算函数还可显式指定球，但参数位置须逐个查签名。
- **TikZ 节点连线与邻接数据（3.7）。** `g:Dpolyline2` 的点列可混用复数与 `"(A.south)"` 这样的节点字符串；节点由 TikZ 稍后解析，Luadraw 无法对这种点列做数值裁剪（`luadraw-v3.8/files/luadraw_graph.lua`，`Dpolyline2`）。`ld.poly2graph(P,"facet")`（默认）或 `"vertex"` 返回邻接数据，这是图论中的图，不是绘图对象（`luadraw_build3d.lua`，`poly2graph`）。
- **隐式曲面裁剪与反向视图（3.7）。** `ld.cutfacet2(F,f,">")` 的设计用途是按 `f(x,y,z)=0` 裁剪，返回所选部分及另一部分的面片列表；它不是通用网格布尔运算。手册要求 `f` 连续，且在每条边上至多变号一次。**v3.8 仍有此缺陷：** 内部求解器在中点函数值恰好为零时没有停止，连平面裁剪也可能返回落在错误一侧的点。平面裁剪应使用 `ld.cutfacet`；限制见 [v3.8 API 参考](../skills/luadraw-coding/references/06-version-3.8.md)（`luadraw-v3.8/files/luadraw_build3d.lua`，`cutfacet2` 及内部 `solve`；手册 `luadraw-doc3d-en-section-4-Faceted-Solids.tex` 的 Cutting a solid 一节）。新增投影名 `"yx"`、`"zx"`、`"zy"`、`"osi"`、`"yOx"`、`"zOx"`、`"zOy"`，无需手动反转坐标轴（`luadraw_graph3d.lua`，`perspective`、`Setviewdir`）。
- **3D 标注与轮廓（3.7）。** 核心方法 `g:Dmarkseg3d` 可给空间线段加刻痕；加载 `luadraw_decorations` 后，`g:Dangle3d` 新增选项表形式，可画直角平行四边形并加标签，同时保留旧的位置参数形式（`luadraw-v3.8/files/luadraw_graph3d.lua`，`Dmarkseg3d`；`extensions/luadraw_decorations.lua`，`Dangle3d`）。`Cylinder_outline`、`Cone_outline`、`Frustum_outline` 新增 `hiddenside`、`hiddensection` 字段；不要假定所有轮廓方法都返回相同结构（`luadraw_frustum_and_co.lua`，这三个方法）。
- **部分球体（3.7）。** 加载 `luadraw_spherical` 后可用 `Dhalf_sphere`、**`Dquater_sphere`**（实现保留此拼写）和 **`Deighth_sphere`**；历史记录的 `Dheighth_sphere` 是拼写错误，不要据此调用（`luadraw-v3.8/files/extensions/luadraw_spherical.lua`，这三个方法）。`Dcut_sphere` 新增 `section`、`section_options`、`outline`；实现默认 `section=false`、`outline=false`，不是历史记录写的 `section=""`（`luadraw_frustum_and_co.lua`，`Dcut_sphere`）。

**v3.8 新增用法**（`luadraw.sty` 标注 `2026/12/06 version 3.8`）：

- 双曲几何：加载 `luadraw_hyperbolicg` 后用 `g:Dhg_line(A,B)` 画测地线。`ld.hg_mode` 默认为 `"plane"`，点须在上半平面内；改用单位圆盘内的点时设为 `"disc"`。画分子球棍模型时，先启用 `3d` 包选项，加载 `luadraw_mol`，用 `g:newMol(0.4,0.1)` 建模，再用 `g:Dmol(model)` 绘制。
- 非均匀网格：例如 `local mesh={{-2,-1,0,2},{-2,0,1,2}}`。求隐式曲线用 `ld.implicit(f,mesh)`，直接绘制用 `g:Dimplicit(f,{grid=mesh})`。`luadraw_fields` 的向量场和梯度场可设 `length="norm"` 以保留模长比例，或用 `length={"norm",0.7}` 同时缩放箭头；`ld.field` 把该值作为最后一个位置参数。若所有采样向量均为零，应避免此模式，因为实现会除以采样模长的最大值。
- 判断位置：`P` 必须是面片朝外的凸多面体或对应的面片列表。`ld.inside3d(S,P)` 按 `P` 的各面检查半空间；`ld.outside3d(S,P)` 检查裁剪后是否还剩 `S` 的面片。两者并非互补，也不能用于判断任意两个实体的体积是否相交。
- 颜色和球面：在 LuaLaTeX 中，`ld.color2rgb("red!50!blue")` 返回 xcolor 颜色的 RGB 分量。`Dsphere`、`Dcut_sphere`、`Define_sphere`、`Dhalf_sphere`、`Dquater_sphere` 和 `Deighth_sphere` 可用 `gradient=false` 改为平涂。`g:DSplane(P,{fill="blue",fillopacity=0.3})` 填充平面，不改变交线开关。
- 线性规划：`luadraw_linprog` 的 `DlinprogHalfPlanes` 初始按 `inverse=true` 填充不可行侧，设为 `false` 则填充可行侧。同一次调用中，后续约束未指定 `inverse` 时沿用上一组设置。

改写第三方示例时，先查库里是否已有同等功能，再决定要不要复制其中的辅助函数。

## 3. 固定骨架模板

按这个顺序组织代码：给图命名，声明局部别名，创建图对象，定义数学函数，计算几何数据，按遮挡顺序绘制，最后显示或保存。

```latex
\documentclass[border=5pt]{standalone}% 使用 LuaLaTeX 编译
\usepackage[svgnames]{xcolor}
\usepackage[3d]{luadraw}% 画二维图时可省略 3d
\usepackage{fourier-otf}
% 改写他人代码时，在这里注明来源（Source）、作者（Posted by）和许可证（License）。
\begin{document}
\begin{luadraw}{name=saddle-surface}
local ld = luadraw
local g = ld.graph3d:new{window3d={-1,1,-1,1,-1,1},size={10,10},viewdir={30,60}}
local f = function(u,v) return ld.pt3d.M(u,v,u*v) end
local S = ld.surface(f,-1,1,-1,1,{12,12})
g:Dboxaxes3d{grid=true}
g:Dfacet(S, {usepalette={ld.palRainbow,"z"}})
g:Show()
\end{luadraw}
\end{document}
```

- 构造器只吃一个 options 表；`g` 以外的图对象用语义名（`graphview`，见 `corpus/github-discussions/d053-*-c14203101-b1.tex:12`）。
- **环境执行与文件复用**（`luadraw-v3.8/files/luadraw.sty`，`exec` / `auto` 键及环境定义）：默认 `exec=true`，**每次编译都执行 Lua**，并在执行前删除同名旧 `.tkz` 文件，不检测源码是否变化。先用 `g:Show()` 或 `g:Save()` 生成文件，再用 `\begin{luadraw}{name=x,exec=false}` 跳过 Lua；此时默认 `auto=true` 会载入已保存的文件。`exec=false,auto=false` 则既不执行也不载入。`auto=false` 不会阻止 `exec=true` 执行，也不保护外部生成的副产物。包选项 `noexec` 修改执行默认值，单个环境可用 `exec=true` 覆盖。
- **复用星号环境的输出：** v3.8 的 `luadraw.sty` 在跳过执行时只定义不带星号的辅助宏，而 `luadraw*` 会调用带星号的宏。要复用已有文件，请用不带星号的 `luadraw` 配 `exec=false`，或显式 `\input{_luadraw/name.tkz}`（目录随 `cachedir` 调整）。
- **图对象选项，不是环境选项：** `margin={top,right,bottom,left}`（单位 cm，单个数字表示四边相同）和 `bbox` 应写在 `ld.graph:new{...}` / `ld.graph3d:new{...}` 中。实现默认四边各 0.5 cm、`bbox=true`；`bbox=false` 不强制设置 TikZ 包围盒，但不会取消 Luadraw 的窗口裁剪。边距顺序以实现为准，不照搬手册中不一致的文字（`luadraw-v3.8/files/luadraw_base.lua`，`new`；手册 Introduction 的构造器选项）。
- **环境变体：** `luadraw` 使用 `luacode`，允许 `\shortcuts` 等 TeX 宏展开；`luadraw*` 使用 `luacode*`，避免 TeX 展开 Lua 正文。星号**不表示去掉 `tikzpicture` 外壳**（`luadraw-v3.8/files/luadraw.sty`，环境定义；手册 Introduction 的星号环境说明）。`g:Show()` 显示并保存，`g:Save()` 只保存；同一块内可重建 `g`，配合 `g:Savetofile` 输出多图（`a749232-q432511-s05-b1.tex:26-40`）。
- 动画示例需加载 `\usepackage{animate}`。`nbimages` 和 `makeframe` 由示例定义，供 TeX 宏调用，不是 Luadraw 内置接口。不随帧变化的几何量在 `makeframe(k)` 之外算好；帧内只更新变化的部分，送出本帧后清空画布。

```latex
\begin{luacode*}
local ld = luadraw
ld.nbimages = 36
local g = ld.graph:new{window={-2,2,-2,2}}
function ld.makeframe(k)
    g:Ddots({ld.cpx.Z(math.cos(2*math.pi*k/36),math.sin(2*math.pi*k/36))})
    g:Sendtotex()
    g:Cleargraph()
end
\end{luacode*}
\newcommand*{\nb}{\directlua{tex.print(luadraw.nbimages)}}%
\newcommand*{\makeframe}[1]{\directlua{luadraw.makeframe(#1)}}%
\begin{animateinline}[poster=first,controls,loop]{6}
\multiframe{\nb}{ik=1+1}{\makeframe{\ik}}%
\end{animateinline}
```

## 4. 开场白（shortcuts）样式

每个环境开头，按需取用、不多不少：

```lua
local ld = luadraw                    -- 命名空间别名，永远第一个
local cpx, pt3d = ld.cpx, ld.pt3d     -- 类
local Z, i = cpx.Z, cpx.I             -- 2D 用
local M, Mc, Ms = pt3d.M, pt3d.Mc, pt3d.Ms
local Origin, vecI, vecJ, vecK = pt3d.Origin, pt3d.vecI, pt3d.vecJ, pt3d.vecK
local cos, sin, sqrt, pi = math.cos, math.sin, math.sqrt, math.pi  -- 用到的 math.* 全部在此 local
```

- **正文零 `math.`**：凡用到的 `math.*` 函数/常量（cos/sin/tan/sqrt/exp/log/abs/pi…）一律在开场白先 local，正文直接用短名，避免满屏 `math.` 前缀。
- 3D 标准开头三件套（`Linejoin("round")` 几乎必设）：`g:Linejoin("round"); g:Linewidth(n); ld.Hiddenlinestyle = "dashed"`（见 `corpus/stackexchange/a763385-q691984-s05-b1.tex:61-63`）。
- 重复出现时可在**未加星的 `luadraw` 环境**中用 TeX 宏 `\shortcuts` 复用：`corpus/github-discussions/d243-*-c16843523-b2.tex:7-11`；跨 luacode/luadraw 的全局数据挂 `luadraw.` 命名空间（`luadraw.nbimages`、`luadraw.param`）。

## 5. 状态管理（保存/恢复）

**保存状态的调用应与恢复调用配对，打开作用域的调用应与关闭调用配对。** 输出方法 `g:Save()` 只写图形文件，不属于这条规则：

| 开                                                | 关                                      | 保护范围                 |
| ------------------------------------------------- | --------------------------------------- | ------------------------ |
| `g:Saveattr([scope_options])`                   | `g:Restoreattr()`                     | 视图 + 绘制属性          |
| `g:Savematrix()` | `g:Restorematrix()` | 变换矩阵；在 3D 图对象上同时保存、恢复 2D 和 3D 矩阵。 |
| `g:Beginclip(path)`                             | `g:Endclip()`                         | 裁剪                     |
| `g:BeginOnPlane(...)` / `g:Beginlogview(...)` | `g:EndOnPlane()` / `g:Endlogview()` | 平面/对数坐标            |

衍生模式：

- **独立子图**：`tangent_from.tex` 为四个二维窗口分别执行 `Saveattr → Viewport → Coordsystem → draw → Restoreattr`。三维子图还可用 `g:Setviewdir(...)` 更换投影。
- **并排两图用 `g:Shift`，不用视口**：两幅图并排只需 `g:Shift(-4)` / `g:Shift(8)`（需要时再 `g:IDmatrix3d()` 复位）。`Saveattr → Viewport → Coordsystem → Restoreattr` 留给真正独立的面板（窗口或视角不同）；两个并排面板用它，只会多出一对必须配对的状态和一套坐标系。
- **局部换视角不换窗**：`draw(theta,phi)` 参数化局部函数 + `g:Shift3d(-重心)`（换 viewdir 是绕原点转，先居中）：`corpus/github-discussions/d137-*-c15051622-b1.tex:14-39`。
- **多视图批量导出**：循环内 `g:Savetofile(basename..k..".tkz"); g:Cleargraph()`，正文 `\input`：`corpus/github-discussions/d137-*-c14894434-b1.tex:37-41`（附 GIF 命令 `convert -delay 20 -loop 0 -density 300 -scale 50% in.pdf out.gif`）。
- 矩阵用完复位 `g:IDmatrix()` / `g:IDmatrix3d()`；`Shift` 排版子图后逐次复位（`d311-*-c18076867-b1.tex:18-38` 的 `g:Shift3d(3*vecJ)` 连跳）。

## 6. 代码风格约定（代码样式设计）

> 以下是示例的写作约定，不是宏包要求。

### 6.1 选项与参数设计

- **不写默认值**：只传与默认不同的项。`g:Dfacet(S,{mode=ld.mShadedOnly})` 而非把 `contrast=1, twoside=true, opacity=1` 全抄一遍；对比 `corpus/luadraw-doc-en/Dcontour.tex`（只写 `view/colors` 两项）。
- **默认值要逐个方法查目标版本的手册和源码，不能凭经验、记忆或示例判断。** 无论是按默认值省略选项，还是认为必须显式设置，都要读该方法处理 `args` 的代码和对应的手册小节。规则：
  - 默认值按方法逐个读取，不能把一个方法的默认值搬到另一个方法，也不能沿用上个项目的印象。
  - 方法头部注释与代码不一致时，以代码为准。`luadraw-v3.8/files/luadraw_graph3d.lua` 的 `addFacet` 头注释仍写 `hiddenstyle="dotted"`、`twoside=false`，但函数体用 `args.hiddenstyle or ld.Hiddenlinestyle`，并在省略时设置 `twoside=true`。
  - 默认值可能是会被改动的全局量。`ld.Hiddenlinestyle` 初始为 `"dotted"`，`ld.Hiddenlines=false`、`ld.Hiddenlinescale=2/3`（`luadraw-v3.8/files/luadraw_graph3d.lua`，全局初始化）；`luadraw_spherical.lua` 会临时重设线型，使用前应确认文档或扩展是否改过它。
  - 本文数值只说明相应 v3.8 方法，不是通用默认值表；每次仍应查对应实现。
  - 查不到默认值时，显式传入该选项，或询问用户，不要假设。
  - 使用 `args.hiddenstyle or ld.Hiddenlinestyle` 的方法中，逐次设置的 `hiddenstyle` 会覆盖全局默认值，不会与它互相抵消。共用线型可全局设置，局部例外再显式传入。
- **两层选项**：结构选项进 Lua 表 `{t={t1,t2}, nbdots=40}`；TikZ 外观进字符串 `"red, line width=0.8pt"`（字段名固定 `draw_options`，反斜杠双写 `"\\draw"`）。
- **nil 即保持当前值**：`g:Lineoptions(nil,"red",8)` 只改色；nil 也是可选参数的哨兵（`x = x or 默认`）。
- `g:Lineoptions(nil,"red",8)`等全局切换样式的命令不要频繁使用，如果需要使用的次数较少，把绘制的样式写入绘制命令内，而不是在正文中反复切换全局的样式。
- **`out=` 惯用法**：绘制方法把计算副产品带回：`g:DScircle(P,{out=ends}); local A,B = table.unpack(ends)`（`corpus/stackexchange/a762276-q762274-s09-b2.tex:17-21`）。
- **单位**：线宽 ×0.1pt（`8` = 0.8pt）；高层角度一律度；长度 cm。
- **线宽优先用 TikZ 简写**：`ultra thin`（0.1 pt）、`very thin`（0.2 pt）、`thin`（0.4 pt）、`semithick`（0.6 pt）、`thick`（0.8 pt）、`very thick`（1.2 pt）、`ultra thick`（1.6 pt）。需要介于两档之间的粗细时再用数值，例如 `line width=0.7pt`。
- **面片绘制六种模式**（`luadraw-v3.8/files/luadraw_graph3d.lua`，`ld.m*` 常量）：`mWireframe(0)` 只画棱，`mFlat(1)/mFlatHidden(2)` 平涂，`mShaded(3)/mShadedHidden(4)` 明暗加棱，`mShadedOnly(5)` 只画明暗面。`Dfacet` 默认 mode 3、`contrast=1`、`twoside=true`、`opacity=1`、`backcull=false`，其中模式 1/2、3/4 分别等效。隐藏棱的模式区别属于 `Dpoly`；`edge=true` 等场景元素选项属于 `addFacet` / `addPoly`，不是所有面片方法通用。复制 `edgecolor`、`edgewidth`、`edgestyle`、`hiddencolor` 或 `hiddenstyle` 前应查具体方法。
- **图元专用模式：** `ld.mGrid=1`（柱、球、锥的网格）和 `ld.mBorder=2`（球的轮廓）独立于上述六种面片模式（`luadraw-v3.8/files/luadraw_graph3d.lua`，常量）。`g:Dsphere(O,R,{mode=ld.mBorder,...})` 得到可填充的外形；支持该选项的方法可用 `hiddenstyle="noline"` 取消隐藏棱，如 `Dedges`、`Dcylinder`、`Dcone`。历史示例：`d238-*-c16527526-b1.tex:17`。
- 标签字号全局一次设：`g:Labelsize("footnotesize")`（可空串复原），比逐标签 `node_options` 加 size 干净（`a762950-q729190-s05-b2.tex:16`）。
- **标签锚定参数**：`anchor1d=t∈[0,1]` 沿线段/弧按比例放标签（`Dseg3d({A,B},{label="$d$",anchor1d=0.5})`）、`anchor2d=Z(x,y)` 曲线上取点锚定、`dist=` 径向距离、`dir={u,v}` 标签平面基向——几何标注三件套（`a764335-q386030-s04-b1.tex:41-46` 集中示范）；`g:Arrows("->")` 全局箭头样式 + `arrowscale=0.75` 缩放（`d054-*-c14222106-b1.tex:16-17`）。

### 6.2 分层设计：计算与绘制分离，复用优先于造轮子

- `ld.*` 纯数学层（`ld.solve/interD*/proj3d/cutfacet/odesolve/...`）不吃图对象；`g:D*` 薄绘制层。**动手前先翻手册找现成函数**；确无再自己写（需要先用ask方法询问用户，并给出**非造轮子不可**的理由，同时给出造轮子的思路和用户一起探讨）。
- 新的可复用能力按同构两层设计：`ld.foo`（算，独立于图）+ `graph/graph3d:Dfoo`（画）。标准范本：`luadraw-v3.8/files/extensions/luadraw_fields.lua`（`ld.field` + `graph:Dvectorfield`）。
- 方法体内部一律 `self:Dxxx(...)` 而非 `g:`；参数兜底 `args = args or {}`、`options.visibletrace = options.visibletrace or ""`。
- 挂在 `luadraw.` 命名空间下供全文档复用：`function luadraw.create_stacks(...)`（`corpus/stackexchange/a763040-q715320-s06-b1.tex`）、`luadraw.param/luadraw.x1t` 传参给 luadraw 环境（`d346-*-c18664344-b1.tex:22-33`）。
- **覆写/增强已有方法时保留旧引用**（装饰器式包装）：`local old = ld.graph3d.Dsphere; function ld.graph3d:Dsphere(...) ... old(self,...) end`（`d276-*-c17211790-b1.tex:16-20`）。
- 输入规范化而非报错：`if pt3d.isPoint3d(L[1]) then L = {L} end`；防御性早退 `if (L==nil) or (type(L)~="table") then return end`（`d057-*-c14247256-b1.tex:23`）；可选实参双签名判 `if not pt3d.isPoint3d(H) then H = V; V = H-B end`（`d294-*-c17686075-b1.tex:41-43`）。

### 6.3 数值样式

- 自选尺寸尽量取 0.5 的整倍数，例如 `window={-5,5,-5,5}`、`size={10,10}`、半径 `2.5`。几何关系或排版另有需要时不必凑整，例如标注间距可以取 `dist=0.25`。
- **角度取 5 的倍数**：`viewdir={30,60}`、`rotate3d(...,15/20/45/90,...)`、`theta=50*ld.deg`；微调才用 22.5 这类值。
- **角度换算一律 `ld.deg`/`ld.rad`**：`Mc(3, t*ld.deg, ...)` 度→弧度；`angle*ld.rad` 弧度→度（`a766258-q586948-s06-b1.tex:16` 的 `70*ld.deg`）。绝不手写 `*math.pi/180`。
- 数值微分标准式：`local h = 1e-6; (f(x+h)-f(x-h))/(2*h)`；二阶 `(f(x+h)+f(x-h)-2*f(x))/h^2`。
- 求根后必兜 nil：`local T = ld.solve(f,a,b); if T == nil then T = {} end`。

### 6.4 组织与封装样式

- 调用逗号后不加空格：`g:Dpolyline(L,true,"red")`；同族短语句用 `;` 串联：`g:Ddots(S,"Crimson"); g:Dlabel(...)`。
- `(text, anchor, options)` 三元组按行排，一条 `g:Dlabel3d` 装下全部标签。
- **不要给单个 luadraw 调用套局部封装**：`local label = function(text,P,pos) g:Dlabel3d(text,P,{pos=pos,node_options="..."}) end` 既遮住了 API，又破坏整份代码统一的调用风格，还一行没省：把三元组直接交给一条 `g:Dlabel3d`，公共节点样式放进 `pictureoptions`。
- **(对象, 选项) 对收集进表再 `table.unpack`**：交替插入面片表与选项表，最后 `g:Dmixfacet(table.unpack(list))`——逐面着色/魔方/scene 通用（`corpus/stackexchange/a748904-q161588-s07-b1.tex:20-26`）。
- **scene 元素增量收集**：`g:add*` 有返回值，`table.insert(scene, g:addPoly(...))` 边建边收，条件元素 `if construction then table.insert(scene, ...) end` 开关化，收尾 `g:Dscene3d(table.unpack(scene))`（`a765117-q53276-s07-b1.tex:35-38,103-105`）。
- **顶部调参区**集中视觉开关：`local c = 1 -- contrast`、`local bc = true -- backculling`、`local construction = true -- Construction lines or not`（`corpus/stackexchange/a765117-q53276-s07-b1.tex:18-20`）。
- **参数化局部函数复用整图，但有门槛**：`draw_box(alpha,beta)`、`plot_hyperbola(opt,angle,...)` 默认参数 `x = x or ...`，定义一次多处调用（`d297-*-c17850496-b1.tex:15-27`）；嵌套局部函数（外层管平移定位、内层管单元细节）如 `Dcrossing` 内嵌 `Dcorner`（`a755346-q755343-s08-b1.tex:15-32`）。**门槛：要画三个及以上才封装；只有两个就把两块直接写出来，此时的封装只会把逻辑从调用处搬走。**
- **目标是代码足够短、可读性强，避免无效封装和过度封装**：只有当文件因此变短、调用处仍然好读时，封装才成立。省不了几行、遮住 API 调用、要靠回调或闭包才能工作、使用不足三次的封装，都通不过这个检验，直接内联。
- **封装的参数是数据，不是行为**：好的 helper 接收"变化的那个量"（`drawScene(solid)`），只读参数和开场白 local，只做一件事。坏的 helper 接收回调（`draw_common(shape)`），通过闭包捕获 `g`、`O`、`C`、`d`、`cube` 等一堆外层变量，先画盒子、坐标轴、尺寸、文字，最后才调用回调。参数若是"会画图的函数"，结构就是错的：直接内联，或把公共部分和变化部分拆开。
- **声明场景，不要脚本式作画**：先把几何定义成数据（`P`、`C`、`S`、`ld.facetedges(P)`），再交给渲染层（`Dscene3d` 配 `addPoly`/`addPolyline`，或 `Classifyfacet` 加有序 `Dfacet`），遮挡由库负责：`Classifyfacet` 负责拆面，顺序只是"后面 → 内部 → 前面"，不是手调的一串调用。手算标注偏移（`O+(5*d/6)*vecI+d*vecJ+(d/2)*vecK`）、对整个场景 `Rotate3d`、把包住物体的整个实体一次画完再画里面的东西，都是脚本式作画的信号。
- **只画被要求的内容**：没要求就不加坐标轴、尺寸箭头、图注或标注层；每多一层都会带来自己的 helper、偏移和状态。短小的玻璃盒脚本（skill 里的 `examples/glass-box-3d.tex`）是范本：几行数据定义，每张图一次渲染调用。
- **数据表驱动**：`{{x1,x2,y1,y2,h}, ...}` 行 → `mycube(table.unpack(b))` 循环建体，改数据不改代码（`d274-*-c17205141-b1.tex:15-31`）。
- **非必要不设中间变量**（开场白 local 之外）：选项字符串尤其不该拆——

  ```lua
  -- 反例：无用的中间封装
  local arrow = "arrows={-Stealth[scale=1.15]}"
  local axis = "Crimson,line width=1pt,"..arrow
  local measure = "SteelBlue,line width=0.8pt,"..arrow
  -- 正解：直接写在各自的 D 调用里
  g:Dseg3d({A,B}, "Crimson,line width=1pt,arrows={-Stealth[scale=1.15]}")
  ```

  判断标准：同一选项串**使用不足三次就地内联**；**超过三次优先改成循环或数据表驱动**（`for _,v in ipairs{{"Crimson",A,B},{"SteelBlue",C,D}} do g:Dseg3d({v[2],v[3]}, v[1]..公共部分) end`），而不是层层 local 拼接。总之除开场白外不单独声明选项类 local，保证整体整洁、不做无用封装。
- **选项复用的合法形态**仅两种：样式工厂（参数化成函数 `local style = function(color) return {...} end`，`a755801-q755458-s05-b1.tex`）与循环/表驱动（见上）；单纯"重复两次所以提个 local"是反模式。函数同理："画两次所以提个函数"也是反模式（见上面的门槛）。
- **手工画家排序**（需要时）：`table.sort(t, function(a,b) return pt3d.dot(a[1],g.Normal) < pt3d.dot(b[1],g.Normal) end)`（`a755346-q755343-s08-b1.tex:53`），或按 `g:Observer_distance` 排序（`a763930-q528631-s02-b1.tex`）。
- **什么时候值得封装：第三方讨论中的例子**。(1) 会**变换参数**且被复用的 helper（`Dcoord3d` 先格式化坐标再调一次 `Dlabel3d`，`d182`–`d185` 共 7 个文件使用）可以接受，纯转发的封装不行。(2) **返回数据**的 helper（`diamon` 构造整个双锥，`d060-*-c14261455-b1.tex:11-22`）每次调用能替代很多行时，用两次也可以：数省掉的行数，不数调用点；但它仍不接收绘图回调。(3) 只补一个默认 `dir` 的三个单调用封装 `draw_Xspectrum/Yspectrum/Zspectrum`（`d089-*-c14457144-b1.tex:74-84`）是要避免的写法：调用时直接传 `dir`。(4) 同一个 20 行 helper 被粘贴进 8 个文件（`frac`，`d182`–`d185`）后来提升到全局 `luacode*`：提升，不要粘贴。(5) 单个调用前后 `g:Linecolor("red"); g:Dcone(…); g:Linecolor("black")`（`d054-*-c14222139-b1.lua:2-4`）正是逐调用选项要取代的写法。(6) 窗口完全相同的四个面板用 `Saveattr/Viewport/Coordsystem`（`d221-*-c16034961-b1.tex:100-122`）应改为 `g:Shift`；只有每个面板有各自的 `Coordsystem` 时才用 `Viewport`（`d220-*-c16032116-b1.tex:14-47`）。(7) `"blue,line width=0.8"` 在四个同级函数里写了 8 次（`d217-*-c16178639-b1.tex`）属于"超过三次"：用一个循环或一个样式工厂。

### 6.5 注释样式

- **非必要不添加注释**：代码整体保持简洁，注释是例外不是默认。能靠命名、结构、一行公式说清的，一律不注释。
- 注释用来解释容易误读的地方：例如半径为什么要加 `0.01` 才不会重线，`surface_with_addWall.tex` 的第一个场景为何要加隔墙（面片切割从 529 次降到 2 次），或者哪个 TeX 宏依赖某个 Lua 回调。
- 关键处的注释写"为什么"不写"是什么"：一行几何/数学意图（`-- plane whose section with the torus gives the lemniscate`），绝不复述 API 名。
- 数学推导步骤多时，推导结论一行注释带过即可（判别式=0 求公切线、特征分解换参），不逐步铺注释。
- 调试用可视化不删代码只注释掉：`--g:Dlabel(...)`，或直接用 `g:Dpolynames(P)` 显示面/顶点编号（`corpus/luadraw-doc-en/show_facet_number.tex`）。

### 6.6 数学表达样式

- 运算符重载用满：中点 `(A+B)/2`、对称 `2*A1-H`、`4*M(1,0,-0.5)`、复数 `2+3*i`。
- 匿名函数 `local f = function(x,y) ... end`；实数直接参与（`{pi/2, pi/2+2*i, 2*i}`，API 层自动转换）。
- 数值循环 `for k = 1, n` + `table.insert`；数据遍历 `ipairs`；忽略下标 `_`；集合操作用库提供的 `ld.concat/ld.insert/ld.map/table.append`。
- TikZ 全局节点样式一次进构造器 `pictureoptions = "every node/.append style={fill=white,inner sep=1.75pt}"`，不在正文逐个 `node_options` 重复（`a760809-q760803-s07-b1.tex`、`d228-*-c16122879-b1.tex`）。
- 平方密集时定义微辅助 `local sqr = function(x) return x*x end`，比反复 `x^2` 更短更快（`corpus/luadraw-doc-en/Dandelin.tex`）。
- **向量小函数词汇**（免手写循环）：`pt3d.prod(u,v)` 叉积、`pt3d.dot(u,v)` 点积、`pt3d.normalize(u)` 单位化(nil 零向量)、`pt3d.det(u,v,w)` 混合积、`pt3d.abs2/abs` 模方/模、`pt3d.isobar3d(F)` 面片重心、`pt3d.N1(u)` 模（判零 `if N1(u)<1e-12 then 换向量`）；复数侧 `cpx.normalize/det(u,v)` 有向面积、`cpx.isobar(L)` 折线重心——"轴线正交基"配方 `u=prod(n,vecJ); if N1(u)<1e-12 then u=prod(n,vecI) end; v=prod(n,u)`（`d059-*-c14255047-b1.tex:14-17`）。
- **矩阵三件套语义**：`ld.mtransform3d(L,M)` 点列整体换系（仿射全包）、`ld.mLtransform3d(L,M)` 只作用线性部分（向量/方向用这个，`luadraw_matrix3d.lua`）、`ld.invmatrix3d(M)` 逆；判单位阵省计算 `if not ld.isID3d(mat) then ... end`（`d288-*-c17625127-b1.tex:31-35`）。

---

## 7. 实战技巧（附代码位置）

> 收录标准：**能显著缩短代码或明显提高编程便利**的情境性知识；通用写法规范已在 §6。每条给出 corpus 内的位置。

### 7.1 渲染路线怎么选（决策表）

| 场景                                 | 首选                                                                                                                                                                    | 依据                                                                                                                             |
| ------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| 普通多面体/曲面                      | `g:Dfacet` / `Dmixfacet`（画家算法+可选 `backcull=true`）                                                                                                         | `corpus/luadraw-doc-en/tetra_coupe.tex`                                                                                        |
| 两立体相交、需要真正切割             | `g:Dscene3d` + `g:addWall` 分隔墙（面片切割数可从 2068 → 30）                                                                                                      | `corpus/stackexchange/a759064-q759057-s16-b2.tex` torus；`corpus/luadraw-doc-en/torus.tex`（`addwall=2` 构造时带上墙） |
| 只需外形光洁（球/柱/锥）             | 解析图元`Dsphere/Dcylinder/Dcone`，或 **轮廓+渐变**：`Classifyfacet` → `border` → `Dpolyline3d(border, "left color=..,right color=..,middle color=..")` | `corpus/stackexchange/a762950-q729190-s05-b2.tex`（半球两种画法对比）                                                          |
| 手工控制先后                         | 收集`(对象,选项)` 对、排序后依次画（见 §6.4）                                                                                                                        | `corpus/stackexchange/a755346-q755343-s08-b1.tex:53`                                                                           |
| 透明相交/隐式面/海量细节             | POV-Ray：`Pov_new → Pov_* → Pov_exec → Pov_show`，CSG 做 `difference/intersection/merge`                                                                         | `corpus/github-discussions/d203-*-c15858811-b1.tex`（两圆柱相交+金属贴图）                                                     |
| 数万点/面                            | `luadraw_pdfliteral` 直写 PDF 流                                                                                                                                      | bifurcation（31275 点）示例在`corpus/stackexchange/a761978-*` 系列                                                             |
| 球面上的图（大圆/球面区域/球面曲线） | `luadraw_spherical`：`Define_sphere → DS* 系列 → Dspherical()`                                                                                                    | `d054-*-c14222169-b1.tex` 全家福；`corpus/luadraw-doc-en/spherical_strip.tex` 分层                                           |

- **球面作图家族**（`require 'luadraw_spherical'` 后）：画之前 `g:Define_sphere({radius=,color=,opacity=,show=})`，之后 `DSpolyline/DSseg/DSline/DSarc/DSbigcircle/DScircle/DScurve/DSfacet/DSregion/DSplane/DSaxes/DSlabel/DSdots/DSstars/DSangle` 随便用，最后 `g:Dspherical()` 一次性按球面遮挡输出；分层控制 `DSaddback/DSaddfront/DSaddinside`（路径先排队，背面/正面/穿球分别渲染），反球面变换对 `DSinvstereo_polyline/DSinvstereo_curve`（`d054-*-c14222169-b1.tex:14-27`、`corpus/luadraw-doc-en/spherical_strip.tex`）。
- **POV-Ray 对象家族**（`require 'luadraw_povray'` 后）：图元 `Pov_sphere/cylinder/cone/torus/plane/circle/dots/polyline/facet/surface/implicit/axes`，CSG `Pov_union/difference/intersection/merge`，其他 `Pov_include/Pov_special`（写原生 POV 语句）；命名对象 `{name="s", render=false}` 先声明后组合，字符串里可带变换 `"cyl1 rotate 90*z"`（`corpus/luadraw-doc-en/holes_in_hemisphere.tex`、`a763074-q763071-s07-b1.tex:12-21`）。

经验值：需要隐藏线时 `border(可见)+border(隐藏)` 分两色两次画，比面片透明叠更干净（`a762729-q360412-s06-b1.tex:15-21`）。

### 7.2 一行构造常见图形

- **甜甜圈/旋转体**：`rotcurve(f,t1,t2,{轴},360,0,{grid=.., addwall=2})` 母线+轴即可，`addwall` 顺带给 Dscene3d 的分隔墙：`corpus/stackexchange/a759064-q759057-s16-b1.tex:14-15`。分段母线（旋转体带盖）用 `cutfacet` 链：`a755902-q755898-s16-b1.tex:14-16`。
- **椭球/轴向缩放体**：`Savematrix; Setmatrix3d({Origin, 2*vecI, 3*vecJ, 4*vecK}); Dsphere(Origin,1)`，复用球图元：`a755902-q755898-s16-b1.tex:25-27`。
- **镂空/圆孔面**：外轮廓与内孔 `concat` 后 `"even odd rule"` 填充；`table.insert(path,2,"m")` 即可给折线开孔：`corpus/stackexchange/a764687-q764678-s13-b1.tex`、`a752902-q625977-s06-b1.tex:29-31`。
- **半/部分圆柱**：`cylinder → cutpoly(cutfacet) → g:Outline(Cyl)` 取轮廓再渐变：`corpus/github-discussions/d102-*-c14513457-b1.tex:14-19`。
- **正多面体**：`require 'luadraw_polyhedrons'`，`poly.tetrahedron(C,S,true)` 一次拿 `P,V,E,F1,F2`：`corpus/luadraw-doc-en/polyhedrons.tex`。
- **展开图**：`require 'luadraw_cvx_polyhedra_nets'`，`unfold_polyhedron(P)` + `Dpolyhedron_net(P,{tabs=true})`：`corpus/luadraw-doc-en/parallelep_net*.tex`。
- **只要某几个面**：`getfacet(P,{1,3,4})` 直接选面，省掉隐藏线处理：`d053-*-c14204188-b1.tex:20`。
- **现成窗口多边形**：`g:Box2d()`/`g:Box3d()` 直接把当前窗口当多边形/平行六面体用——不等式区域从窗口逐次 `cutpolyline(Box2d(),D,true)` 裁出（`d298-*-c17916655-b1.tex:48-57`）；3D 窗口盒做裁剪体 `ld.clip3d(S,g:Box3d())`（`corpus/luadraw-doc-en/lecture_obj.tex` 思路同）。
- **平面标架一行取**：`local C,u,v = ld.orthoframe(P)` 直接给平面正交基，画矩形平面/贴图/建局部系不再手算（`d182-*-c15630885-b1.tex:17`、`d319-*-c18204595-b1.tex` 同用）。
- **切开立体一次拿三样**：`local Bottom, Above, section = ld.cutpoly(C, P)` 返回保留半、丢弃半、截面折线（还可 `close=true` 自动盖盖）；移动拼接直接 `ld.shift3d(Right, vector)`（`d243-*-c16843523-b2.tex:30-37,60`）。
- **直线按方程画**：`g:DlineEq(a,b,c,"样式")` 直接画 `ax+by=c`，配 `ld.lineEq` 拿线对象（`corpus/luadraw-doc-en/sequence.tex`）。
- **整数序列与离散步进**：`ld.range(a,b[,step])` 直接生成等距表（等高线层级 `Lz = ld.range(1,10)`、循环参数化共用）；配 `ld.getpalette(pal, N)` 取 N 个均匀色（`corpus/luadraw-doc-en/Dcontour.tex`）。
- **调色板图例现成画**：`g:Dgradbox({位置},{legend={"$x$","$y$"}, grid=true, title=".."})` 色带+刻度+标题一行，配 `Dcontour(f,Lz,{colors=Colors})` 是等值线图标配（`corpus/luadraw-doc-en/Dcontour.tex`）。
- **立体的真实截线**：`g:Intersection3d(solid, plane)` 一行拿相交曲线（椭球截圆锥得椭圆），配 `Plane2facet(plane,scale)` 把切面画出来：`corpus/luadraw-doc-en/Dandelin.tex`。
- **2D→3D 提升**：`ld.map(function(z) return M(x0,z.re,z.im) end, I[1])` 把平面隐式曲线 `ld.implicit` 的结果贴到 3D 平面上（`corpus/luadraw-doc-en/torus.tex`）。
- **窗口边界四访问器**：`g:Xinf()/Xsup()/Yinf()/Ysup()` 直接拿当前窗口范围，场/网格循环 `for y = g:Yinf(), g:Ysup(), dy do` 不必重复抄 window 数字（`corpus/luadraw-doc-en/champ.tex`）。
- **ODE 积分曲线直接画**：`g:Dodesolve(f, x0, y0, {t={t1,t2}, draw_options=})` 算画一体（`corpus/luadraw-doc-en/champ.tex`）。
- **路径微语言一行画复杂形状**：`g:Dpath(p)` 扁平表里混坐标与指令串——`"m"移动 "l"线 "b"贝塞尔 "ca"圆弧 "e"椭圆 "s"样条 "la"圆角线 "cl"闭合`，复杂填充轮廓一表搞定（`corpus/luadraw-doc-en/path_spline.tex`）。
- **样条过点一行画**：`g:Dspline({A,B,C,D,E}, nil, -5*i)` 两端切向约束可空，平滑曲线不用参数化（`corpus/luadraw-doc-en/path_spline.tex`）。
- **挤出/旋转/平行六面体**：底面曲线一行变体——`ld.prism(arc, axis, false)` 沿轴挤出、`ld.rotline(arc, {C,axis}, 0, 90, {nbdots=n})` 部分旋转面（角度可只转一段）、`ld.parallelep(O, L*vecI, W*vecJ, H*vecK)` 直接给六面体、`ld.facet2plane(F)` 面片所在平面（喂 `addWall`）：`a765117-q53276-s07-b1.tex:34,48,56,71`。
- **交点/交线全家桶**（动手解方程前先查这里）：2D `interL/interD/interP/interDL/interDC/interCC`；3D `interDP/interPP/interDD/interPS`(平面∩球→圆)/`interSS`(球∩球)/`interDS`(线∩球)/`interCS`/`interSSS`(三球定位)，全部 nil 安全（定义在 `luadraw_lines.lua`、`luadraw_lines3d.lua`；用法例 `d294-*-c17686075-b1.tex:84`）。
- **平面两种一步给**：`ld.plane(A,B,C)` 三点定面、`ld.planeEq(a,b,c,d)` 方程 `ax+by+cz+d=0` 定面（`corpus/luadraw-doc-en/parallelep_net3.tex`、`a748774-q728955-s02-b1.tex:15`）。
- **几何构造全家桶**：`ld.tetra_len(ab,ac,ad,bc,bd,cd)` 根据六条棱长返回四个独立顶点（`corpus/luadraw-doc-en/tetra_len.tex`）；`ld.sss_triangle3d(ab,bc,ac)` 三边定三角形（`d120-*-c14663053-b1.tex`）；`ld.circumcircle3d/incircle3d(A,B,C)` 外接/内切圆、`ld.circumsphere/insphere(A,B,C,D)` 外接/内切球（`a752142-q752135-b10-b1.tex:20-23`、`a750962-q612735-s02-b1.tex:17`）；`ld.pyramid(base, apex)` 棱锥（`corpus/luadraw-doc-en/test.tex`）；正棱锥 `ld.regular_pyramid(n,a,h,open,center)`（`d115-*-c14617462-b1.tex`）。
- **任意母线立体**：`ld.curve2cylinder(f,t1,t2,V)` 任意闭合曲线拉伸成柱、`ld.curve2cone(f,t1,t2,O)` 成锥（`corpus/luadraw-doc-en/curve2cylinder.tex`）；`ld.line2tube(L, r, {nbfacet=8})` 折线变管、`ld.section2tube(section, L, {hollow=true})` 任意截面沿路径扫掠（`corpus/luadraw-doc-en/line2tube_section2tube.tex`）；`ld.cylindrical_surface(r,z,u1,u2,v1,v2,grid,"v")` 柱坐标面自带墙（`corpus/luadraw-doc-en/surface_with_addWall.tex`）。
- **凸包一行**：`ld.cvx_hull3d(L)` 点列表→面片列表，`ld.facet2poly(V)` 转回多面体；2D `ld.cvx_hull2d`（`corpus/luadraw-doc-en/cvx_hull3d.tex`、`a752696-q566807-s05-b1.tex:14`）。
- **圆柱轮廓分解：** `g:Cylinder_outline(A,R,B)` 返回带命名字段的表，不是四个位置返回值。归档示例用 `side`、`section`、`visible`、`hidden` 分别绘制（`a766533-q766527-s03-b1.tex`）；另有 `hiddenside` 和 `hiddensection`，见 §7.12。
- **轴搬运**：`ld.rotateaxe3d(S, K, N)` 把整个对象从"K 为轴"旋到"N 为轴"，斜置立体先在规范位算好再一转（`a764335-q386030-s04-b1.tex:27`、`d278-*-c17247327-b1.tex` 斜柱全套路）；`ld.rotate3d({U,V}, ang, axe)` 向量对同转（`d294-*-c17686075-b1.tex:46`）。
- **镜像补全**：`ld.sym3d(list, {P,n})` 整列点对面镜像（`d137-*-c14894434-b1.tex:23`）；曲面补半 `concat(S, reverse_face_orientation(sym3d(S,plane)))`（`a752224-q752218-s07-b1.tex:17-18`）。
- **集合运算画区域**：`ld.set(center, angle)` 构造、`ld.cap/cup/setminus` 交并差、`ld.path(A)` 集合转折线（`corpus/luadraw-doc-en/cap_and_cup.tex`、`a751952-q751879-s02-b1.tex:22-38`）。
- **数据表驱动 CSV→曲面**：`ld.read_csv_file(f, {header=,sep=,comment=})` + `ld.read_table3d(data, {bbox=true, func=4})` 行数据直接变面片，`func=N` 把第 N 列插值成着色函数（`corpus/luadraw-doc-en/read_table3d.tex`）；`.obj` 模型 `ld.read_obj_file(f)` 返回 `(P, bbox)` 且 `window3d=bbox` 直接喂（`corpus/luadraw-doc-en/lecture_obj.tex`）。
- **圆弧计算侧形态**：`ld.circle3db(C,R,normal)`/`ld.arc3db(B,A,C,R,sens,normal)` 直接返回点列，喂 `path3d(...,100)` 或 `addPolyline` 而不用画（`luadraw_lines3d.lua`；用法 `d313-*-c18089286-b1.tex:12`）。
- **球面轮廓圆**：`g:Sphere_outline(O,R).data` 一次拿轮廓圆 `{I,r,n}`，画大圆赤道不再手算（`d325-*-c18293081-b1.tex:22`）；配 `Cylinder_outline`（`luadraw_frustum_and_co.lua`）。
- **小工具集**：`ld.rectangle(a,b,c)` 三点定矩形（`luadraw_lines.lua`）；`g:Getview()` 拿当前视口四边界（`a749228-q749220-s08-b1.tex:35`）；`g:Sortfacet(F)`/`Sortpolyfacet(P)` 返回按远近排好序的面片列表，手写画家算法直接迭代（`luadraw_graph3d.lua`；`d067-*-c14330300-b1.tex`）；`g:Composematrix({O,u,v})` 由原点+两基向量直接合成 2D 仿射矩阵（`luadraw_calc.lua`）。
- **区域填充家族**：`Ddomain1(f,{x=})` 曲线下、`Ddomain2(f,h,{x=})` 两曲线之间、`Ddomain3(f,h)` 闭域、`Dinequalities({f,'>',h,'<'},{draw_options=})` 函数不等式区域、`Dimplicit_inequalities` 隐式版、`Dstepfunction` 阶梯线——微积分/不等式插图零手写路径（`corpus/luadraw-doc-en/courbe.tex`、`corpus/luadraw-doc-en/Dinequalities.tex`、`a755221-q755217-s09-b1.tex:14`）。
- **标注家族**：`Dangle(B,A,C,r)` 角标记、`Dmarkseg/Dmarkarc` 等分刻痕、`DtangentC(f,x,len)` 曲线切线、`Dtangent_from(P,f,t1,t2,style,S)` 外点切线（切点进 S）、`Dhline(A,B)` 半直线、`Dbezier({p1,p2,p3,p4})` 单段贝塞尔、`Dlabeldot` 带点标签、`Dgradline({a,b},{limits=,legend=})` 独立数轴（`corpus/luadraw-doc-en/orthocentre.tex` 全套、`a766249-q496103-s05-b1.tex:24-26`、`corpus/luadraw-doc-en/gradline.tex`）。
- **投影六件套**：`ld.pxy/pxz/pyz(A)` 点到三坐标面的投影点、`ld.px/py/pz(A)` 到三轴的投影点——画辅助虚线、立方体面上阴影、坐标读数线全靠它们（`a754855-q754846-s16-b1.tex:14-15` 连 `concat(pxy(S),pxz(S),pyz(S))` 批量投影；`d107-*-c14544282-b1.tex` 投影配立方体）。
- **切球一行**：`g:Dcut_sphere(O, R, P, {color=, mode=, edgecolor=, visibletrace=, hiddentrace=})` 平面 P 截球直接画，trace 选项给截面描边样式（`corpus/luadraw-doc-en/cut_sphere.tex`）。
- **扩展模块速查**：`luadraw_fields`(场 Dvectorfield/Dgradientfield/Dsurfacefield)、`luadraw_shadedforms`(Dshaded* + Dcolorbar)、`luadraw_palettes`(调色板库 + `getPal{extract=,shift=,reverse=}` + `mixpalette`)、`luadraw_decorations`(装饰角/刻度线段)、`luadraw_coils_chains`(Dcoil/Dchain)、`luadraw_compile_tex`(TeX→路径)、`luadraw_linprog`(线性规划)、`luadraw_log_axes`(Beginlogview/Dlog* 对数轴)、`luadraw_polyhedrons`、`luadraw_cvx_polyhedra_nets`、`luadraw_povray`、`luadraw_pdfliteral`、`luadraw_spherical`——在 v3.8 手册中按模块名或函数名查找示例，例如 `luadraw_mol` 的 `mol_ethanol`。

### 7.3 视觉效果技巧

- **虚线 + 透明度 = 画两次**：先实线半透明实体，再把隐藏线虚线叠画；`mode=2(纯轮廓)+color+opacity` 画壳、`mode=0` 虚线画棱：`corpus/stackexchange/a748590-q438320-s06-b1.tex:15-19`。
- **物体放进透明盒子（玻璃盒效果）**：`local V,H = g:Classifyfacet(P)` 返回可见面和不可见面（`luadraw_graph3d.lua`）；先画 `H`，再画实体，最后以低不透明度画 `V`：`g:Dfacet(H,{...}); g:Dcylinder(...); g:Dfacet(V,{...})`。也可用一次 `g:Dscene3d(g:addPoly(solid,{...}), g:addPolyline(ld.facetedges(P),{hidden=true,hiddenstyle="dashed",...}))`。两种都让渲染层决定谁遮挡谁。来源：tex.stackexchange 回答 766923（问题 174930）。
- **白边遮挡（伪 3D 线）**：`"draw=white,double=black,double distance=0.6pt"` 让后线被前线"挡住"；螺线标准画法：`a750922-q750874-s11-b1.tex:23-24`；Dscene3d 内等价选项 `double={"white",6}`：`d281-*-c17305266-b1.tex:34`。
- **裁剪出正确着色**：`Beginclip(轮廓 path) → Dsphere(...) → Endclip()` 得到局部渐变球冠：`a755902-q755898-s16-b1.tex:28-30`；`Beginclip(path, true)` 反向裁剪取外部。
- **渐变朝向**：`shading angle="..ld.strReal(g:Proj3dV(法向)*ld.rad)`（拼接算角度）：`d278-*-c17247327-b1.tex:26-31`。
- **借 TikZ 资产**：`g:Writeln` 注入任意 TikZ——装饰节点 `\\node[cloud,...] at..g:Coord(z)..";"`（`d158-*-c15147389-b1.tex:44-47`）；自定义箭头装饰 `\\tikzset{->-/.style={decoration=...}}` 后折线直接 `"->-=0.65,blue"`（`corpus/luadraw-doc-en/sequence.tex`）。
- **中心投影一行开**：`viewdir=perspective("central",30,60,20)`（θ,φ,视距），配 `ld.camera` 换参照点：`corpus/stackexchange/a759064-q759057-s16-b1.tex:9`。
- **`mixcolor` 代替 `fill opacity`**：混合底色后再填，透明不叠加、色值可复现：`mixcolor(ld.palette(pal, idx, true), 0.5, ld.White, 0.5)`（`a752183-q752168-s07-b1.tex:45` 注释原话 "to replace the fill opacity option"）。
- **在三维平面上画二维图：** `g:Setmatrix({g:Proj3d(A),g:Proj3dV(u),g:Proj3dV(v)})` 把复平面上的点 `(x,y)` 映到 `A+x*u+y*v` 的投影。此后可直接用二维方法画弧、画轴或裁剪（`a749713-q749696-s08-b1.tex`、`a763306-q268159-s02-b1.tex:30-41`）。如果此前用 `g:Savematrix()` 保存了矩阵，应以 `g:Restorematrix()` 恢复；`g:IDmatrix()` 只会重置为单位矩阵（`a763154-q480263-s02-b1.tex:19-34`）。
- **面片明暗：** 用 `g:Adjust_color(F,color,contrast,twoside)` 按面片法向和视线计算颜色，效果与 `Dfacet` 一致。小写的 `g:adjust_color` 在 `d095-*-c14597160-b1.tex:26-48` 中定义；`a759177-q759149-s05-b1.tex` 演示了如何用它给扇形着色。画圆柱、圆锥或圆台时，指定 `color` 后可分别调节侧面和截面渐变，如 `gradside={100,50,100},gradsection={80,90,100}`。三个数是左、中、右三处的基色百分比，不是 RGB 值（`a766774-q487872-s06-b1.tex:32`；v3.8 手册的 3D Graphics Methods 一节）。
- **自定义命名渐变**：导言区 `\pgfdeclareradialshading{myname}{...}{...}`，画图时 draw_options 里 `shading=myname` 一词引用（`d226-*-c16087524-b1.tex:9-14,34-36`）。
- **两立体交线一行**：`ld.border(ld.clip3d(C2, C1))` 拿到 C2 在 C1 内的边界即交线；两圆柱 Steinmetz 完整范本 `table.append(S1, rotate3d(S1,180,axe))` + `border`（`d319-*-c18201340-b1.tex:33`、`a765262-q726438-s08-b2.tex:22-25`）。
- **等高线 = cutfacet 链式切片**：`for k=1,n do S1, S = ld.cutfacet(S, {M(0,0,k),-vecK}); insert(niv,{S1,{color=..}}) end` 逐层截下、剩余下传，最后 `Dmixfacet(table.unpack(niv))`（`corpus/luadraw-doc-en/courbes_niv.tex`；条纹立方体同法 `a754826-q754821-s07-b1.tex:12-18`）。

### 7.4 数值与求解技巧

- **求根即画图**：切点/拐点/等弧长点全部 `ld.solve`，nil 兜底后循环；椭圆公切线判别式法完整范本 `a754350-q754333-s13-b1.tex:45-60`。
- **奇点处理**：端点收缩 `±1e-6/±1e-8`；`ld.linspace` 多段在奇点附近加密（`-4,0.25,50, 5,20`）；重合线微扩 `r+0.01`：`a759064-q759057-s16-b1.tex:14`、`a761682-q761676-s11-b1.tex:21`。
- **换系计算、原系绘制**：`invmatrix` 化归标准形解题，`g:Setmatrix(matrix)` 回原系画（`a754350-q754333-s13-b1.tex:45-60`）；特征分解换参数化 + `mtransform3d` 回原系（`a763941-q584173-s02-b1.tex:24-40`）。
- **旋转/对称拼接**：`S = concat(S1, rotate3d(S1,180,axe))`；对称补面记得 `reverse_face_orientation`：`a752224-q752218-s07-b1.tex:17-18`；**点列整体镜像**直接 `sym3d({A,…,G},{点,法向})` 一行补全另一半顶点：`d137-*-c14894434-b1.tex:23`。
- **可复现随机**：`math.randomseed(42)`（`a763110-q763098-s14-b1.tex`）。
- **迭代数列一行生成**：`ld.sequence(f, u0, n)` 返回 `u, f(u), f²(u)…`，蛛网图楼梯线循环 `table.insert(seg,{z,L[k]})` 即成（`corpus/luadraw-doc-en/sequence.tex`）。
- **定积分数值一行**：`ld.int(f, a, b)`，积分上限当未知量就是隐函数 `G(x,y)=ld.int(h,x,y)-1`（`corpus/luadraw-doc-en/int_solve.tex`）；`ld.evalf(f,x[,y])` 求值 nil 安全（`a763996-q130802-s03-b1.tex:31`）。
- **弧长参数化**：`f = ld.curvilinear_param(L, close)` 后 `ld.map(f, ld.linspace(0,1,n))` 等距取样、`Dparametric(f,{t={..}})` 分段画箭头（`corpus/luadraw-doc-en/curvilinear_param.tex`）。
- **斜置立体规范位法**：斜柱/斜锥先绕辅助轴转到竖直位计算（`pt3d.angle(C-A,vecK)*ld.rad` 得角再 `rotate3d`），画时用 `cpx.arg(g:Proj3dV(cyl_normal))*ld.rad` 算 shading angle（`d278-*-c17247327-b1.tex:19-30`）。
- **自适应窗口**：`x1,x2,y1,y2 = ld.getbounds(L)` / `ld.getbounds3d(points)` 拿边界，`window={x1-dx,x2+dx,...}` 加余量，3D 直接 `adjust2d=true` 让包自动算 2D 窗（`a758597-q758581-s05-b1.tex:5-7`、`d180-*-c15599080-b1.tex:10-11`）。
- **精确分数串**：`ld.nearest/simplifyFrac` 把浮点坐标转最简分数，`frac()` 助手 20 行内输出 `\frac{a}{b}` TeX 串（`d183-*-c15647828-b1.tex:4-25`）。

### 7.5 可见性与遮挡技巧

- 通用判定：可见 ⟺ `pt3d.dot(A-参照, g.Normal) > 0`（中心投影换成 `ld.camera-A`）。
- **用 `g:Classifyfacet` 拆面，再按 后 → 前 分层画**：`local V,H = g:Classifyfacet(S)` 接受面片表或多面体，先套用当前 3D 矩阵，再返回可见面和不可见面（`luadraw_graph3d.lua`；代码在 `g:Det3d()` 不为正时会把两个表互换后返回）。谁在前面由数据决定，不靠手调的调用顺序。语料里的用法：(1) `local V = g:Classifyfacet(S)` 只留可见面，`border(V)` 即轮廓，用来填渐变（`d109-*-c14551123-b1.tex:12-15`、`a762947-q297399-s07-b1.tex:17-18`）；(2) `V,H` 分层：先画不可见部分，再画其后或其内的物体，最后画可见部分（`corpus/luadraw-doc-en/rotcurve.tex`、`corpus/luadraw-doc-en/spherical_strip.tex`、`d127-*-c14774246-b1.tex:19-30`、`a764304-q714696-s03-b1.tex:22-26`）；(3) 先切再分（`ld.cutfacet` → `Classifyfacet`：`d330-*-c18382355-b1.tex:69-75`），或先分再对 `V`、`H` 分别切（`corpus/luadraw-doc-en/Dandelin.tex`、`a749232-q432511-s05-b1.tex:16-18`）。着色面片用 `Dfacet(H,…)`/`Dfacet(V,…)`，要干净的渐变外形用 `Dpolyline3d(border(H),"…color…")`。
- **曲线在柱/球上的可见分离**：`ld.split_points_by_visibility(curve, visible_function)`，`visible_function` 用 `dproj3d` 到轴再点积；可直接复刻的 `Curve_on_cylinder` 完整实现：`d319-*-c18204595-b1.tex:21-31`（双圆柱交线同时判两轴）。
- **面片预筛减计算**：先局部 `sortfacet()` 把不需裁剪的分开再 `clip3d`：`a759151-q714248-s11-b1.tex:16-28`。
- **屏幕向量现成取**：`g:ScreenX()/g:ScreenY()` 给屏幕平面方向向量，画直径/对称轮廓/贴标注时免去投影手算（`a752902-q625977-s06-b1.tex` 用 `O±R*g:ScreenX()` 取球轮廓端点）。
- **tangency 系列**：`g:Sphere_tangency/Cylinder_tangency/...` 直接给视切点，配合 `out=` 拿轮廓弧端点：`d294-*-c17686075-b1.tex:40-70`（一组可复刻的实现）。
- **截线画法**：`Intersection3d` 返回值自带 `.visible/.hidden` 两列表——`ld.concat(I.visible, I.hidden)` 合并、`I_shifted = ld.shift3d(I_combined, v)` 平移复用，无需手写可见性函数（`d243-*-c16843523-b2.tex:29-33`）；画法 `g:Dedges(I,{hidden=false})` 只画可见段，`{hidden=true, hiddenstyle="solid", visible=false}` 反向只要隐藏段（`a748590-q438320-s06-b1.tex:15-19`）。
- **多面体棱线分离**：`g:Edges(P)`（大写 E）一次拿 `{visible=, hidden=}`（`d114-*-c14601743-b1.tex:12-14`）；立体轮廓 `g:Outline(C)` 同构（`d102-*-c14513457-b1.tex:14-19`）；单面判断 `g:Isvisible(F)`（`corpus/luadraw-doc-en/plans.tex`）。
- **贴面线防重叠**：贴着面片画的线用 `ld.scale3d(L, 1.01)` 从轴心微放大 1% 把线"剥"离表面，消除视觉重合（`d087-*-c14434252-b1.tex:14-15`）。

### 7.6 缩短代码的封装技巧

- **用字符串表示线性约束：** 加载 `luadraw_linprog` 后，`ld.constraint2d("x+y<2")` 给出有向边界；`ld.linprogSolve(constraints,x1,x2,y1,y2,objectives)` 返回解域多边形和目标函数结果。逐次裁剪及自定义边界标签的做法见 §7.14。
- **抛物线弧是路径（3.6 引入）：** `ld.parabola(A,B,C)` 返回从 A 经 B 到 C 的贝塞尔路径，可直接交给 `g:Dpath`；需要可调用的参数函数时再用 `ld.param_path`（`luadraw-v3.8/files/luadraw_curves.lua`，`parabola`、`param_path`）。`d249-*-c16927920-b1.tex:25-33` 中返回拉格朗日函数的实现只是历史讨论串的局部辅助函数，不是快照中这个 API 的返回约定。
- **复函数即矩阵**：`ld.matrixof(f)` 从复映射直接提取仿射矩阵，递归分形不用手推系数（`corpus/luadraw-doc-en/Pythagore.tex`）。
- **结果进 TeX 宏**：`function defmac(name,body) token.set_macro(name,body,"global") end`，图内 `defmac("SA", dist(S,A))` 正文 `\SA`：`d184-*-c15659408-b1.tex:219-221`；luacas 精确解→`luadraw.x1t = "$"..r[1]:tolatex().."$"`，数值解→`load("return "..temp)()`：`d346-*-c18664344-b1.tex:18-21`。
- **坐标轴标注一站式**：`g:Daxes({0,pi/2,1}, {labeltext={"\\pi",""}, labelden={2,1}, nbsubdiv={3,1}, gradlimits=, xyticks={0,0}, myxlabels/myylabels={位置,"$标签$",...}, labelshift=, originpos=, legend=, legendpos=, legendsep=})`——π/√2 数学刻度、稀疏自定义刻度、图例位置全在一张选项表（`corpus/luadraw-doc-en/axes_grid.tex`、`d228-*-c16122879-b1.tex:15-33`）；非正交比用 `size={12,9,8/pi}` 第三项。
- **TeX 与 Lua 互调：** `\def\Sequence#1#2#3{\directlua{Sequence(function(#2) return #1 end,#3)}}` 把正文公式交给 Lua 计算（`a754686-q754620-s05-b1.tex:38`）；用 `tex.sprint` 可在 Lua 循环中输出 TeX（调色板目录 `d095-*-c14653471-b1.tex`）。页脚或背景图可用 `\cfoot{\directlua{do_cfoot()}}`、`\AddToHook{shipout/background}`（`a760676-q760668-s08-b1.tex`、`a761442-q761440-s08-b2.tex`）。
- **数据和缓存文件：** `\begin{filecontents*}{x_pos_two.csv}` 可在文档中嵌入数据（`a757330-q757325-s13-b1.tex:43-52`）。`a751587-q751568-s12-b2.tex` 用 `io.open` 写入 Python 脚本，关闭文件后调用 `os.execute("python3 gamma.py")`，再用 `ld.read_csv_file` 读取结果。这种做法需要 `--shell-escape`；若只想让 TeX 读取数据，可事先单独运行可信脚本。讨论 #49 用 `\def\luadrawTkzDir{tikz/}` 将 `.tkz` 存入已建好的目录；v3.8 改用包选项 `cachedir=tikz`，Lua 中用 `ld.cachedir` 取目录名。

### 7.7 动画技巧

- 帧内增量绘制：轨迹增长 `table.insert(C1,a)`，`ld.nbimages = #C` 由数据定帧数：`a763431-q280206-s09-b1.tex`。
- 分段状态机叙事：`if k<=10 ... elseif k<=71 ... else ...` 控制"入场-演示-出场"：`a763033-q735114-s10-b1.tex:34-71`。
- `animateinline` 加 `palindrome` 往复；每帧 `Setviewdir` 换视角后 `IDmatrix3d()` 复位：`a762095-q762086-s11-b1.tex`。
- 导出 GIF：`Savetofile + Cleargraph` 循环 + ImageMagick；中间 `.tkz` 写进 `cachedir`（包选项设缓存目录，不污染源码目录）：`d137-*-c14894434-b1.tex:12,37-41,55-56`。
- **往复动画只渲染一半**：播放循环 `if i > nb then i = 2*nb-i end` 索引折返，nb 帧当 2nb-1 帧用；动画参数 `linspace(0,90,nb)` 一次生成：`d137-*-c14894434-b1.tex:34-35,46-48`。
- 标签随动 `pos` 用分段函数 `Tpos(x)` 按象限选 NW/NE/SW/SE：`d254-*-c16941054-b1.tex:54-68`。
- **跨帧累积状态**：闭包变量在 makeframe 间保持——切掉一半再切另一半 `poly,poly2 = cutpoly(poly,P,true)` 逐步剖切、粒子运动 `pos = pos+dt*V` 弹墙反射，全部只改状态不重建（`a763033-q735114-s10-b1.tex:34-71`、`a764547-q764528-s04-b1.tex:44-50`）。
- **帧内换视角两法**：`g:Rotate3d(theta[k],{Origin,vecK}) ... g:IDmatrix3d()` 转画面不转数据（`a762051-q762044-s08-b1.tex:23-24`）；多视图并排 `Saveattr/Viewport/Setviewdir("xOy")/Restoreattr` 直接写进 makeframe（`a762095-q762086-s11-b3.tex:48-54`）；`g:Defaultattr()` 开帧重置属性（`a754855-q754846-s16-b2.tex:22`）。

### 7.8 文字与外部内容上几何体

- **TeX 排版贴到曲面**：`compile_tex(text,"id")` → `Compiled_tex2path3d(L,{anchor=,dir={u,v},polyline=true})` → `ftransform3d` 缠绕到柱/球 → 可见性分离后填充；完整范本（含云朵）`d158-*-c15147389-b1.tex:54-66`。
- 本地覆写 `compile_tex` 支持中文/多语言（改 `usepackage` 与 `pdflatex` 命令）：`d158-*-c15404851-b1.tex:21-40`。
- **折线→路径桥**：`Beginclip(ld.polyline2path(C))` 把任意折线变可填充/可裁剪路径；3D 对应 `polyline2path3d`，在填充要合并多条轮廓或弧线时需要：`Dpath3d(polyline2path3d(border(...)), "ball color=..,even odd rule")`（`d172-*-c15463972-b1.tex:17`、`a763510-q763505-s06-b1.tex:6`）。单条轮廓不必过桥：`Dpolyline3d(border(S),"ball color=blue, fill opacity=0.5")` 已经能带径向渐变（`d084-*-c14390226-b1.tex:20`）。
- **编译文本绘制选项**：`g:Dcompiled_tex(L,0,{scale=2, hollow=true, drawbox=true, dir={u,v}})` 空心填充/画包围盒/贴平面；`compile_tex(text,"id",true)` 第三参数把笔画变细条便于填充；变形链 `compiled_tex2polyline(L,{3,3}) → ftransform(L,f) → Dpath(polyline2path(L))` 波浪化示例（`corpus/luadraw-doc-en/compile_tex2d.tex`）。
- **图像贴图选项**：`g:Dimage(f, Z, {pos="SE", matrix={0,-1,i}, graphics_options="width=4.5cm"})`——`matrix` 直接给对称/旋转（2×2 复矩阵），`graphics_options` 透传 `\includegraphics`（`corpus/luadraw-doc-en/Dimage.tex`）；三角形面贴图 `Dmapimage(f, facet, {border_options=})`（`corpus/luadraw-doc-en/Dmapimage.tex`）。
- **图像贴到任意平面/顶点**：`BeginOnPlane({A,U,W},{out=mat}) → Dimage(f,0,{matrix=mat})`：`d283-*-c17334343-b1.tex:36-41`。
- 地图上球：`(lon,lat) → ld.sM(lon, 90-lat)` + `DSregion/DScurve` 分层画海陆岸：`d320-*-c18219103-b1.tex:71-109`。

### 7.9 渲染与第三方补丁

遇到第三方示例覆写方法或设置全局变量，先到目标版本的源码中查看对应方法；适用于某个示例的补丁不一定适用于其他文档。

- **限制临时补丁的作用范围。** `d296-*-c17824348-b1.tex` 用 `sss_triangle = ld.sss_triangle` 和 `interSS = ld.interSS` 临时补齐全局名称，用完后清除。v3.8 文档不需要这两个全局名称。如果临时覆盖的名称已有值，应先保存原值，用完再恢复，而不是直接置空。
- **把平台差异限制在调用处。** `d233-*-c16197966-b1.tex` 保留原来的 `Pov_exec`，将文件名转为 Windows 路径后交给 `old_exec(self,full_name())`。可借鉴这种隔离路径处理的办法，不必照搬对现行扩展的覆写。
- 放置 POV-Ray 图像时，可参考 `files/extensions/luadraw_povray.lua` 中的 `Pov_show`。它按图形的边界和尺寸调用 `Dimage`；需要自定义位置时可直接调用 `Dimage`。
  如果图像与旋转后的图形错位，可参考 `d347-*-c18727946-b1.tex`：给 `Dimage` 传入 `matrix={Z(0,0),Z(1/g.Xscale,0),Z(0,1/g.Yscale)}`，用两个缩放系数的倒数分别补偿横纵轴。
- 需要某些元素最后画：`g:Begindeferred() ... g:Enddeferred()` 延迟到图尾：`d323-*-c18236397-b1.tex:26-28`。

### 7.10 计算侧构造器：几何即数据

> 实体和曲面的构造器可在 `luadraw_build3d.lua` 中按名称查找；`tetra_len` 和 `sss_triangle3d` 在 `luadraw_lines3d.lua` 中。

- **立体是数据，不是图**：`ld.cylinder(A,V,R[,nb,open])`、`ld.cone(A,V,R[,nb,open])`、`ld.frustum(C,R,r,V,A[,nb,open])`、`ld.sphere(A,R[,nbu,nbv])` 返回多面体，可直接喂给 `cutfacet`、`clip3d`、`Classifyfacet`、`Intersection3d`、`border`；`g:Dcylinder/Dsphere/Dcone` 只负责画（`luadraw_build3d.lua`；`a762729-q360412-s06-b1.tex:13`、`a762827-q707966-s05-b1.tex:13-15`、`d319-*-c18204595-b1.tex:15-16`）。
- **多面体与正多边形底面**：`ld.parallelep(A,v1,v2,v3)`、`ld.tetra(S,v1,v2,v3)`、`ld.tetra_len(ab,ac,ad,bc,bd,cd)`（输入六条棱长，返回四个独立顶点）、`ld.prism(base,V[,open])`、`ld.pyramid(base,apex[,open])`；正多边形底面是 `ld.polyreg(center,vertex,n)` 再用 `ld.map(pt3d.toPoint3d, …)` 升到 3D（`frustum_pyramid.tex`、`d186-*-c15663971-b1.tex:18`、`a764066-q730348-s06-b1.tex:13`）。向量默认成右手系：用 `if pt3d.det(u,v,w)<0 then` 交换两个向量（`d325-*-c18295304-b1.tex:26-30`），棱柱则对底面 `reverse(base)`（`d127-*-c14774246-b1.tex:18`）。
- **开口与裁剪**：`table.remove(P.facets,n)` 去掉一个面（`boite_sucres.tex`、`d119-*-c14662370-b1.tex:15`、`a755874-q755843-s06-b1.tex:21`）；`ld.getfacet(P,{2,3,4,6})` 只留列出的面（`d083-*-c14382184-b1.tex:13`）。
- **曲面是数据：** `ld.cartesian3d(f,x1,x2,y1,y2[,grid,addWall])` 默认网格 `{25,25}`，`addWall` 取 `0`、`"x"`、`"y"` 或 `"xy"`，附带返回 `Dscene3d` 所需分隔墙；`ld.surface(p,u1,u2,v1,v2[,grid])` 构造参数曲面；`ld.cylindrical_surface(r,z,u1,u2,v1,v2[,grid,addWall])` 对应点 `Mc(r(u,v),v,z(u,v))`；还有 `ld.rotline`、`ld.rotcurve`、`ld.curve2cylinder`（`luadraw-v3.8/files/luadraw_build3d.lua`，同名函数）。先用普通 `ld.` 函数构造，再交给 `g:D*` 绘制。历史示例：`a764634-q764630-s08-b1.tex:16`、`d212-*-c15889797-b1.tex:14`、`d318-*-c18179650-b1.tex:13-22`。
- **不用循环放样与扫掠**：`surface(function(u,v) return (1-v)*A(u)+v*B(u) end,0,1,0,1,{nu,2})` 连接两条曲线（`d216-*-c16031275-b1.tex:12`）；`ld.domain3(f,g,a,b)` 是两曲线之间的区域，升到 3D 后用 `ld.rotline` 旋转（`d307-*-c18041298-b1.tex:19-23`）。
- **自然坐标点**：`Mc(r,theta,z)` 柱坐标、`Ms(R,theta,phi)` 球坐标（弧度；`luadraw_point3d.lua`）、`cpx.Zp(r,theta)` 复数极坐标（`luadraw_complex.lua`）：参数曲面一行就写完（`a762163-q762158-s06-b1.tex:13-15`、`d216-*-c15983246-b1.tex:18`）。

### 7.11 3D 绘图图元与场景元素家族

> 绘图方法见 `luadraw_graph3d.lua`；路径计算与解析轮廓分别见 `luadraw_lines3d.lua` 和 `luadraw_frustum_and_co.lua`。

- **路径小语言在 3D 里也有。** `g:Dpath3d(L,draw_options)` 及其计算孪生 `ld.path3d(L,nbdots)` 读一张扁平表，里面是 3D 点、数字和指令码：`"m"` 移动、`"l"` 直线、`"b"` 贝塞尔、`"c"` 圆、`"ca"` 圆弧、`"e"` 椭圆、`"ea"` 椭圆弧、`"s"` 样条、`"cl"` 闭合（`luadraw_graph3d.lua` / `luadraw_lines3d.lua`）。参数写在指令码之前：圆 `{P,center,normal,"c"}`；圆弧 `{B,center,C,r,sens,normal,"ca"}`（法向可省，`g.Normal` 给出轮廓弧）；椭圆 `{A,center,r1,r2,dir1,normal,"e"}`。一次调用就能填出半球冠、球面扇形、带孔球面（`concat(…,Cylborder)` 加 `"even odd rule"`）或圆环（`{…,"c"}` 子路径）：`d127-*-c14774246-b1.tex:23,30`、`a766810-q499733-s04-b1.tex:35-36`、`a762095-q762086-s11-b2.tex:21-27`、`d156-*-c15106943-b1.tex:17`。2D 的 `g:Dpath` 同样认识 `"ea"` 和圆角码 `"la"`/`"cla"`（`luadraw_graph.lua`）。
- **球面上的坑。** 纬线或经线要由切点构造：`local A,B = table.unpack(g:Sphere_tangency(C,R,{C,N}))` 再 `g:Dpath3d({A,C,B,R,sens,N,"ca"})`；手写圆心加偏移的圆弧是错的（`d312-*-c18080177-b1.tex:16-23`，原文把朴素写法注释掉并标为 wrong）。
- **圆、弧、角一次调用。** `g:Dcircle3d(C,R,normal[,opts])`（也接受 `{C,R,normal}`）、`g:Darc3d(B,A,C,R,sens[,normal][,opts])`（圆心是 `A`）、`g:Dangle3d(B,A,C[,r,opts])`（默认 `r=0.25`）、`g:Dellipticarc3d(B,A,C,r1,r2,sign,dir1,normal,opts)`。`normal` 位置上放字符串时被当作选项（`luadraw_graph3d.lua`）。启用 `luadraw_decorations` 扩展后，`Darc3d` 还接受带 `label`、`pos`、`sector_options`、`ticks` 的选项表（`decorated_arcs3D.tex`）。`Darc3d` 取 `sens=1` 与 `sens=-1` 画出圆的两半，可见与隐藏部分因此是两次调用：`d054-*-c14222166-b1.tex:19-25`。`normal=g.Normal` 时 `Dcircle3d` 就是球的视轮廓。
- **平面、直线、点。** `g:Dplane(P,V,L1,L2[,mode,opts])` 画平面 `{A,u}` 的一块有界区域（`mode=ld.left+ld.bottom` 只保留所选的边，默认 `ld.all`）；`g:Dline3d(A,B[,opts])` 或 `g:Dline3d({A,u})` 画整条直线；`g:Dballdots3d(L,color,scale)` 画球点；`g:Dcrossdots3d({P,normal},color,scale)` 在平面内画叉点（`Dplane.tex`、`Ddots3d.tex`、`d330-*-c18382355-b1.tex:33`）。
- **带网格的盒状坐标轴一次调用：** `g:Dboxaxes3d{grid=true,gridcolor=,fillcolor=,drawbox=,xyzstep=,xstep=,zstep=,xgradlimits=,zlabelsep=,labels=}`。v3.8 默认 `xyzstep=1`、`gridcolor="black"`，轴范围取自 3D 窗口（`luadraw-v3.8/files/luadraw_graph3d.lua`，`Dboxaxes3d`）。历史示例：`a751611-q751606-s15-b1.tex:18`、`a752719-q752634-s09-b1.tex:12`。
- **按位置上色。** `usepalette={pal,"z"}`（或 `"x"`、`"y"`，或面片的函数，再加可选的 `{min,max}`）被 `Dfacet`、`Dmixfacet`、`Dpoly` 的 mode 0、`addFacet`、`Pov_*` 接受（`luadraw_graph3d.lua`）。函数接收面片：`function(f) local G=isobar3d(f) return -sqrt(abs(G.x)*abs(G.y)) end`（`d241-*-c16685879-b1.tex:18-37`）；`ld.getpalette(pal,n,true)` 对调色板取样（`d304-*-c17991115-b1.tex:21-45`）。
- **Dscene3d 元素家族。** 除 `addPoly`、`addPolyline`、`addWall` 外：`addFacet(facets,opts)`、`addPlane({A,n},opts+scale,rectangle)`、`addLine({A,u},opts)`、`addDots(P,opts)`、`addLabel(text,P,opts, …)`（三元组）、`addAxes(O,{arrows=,legend=,hidden=})`、`addAngle(B,A,C,r,opts)`、`addArc(B,A,C,r,sens,normal,opts)`、`addCircle(A,r,normal,opts)`（`luadraw_graph3d.lua`）。把坐标轴、标签、点和圆放进场景，遮挡就由渲染层处理，整张图是一次声明式调用：`a761682-q761676-s11-b1.tex:18-19`、`intersection_plans.tex`、`a747719-q747599-s11-b1.tex:11-22`、`d054-*-c14222074-b1.tex:15-20`。`addWall` 可接收循环里构造的墙列表（`a762910-q409950-s05-b1.tex:181-189`）。缺少的 `add*` 一行就能补：`function ld.graph3d:addArc(...) return self:addPolyline(ld.path3d(ld.arc3db(...),100),options) end`（`d313-*-c18089286-b1.tex:28-32`）。

### 7.12 可见性、截面与投影（语料变体）

> 这些示例用到的方法可在 `luadraw_graph3d.lua`、`luadraw_frustum_and_co.lua` 和 `luadraw_lines3d.lua` 中按名称查找。

- **全局隐藏线默认值：** 构造器之后设置 `ld.Hiddenlines=true; ld.Hiddenlinestyle="dashed"`，可为 `Dedges` 及 `addFacet` 等场景元素提供默认值。各方法对 `hidden` 的处理不同，不能假定显式 `false` 总会覆盖全局设置。`Dpoly` 按模式 0、2、4 绘制隐藏棱，不受一个通用全局开关控制（`luadraw-v3.8/files/luadraw_graph3d.lua`，`Dedges`、`addFacet`、`Dpoly`）。历史示例：`d054-*-c14222074-b1.tex:8`、`d058-*-c14256814-b1.tex:26,37`。
- **用重画顺序，不用透明度。** 先填实体（`mode=5`），画遮挡物，再 `Dpoly(P,{mode=0,edgestyle=ld.Hiddenlinestyle})` 重画，虚线棱就出现在正确的层：`d054-*-c14222093-b1.tex:14-16`、`d054-*-c14222156-b1.tex:24-27`。
- **§7.5 之外的 Classifyfacet 变体。** (a) `Classifyfacet` 后接 `cutfacet(V,plane)` 保留平面上方的可见部分，其 `border` 可填渐变（`a747734-q747688-s08-b2.tex:10-14`、`a749068-q749064-s12-b1.tex:17-23`）；(b) 在 `Dscene3d` 内用 `addPolyline(border(V),{hidden=true})`（`a749232-q432511-s05-b1.tex:16-21`）；(c) `border(V1)` 填 `"ball color=.."` 勾出球冠轮廓（`a749588-q729038-s04-b1.tex:33-35`）。弯曲图元的第三条轮廓路线：投影底圆，`T=tangent_from(A,function(t) return g:Proj3d(Mc(R,t,H)) end,-pi,pi)` 给出两条母线（`d224-*-c16080890-b1.tex:15-24`）。
- **法向变化时的可见性。** §7.5 的平面判别对曲面失效。用有限差分取法向（`N=pt3d.prod(B-A,C-A)`，`B=f(x+h,y)`，`C=f(x+h,y+h)`），测试 `g:Cosine_incidence(N,A)>0`，再 `Lv,Lh=ld.split_points_by_visibility(L,visible)`（`d291-*-c17657460-b1.tex:19-24,53-57`）。中心投影下 `Cosine_incidence` 使用相机位置（`luadraw_central_perspective.lua`），球的轮廓是 `ld.interSS({C,R},{(ld.camera+C)/2,abs(ld.camera-C)/2})`（`d295-*-c17753904-b1.tex:39-41`）。
- **用求解找轮廓。** `ld.solve(function(t) return pt3d.det(g.Normal,T+Mc(r,t,0),Mc(r,t+pi/2,0)) end,-pi,pi)` 给出圆与轮廓相交处的两个参数；把端点交给 `Darc3d` 或 `Dpath3d`（`d108-*-c14550040:22-24`、`d288-*-c17604343-b1.tex:20-27`）。
- **截面曲线。** `Intersection3d(solid,plane)` 返回带 `.visible/.hidden` 的边，用 `g:Dedges(I,{hidden=true,color=})` 画。球的三个大圆就是三个平面 `{O,vecI}`、`{O,vecJ}`、`{O,vecK}`，三行各用一种颜色画出（`a748039-q735927-s08-b1.tex:14-23`、`a749588-q729038-s04-b1.tex:26-39`）。`ld.cutpolyline3d(curve,{Origin,g.Normal})` 把开曲线分成前后两段；`ld.clippolyline3d(L,g:Box3d())` 把它裁到窗口内（`a765334-q765325-s04-b1.tex:28`、`a764420-q764412-s06-b1.tex:21`）。`ld.merge3d(lists)` 把若干段拼成一条可填充的轮廓（`d272-*-c17197290-b1.tex:41`）。
- **曲面上的闭曲线。** 用 `ld.pxy(P,z)` 投影平面多边形，`ld.prism(poly,M(0,0,4))` 拉伸，对曲面 `clip3d`，`ld.border(S2)` 就是边界曲线，一次 `Dpolyline3d`（`d291-*-c17646319-b1.tex:31-36`）。两条这样的边界之间的带，用 TikZ 奇偶规则一条路径即可：`Dpath3d(ld.concat(polyline2path3d(border(S2)),polyline2path3d(border(S1))),"even odd rule, fill=red, draw=none")`（`d291-*-c17650980-b1.tex:17-25`）。由几段拼成的闭曲线写成一个参数函数：`local tri=function(t) if t<1 then return fAB(t) elseif t<2 then return fBC(t-1) else return fCA(t-2) end end`，再 `g:Dparametric3d(tri,{t={0,3}})`。
- **平行截面 = 缩放。** 金字塔中平行于底面的截面是 `ld.scale3d(base,k,apex)`，不必切（`d225-*-c16407887-b1.tex:15-16`）。与墙面共面而 z-fighting 的面片，绕一点缩小并抬高，`scale3d(P,0.99,h/2*vecK)`（`d225-*-c16406372-b1.tex:17`）；两个切开的半块之间的接缝，在切平面上画一条白线段盖住（`d317-*-c18166438-b1.tex:23-34`）。
- **切点与轮廓：** `g:Cone_tangency(B,R,V,H)`、`g:Cylinder_tangency(B,R,V,H)`、`g:Frustum_tangency(B,R,r,V,H)` 中，`B`、`H` 是两端底面圆心（圆锥的 `H` 为顶点）。直柱、直锥、直圆台可省略底面法向 `V`。若存在柱面切点，四点的顺序为 `{M1,M2,M1+(H-B),M2+(H-B)}`。`g:Sphere_tangency(C,R,P)` 的 `P` 是截平面。柱、锥、圆台的轮廓表含 `side`、`section`、`visible`、`hidden`、`tangency`、`angle` 及 v3.7 新增的 `hiddenside`、`hiddensection`，可分开绘制：`g:Dpath3d(cone.side,"bottom color=blue, top color=red")` 填渐变，`g:Dpath3d(cone.hidden,"dashed")` 画虚线（`a765584-q701093-s04-b1.tex:14-17`）。球的轮廓表不同，只有 `visible` 和 `data`（`luadraw-v3.8/files/luadraw_frustum_and_co.lua`）。局部标架可用 `ld.orthoframe({B,V})` 取得。
- **阴影。** 用 `ld.proj3dO(A,{z0*vecK,vecK},A-light)` 投影，取 `cvx_hull3d(ftransform3d(P.vertices,proj))[1]`，构造光束 `pyramid(shadow,light,true)`，由 `Classifyfacet(beam)` 分层；`if not g:Isvisible(shadow) then shadow=reverse(shadow) end` 修正朝向（`d148-*-c14983235-b1.tex:24-47`）。球的阴影是把圆 `interSS(S,{(light+C)/2,abs(C-light)/2})` 投影得到（`d148-*-c14977225-b1.tex:15-23`）。
- **投影方式：** `viewdir={"yz",0.65,50}` 是带比例和角度参数的斜二测视图，另有 `"xz"`、`"xy"`、`"iso"`。v3.7 新增 `"yx"`、`"zx"`、`"zy"`、`"osi"`、`"yOx"`、`"zOx"`、`"zOy"`，用于对应的反向视图（`luadraw-v3.8/files/luadraw_graph3d.lua`，`perspective`、`Setviewdir`）。字符串或 `{字符串,k,alpha}` 交给 `perspective`，`{theta,phi}` 为正投影。
- **同一物体多个视图。** 用 `g:Shift` 排版面板，每个面板设 `g:Setviewdir(…)`，朝向用 `Savematrix/Rotate3d/Restorematrix`：`a766533-q766527-s03-b2.tex:25-27`、`a766885-q212356-s04-b1.tex:50`。分解图是每个面板 `g:Shift(Z(tx,ty)); draw; g:Shift(-Z(tx,ty))`（`d306-*-c18021188-b1.tex:23-46`），连续 `g:Shift3d(3*vecJ)` 可把立体沿一条线摆开。
- **面片附带数据。** 在面片末尾附加数据，交给 `g:Sortfacet` 排序，再用 `table.remove(F)` 取回：`a766885-q212356-s04-b1.tex:26`、`d293-*-c17679729-b1.tex:17,24-29`。

### 7.13 2D 辅助函数、球面模块、展开图与构造器选项

> 核心几何函数和绘图方法在 `files/`，球面和多面体展开模块在 `files/extensions/`。

- **曲线一次调用。** `g:Dcartesian(f,{x={a,b},nbdots=,discont=true,nbdiv=,draw_options=,clip=})`；`discont=true` 在渐近线处（`1/x`、`tan`）断开折线，不必手工收缩定义域（`luadraw_graph.lua`；`a755221-q755217-s09-b1.tex:15`、`d344-*-c18581711-b1.tex:23`）。`Dparametric` 用 `t={a,b}` 指定参数区间，而不是 `x={a,b}`。`ld.cartesian`、`ld.parametric`、`ld.implicit` 是计算孪生，返回点列。`g:Dtcurve(L,{showdots=,draw_options=})`，`L={pt1,{t1,a1,t2,a2},pt2,…}`，是带指定切向长度与角度的曲线（`tcurve.tex`；`ld.tcurve` 是可供 `interDL` 使用的计算形式：`d285-*-c17452417-b1.tex:27-36`）。`ld.curvilinear_param(L)` 返回 `f:[0,1]->L`，于是 `Dparametric(f,{t={a,b}})` 能给路径的任意子段换样式（`a758842-q758837-s05-b1.tex:12-17`）。
- **区域即数据。** `ld.polyreg(center,vertex,n)` 正多边形；`ld.sss_triangle`、`ld.sas_triangle`、`ld.asa_triangle` 返回 `{A,B,C}`，`A=0`；`ld.hom(L,k,center)` 作用于整张列表，迭代函数系统就是 `T=ld.concat(hom(T,0.5,A),hom(T,0.5,B),hom(T,0.5,C))`（`Sierpinski.tex`）；任意映射的多份拷贝可用 `ftransform`（`d168-*-c15334856-b1.tex:15-25`）。`ld.cutpolyline2(R,f,"<",true)` 用函数曲线裁剪区域（`cutpolyline2.tex`）；`ld.domain3(f,g,a,b)` 是两曲线之间的轮廓；`ld.line2strip(L,wd,closed,ends,mode)` 是等宽带，容差边框就是外带 + 内带 + 填充（`a755089-q540697-s04-b1.tex:18-22`）；`ld.delaunay(points)` 给三角形，`ld.voronoi(points,window)` 给 `{site,cell}` 对（`delaunay.tex`、`voronoi.tex`）。
- **由点确定直线与圆。** `g:Dline(A,B,opts)` 是过两点的整条直线，`g:Dline({A,u})` 是点加方向；`g:Dmed(A,B,opts)` 中垂线；`g:Dcircle(A,B,C,opts)` 或 `Dcircle({A,B,C})` 过三点的圆；`g:Dsquare(a,b,sens,opts)`；`ld.perp(D,A)`、`ld.proj(P,D)`（`orthocentre.tex`、`a758274-q758255-s08-b1.tex:26`）。
- **填充样式。** `g:Filloptions(style,color,opacity,evenOdd)` 设置随后的填充：`"full"`、`"none"`、`"gradient"`（此时第二个参数是渐变样式），以及阴影线 `"horizontal"`、`"fdiag"`、`"bdiag"`，配 `Dpolyline(P,true,"draw=none")` 绘制；用 `Filloptions("none","black",1)` 复位（`luadraw_graph.lua`；`cutpolyline.tex`、`d113-*-c14597207:15-19`）。TikZ 图案也可直接放进 `draw_options`：`"pattern=north west lines,pattern color=gray"`。沿曲线的标记只需一个选项串：`"decorate,decoration={markings,mark=between positions 0 and 1 step 8mm with {\\fill circle (1.8pt);}}"`（`a751726-q751702-s04-b1.tex:79-82`）。
- **标签与旋转坐标系。** `g:Labelangle(a)` 让标签绕锚点旋转（`Restorematrix` 之后务必复位为 `0`）：`d297-*-c17843711-b1.tex:20,30`。`g:Labeldir({u,v})` 设置标签基向，在 3D 平面上画 2D 坐标轴时需要；更短的路线是 `g:BeginOnPlane({Origin,vecI,vecJ},{labeldir="auto"})` … `g:EndOnPlane()`（`luadraw_graph3d.lua`；`d217-*-c15995179-b1.tex:16`，`d338-*-c18516339-b1.tex:21-30` 每个平面各带 `view={…}`）。`ld.defaultlabelshift=0` 去掉默认偏移，`ld.siunitx=true` 让刻度标签走 `\num{}`（`luadraw_graph2d.lua`、`luadraw_real.lua`）。`Daxes` 接受 `legendangle={deg,deg}`、`legendstyle={pos,anchor}`，以及单轴为 `"auto"` 的 `limits`（`d340-*-c18519151-b1.tex:11-19`）。
- **斜坐标轴。** 先 `g:Setmatrix({0,1,1+i})` 一次，之后 `Dgrid`、`Daxes`、`Dcartesian`、`Dcircle` 都按斜坐标渲染（`axes_non_ortho.tex`）。同一几何画两次是 `Dpath(C); Setmatrix(m); Dpath(C)`，不要再写第二份点列（`a749885-q749872-s09-b1.tex:11-13`）。
- **函数的矩阵。** `ld.matrix3dof(f)` 把仿射点映射变成矩阵，`g:Composematrix3d(m)` 把它复合到当前矩阵；`Shift3d`、`Rotate3d`、`Scale3d` 就是这样实现的（`luadraw_graph3d.lua`；`a764016-q359115-s04-b1.tex:29`）。用 `g:IDmatrix3d()` 复位。
- **球面模块细节。** 先 `g:Define_sphere{center=,radius=,color=,mode=,edgewidth=,hiddenstyle=,opacity=,show=}` 一次，再调用 `DS*`（`DScircle`、`DSarc`、`DSpolyline`、`DSfacet`、`DScurve`、`DSregion`、`DSdots`、`DSplane`），最后 `g:Dspherical()` 把分好前后层的部件一次输出。`show=false` 得到不可见遮挡体：`DS*` 元素被它遮挡，可见曲面另外绘制（`a759957-q759936-s06-b1.tex:15-19`）。`DScircle({P,axis})` 由一点和一个方向确定圆；`{out=t}` 返回它的两个切点（`d162-*-c15268110-b1.tex:20-21`、`d172-*-c15442327-b1.tex:19-26`）。`ld.sM(lon,lat)` 构造球面点，`ld.toSphere(A)` 把任意点抬到球面，`ld.map(ld.toSphere,L)` 处理整条曲线（`d295-*-c17736042-b1.tex:22-29`）；`ld.projstereo(L,{C,R},N,h)` 投影到平面，`ld.inv_projstereo` 是其逆。在整个 `DS*` 家族外套一个缩放矩阵（`Setmatrix3d({Origin,3*vecI,vecJ,vecK})`）即可画出椭球（`a757747-q655921-s04-b1.tex:12-16`）。
- **展开图。** `g:Dpolyhedron_net(P,{tabs=true,opening=,rotate=,model=,facet_name=,edge_name=,tabs_options=,facet_options=})`：`opening∈[0,1]` 半展开，`model` 指定展开顺序，`facet_options` 可以是字符串或选项表（`luadraw_cvx_polyhedra_nets.lua`；`parallelep_net.tex`、`parallelep_net3.tex`）。
- **构造器选项：** `margin={top,right,bottom,left}`（或单个数字）、`bg="color"`、`bbox`、`pictureoptions` 属于 `graph:new` / `graph3d:new`，不是 TeX 环境选项。`luadraw-v3.8/files/luadraw_base.lua` 的 `new` 按此顺序解包边距，默认各边 0.5 cm、`bbox=true`；不一致的注释或手册文字不能覆盖实现。TeX 的 `exec` 决定本次编译是否执行 Lua，`auto` 只在 `exec=false` 时决定是否载入已保存的文件（见 §3）。
- **占用数据。** 在构造数据时就决定可见性：用 0/1 数组描述方块，只生成与空格相邻的面；剩下的交给 `backcull`，不需要任何隐藏线代码（`boite_sucres.tex`、`cubes_empiles.tex`）。

### 7.14 排版、约束列表与原生 TikZ

> 标为*线程内*的函数由讨论作者自定义。库的绘图方法请查 `luadraw_graph.lua` 和 `luadraw_graph3d.lua`。

- **绘制不等式交集：** `g:Dinequalities({f1,">",f2,"<"},args)` 画出交集，不返回轮廓。选 `useclip=true` 时，每个不等式开一层裁剪，填充一次窗口，再逐层结束裁剪，留下的就是交集（`d245-*-c16856324-b1.tex:24-39`）。对线性约束，可用 `luadraw_linprog` 的 `g:DlinprogHalfPlanes` 画边界并填色；`inverse` 的方向见 §2.1。
- **讨论 #298：构造并标注解域。** 示例自定义的 `ld.constraint(expr)` 在 `<` 或 `>` 处分开可信公式，求出线性系数，交给 `ld.lineEq` 构造有向直线。从 `P=g:Box2d()` 开始，对每条边界 `D` 取 `P=ld.cutpolyline(P,D,true)`，逐次保留所选半平面内的多边形。最后直接填充 `P`，或用它的路径反向裁剪，给解域外填色（`d298-*-c17916655-b1.tex:18-63`）。用 `g:Dline(D,options)` 画边界，把不等号换成 `=` 就得到标签。若 `math.abs(cpx.arg(dir))>math.pi/2`，取反 `dir` 并设 `pos="S"`，文字便不会倒置（`d298-*-c17934295-b1.tex:66-93`）。后续示例自定义了 `g:Dconstraints(expr,opts,…)`：用 `select("#",...)` 数参数，奇数个参数时，末项是接收解域的表。这个版本调转了直线方向来填充被排除的一侧，因此解域要取裁剪的**第二个返回值**（`d298-*-c17941344-b1.tex:22-36,55-59,86-109`）。
- **实数轴上的子集**（*线程内* `interval(x1,x2,y,left,right,opts)`）：该函数由位置参数演变为一个选项表 `{legend=,leftlabel=,rightlabel=,pattern=}`，使用了六次，过得了三次门槛；`g:Getview()` 返回窗口，`math.huge` 端点因此能夹到边缘，`0.25/g.Xscale` 把 cm 换算成用户单位给箭头留空间（`d299-*-c17871538-b1.tex:14-38`）。
- **画一次，摆多处。** 一条路径或一个图形作为数据，在两次绘制之间用 `Setmatrix`、`Shift` 或 `Scale`：逐层缩小的嵌套拷贝是 `for k=1,nb do g:Dpath(band,…); g:Scale(0.65) end`（`d138-*-c14899715-b1.tex:9-14`）；N 重对称是 `t=table.copy(C); for k=1,N-1 do t=ld.concat(t,ld.rotate3d(C,k*360/N,axis)) end`（`a759151-q714248-s11-b3.tex:31-34`）；平铺是 `concat(base,shift3d(base,k*vecI),shift3d(base,-k*vecI))` 再一次 `Dfacet`（`d140-*-c15060325-b1.tex:29-45`）。`ld.ftransform3d(path,f)` 在 `f` 里加 `isPoint3d` 判断后，可整体平移含指令字符串的路径（`a755346-q755343-s08-b1.tex:31-36`）。
- **按角点上色。** 用四个顶点颜色拼出 `"upper left=c1,upper right=c2,lower left=c3,lower right=c4"` 得到双线性色块；用键为 `x.."/"..y` 的记忆表存已算的值，`cutfacet` 新生成的顶点在未命中时重新计算（`d104-*-c14977791:26-39,62-79`、`d111-*-c14570983:20-39`）。
- **屏幕空间坐标轴。** 对 `g:Proj3dV(vecI)`（以及 `vecJ`、`vecK`）用 `g:Dgradline`，不用 `Daxes3d` 就得到带刻度的斜轴，配 `Dballdots3d` 画刻度点，每根轴各设 `Linecolor/Labelcolor/Labeldir`（`a757441-q757434-s08-b1.tex:18-20`、`a757478-q757445-s04-b1.tex:16-27`）。沿投影轴方向、距离固定的标签用 `kx=(R+1)/cpx.abs(g:Proj3d(vecI))`（`d110-*-c14559937:35-39`）。
- **库里没有对应调用时写原生 TikZ。** `g:Writeln("\\begin{scope}[cm=…]")` 再写 `"\\pgflowlevelsynccm%"`，在平面上打开一个 2D 坐标系；矩阵来自 `g:Proj3dV` 和 `Mtransform`；以 `"\\end{scope}"` 收尾（`d302-*-c17987406-b1.tex:13-39,58-60`）。图形背后放一张 PNG：`g:Writeln("\\node[…] at "..g:Coord(Z(..)).."{\\includegraphics{render.png}};")`，曲面交给 POV-Ray，清晰的曲线由 Luadraw 叠在上面（`a759326-q759308-s10-b1.tex:17`）。优先用 `BeginOnPlane`（§7.13）。
- **TeX 与数字：** 合成数据可在 `luacode*` 块中用 `io.open` 写 CSV，再用 `string.gmatch('([^,]+)')` 读回（`a757330-q757325-s13-b1.tex:8-39`）。点字段 `P.x`、`P.y`、`P.z` 可拼入标签字符串 `"$P("..I.x..","..I.y..")$"`。多图文档可一次定义 `\def\shortcuts{local ld = luadraw …}`，在每个**未加星的 `luadraw` 块**开头使用；`luadraw*` 不展开该宏（`d185-*-c17998535-b1.tex:20` 为历史示例）。

### 7.15 语料中出现的扩展模块调用

> 扩展模块需先 `require` 再调用。选项默认值请查目标版本的扩展源码（快照中位于 `luadraw-v3.8/files/extensions/`）；本节列出的核心绘图方法不依赖扩展。

- **2D 图形。** `g:Drectangle(a,b,c,opts)`（`a`、`b` 为相邻顶点，对边过 `c`）、`g:Dwedge(B,A,C,r,sens,opts)`（扇形，一条带 `"ca"` 的 `Dpath`）、`g:DplotXY(X,Y,opts,clip)`（穿过点 `(X[k],Y[k])` 的折线；`luadraw_fields` 版本的 `X` 还可以是标签）（`luadraw_graph.lua`；`luadraw_fields.lua`）。
- **平滑色彩填充（`luadraw_shadedforms`）：** `g:Dshadedpolyline`、`g:Dshadedrectangle`、`g:Dshadedregion` 使用调色板填充。`Dshadedrectangle` 的 `values` 为 `(x,y)->数值`，网格默认 `{15,15}`；自 3.6 起默认 `bilinear=true`，需加载 `\usetikzlibrary{shadings}`，或改用 `bilinear=false` 逐格单色填充。`Dshadedregion` 将选项传给矩形方法（`luadraw-v3.8/files/extensions/luadraw_shadedforms.lua`，同名方法）。
  需要色标时，用 `bar="right"` 等值选择方位，`bardist` 调整间距，`baroptions` 传入 `Dcolorbar` 选项。先定义 `local range={}`，再传 `out=range`，就能取回采样的最小值和最大值，不必重算网格。
- **大数据量（`luadraw_pdfliteral`）。** `g:Dliteralpolyline(poly1,args1,poly2,args2,…)`，`args={fill=,draw=,close=}`（颜色为 RGB 表，`"none"` 表示关闭）、`g:Dliteraldots({dots1},{color=,width=},…)`、`ld.graph3d:Dliteralfacet(F1,args1,…)`（选项同 `Dmixfacet`）（`luadraw_pdfliteral.lua`）。
- **弹簧与链（`luadraw_coils_chains`）。** `g:Dcoil(list,R,opts)` 与 `g:Dcoil2`、`g:Dchain(list,link_length,opts)` 与 `g:Dchain2(L,R,opts)`；`list={start,nb1,end1,…}` 或 `{折线,圈数}`（`luadraw_coils_chains.lua`）。
- **线性规划（`luadraw_linprog`）。** `g:DlinprogHalfPlanes(constraint1,opts1,…)`，约束是字符串 `'a*x+b*y<c'`；`g:DlinprogRegion(constraints,opts,objectives,objective_opts)`、`g:DlinprogObjectiveLine(obj,opts)`；3D 用 `ld.linprogSolve3d(constraints,x1,x2,y1,y2,z1,z2,objectives)`（`luadraw_linprog.lua`）。手写 §7.14 的 `ld.constraint` 循环之前先试这些。
- **对数坐标（`luadraw_log_axes`）。** `g:Beginlogview("logx"|"logy"|"logxy",x1,x2,y1,y2,opts)` … 对应的结束调用，之后 `Dlogpolyline`、`Dlogdots`、`Dlogline`、`Dloglabel` 直接用数据坐标绘制（`luadraw_log_axes.lua`）。
- **带装饰的弧（`luadraw_decorations`）。** `graph.Ddecoratedarc = graph.Darc` 与 `graph3d.Ddecoratedarc3d = graph3d.Darc3d` 是装饰版本的别名，`require` 之后普通的 `Darc`/`Darc3d` 就接受选项表（`luadraw_decorations.lua`）。
- **小工具。** `ld.bezier3d(a,c1,c2,b,nbdots)` 对 3D 贝塞尔曲线取样；`g:Dfrustum(A,R,r,V,B,args)` 是线框圆台（面片版本是 `ld.frustum`）；`g:Adjust_color(F,color,contrast,twoside)` 返回 `Dfacet` 使用的明暗颜色、法向和系数，自定义面片要与 `Dfacet` 保持一致的着色就用它（`luadraw_lines3d.lua`；`luadraw_frustum_and_co.lua`；`luadraw_graph3d.lua`）。

---

## 附：速查清单

- [ ] 第一行 `local ld = luadraw`；只 local 用到的快捷方式；用到的 `math.*` 已在开场白 local，正文零 `math.`
- [ ] 图对象 `g`（或语义名）为 `local`；构造器只接收一个选项表；显式填写 `name=` 以稳定保存文件名，这是风格约定，不是 API 强制要求
- [ ] 结构选项进 table、TikZ 外观进 `draw_options` 字符串；**只写非默认项**；nil=保持；样式切换少而集中
- [ ] 线宽 ×10；**落在档位上必须写 TikZ 简写**（thick/ultra thick/very thick/semithick/thin…）且优先选档位粗细；角度用度且取 5 的倍数；绝对值取 0.5 的倍数；换算只用 `ld.deg/ld.rad`
- [ ] 计算 `ld.*`、绘制 `g:D*`、场景 `g:add*`；动手前先查 API 有没有现成函数
- [ ] 写循环或手搭点列之前，先查 §7.10–7.15 有没有现成的计算侧构造器、一次调用的 `D*` 图元或 `Dscene3d` 元素
- [ ] Save/Restore、Begin/End 严格配对；矩阵用完 `IDmatrix*` 复位
- [ ] 画家顺序绘制；**非必要不加注释**，仅极关键 trick 旁少量注释且只写为什么；代码整体简洁
- [ ] 非必要不设中间变量：选项串不足三次就地内联、超过三次改循环/表驱动；除开场白外不声明选项类 local，不做无用封装
- [ ] 目标是代码短且可读：要画三个及以上且文件因此变短才封装；helper 的参数是数据，不是绘图回调；不闭包捕获一堆外层 local；不给单个 luadraw 调用（`Dlabel3d`）套局部封装
- [ ] 两图并排用 `g:Shift`；`Saveattr/Viewport/Coordsystem/Restoreattr` 只用于真正独立的面板
- [ ] 几何先定义成数据，再声明式渲染（`Dscene3d`、`Classifyfacet`）；不手写标注偏移，`viewdir` 够用就不 `Rotate3d`
- [ ] 默认值现场查当前手册和实现，代码优先于注释；不凭语料示例推断；逐次 `hiddenstyle` 仅用于有意覆盖全局默认值
- [ ] 同族短调用 `;` 串联；(text, anchor, options) 三元组按行；(对象,选项)对收集后 `table.unpack`
- [ ] 最后一行 `g:Show()`（或 `g:Save()`）；动画收尾 `g:Sendtotex(); g:Cleargraph()`；先生成保存文件，再选择 `exec=false`
- [ ] 变量：数学单大写字母、语义角色小写英文；无法语残留；无漏 `local`
- [ ] 骨架带 `\usepackage{fourier-otf}`；提交前跑一遍：Lua 注释是 `--`
