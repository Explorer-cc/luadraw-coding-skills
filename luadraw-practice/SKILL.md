---
name: luadraw-practice
description: "luadraw 绘图实践指南。用 LuaLaTeX、Lua 和 TikZ 绘制 2D/3D 数学图形，涵盖函数曲线、参数曲面、多面体、球面与双曲几何、球棍分子模型、向量场及线性规划。编写 luadraw 代码、查找 API 参数、迁移示例或排查绘图错误时使用。不适用于不含 Lua 的纯 TikZ/pgfplots 绘图。"
---

# luadraw 绘图实践

## 版本与核对依据

用户指定了版本，就针对该版本编写；没有指定时，以项目实际加载的包为准。在项目目录用 `kpsewhich luadraw.sty` 定位候选文件，再从编译日志核对实际路径和版本。若与指定版本不符，指出差异，不把本机编译结果当作目标版本的验证。

按任务查目标版本的手册示例，再在同版 `.sty` 或 Lua 模块里确认环境定义、函数签名、返回值和选项读取位置。扩展要单独确认能否加载、是否注册了所需方法。接口不存在时，用目标版本已确认的基本图元实现；源码或匹配手册不可得时，说清哪些细节尚未核实。

[API 速查表](references/api-reference.md) 和以下仓库资料提供检索线索。随附 `luadraw.sty` 声明 `2026/12/06 version 3.8`，这只是本仓库示例的依据：

- `luadraw-v3.8/files/`：实际函数、方法和选项实现；扩展在 `extensions/`。
- `luadraw-v3.8/doc/src/body-en/`：英文手册源文件和示例。
- `luadraw-v3.8/doc/src/body-en/luadraw-doc-en-History.tex`：按版本列出的更新记录。
- [上游仓库](https://github.com/pfradin/luadraw)：发布与安装信息。

手册与实现不一致时，以目标版本的实现为准。下文的具体名称、模板和选项均按随附源码举例，不是跨版本接口清单。

## 核心规则

1. 使用 `lualatex` 编译；2D 加载 `\usepackage{luadraw}`，3D 必须加载 `\usepackage[3d]{luadraw}`。
2. 使用 `local ld = luadraw`。2D 复数构造器是 `ld.cpx.Z(x,y)`，虚数单位是 `ld.cpx.I`；3D 点构造器是 `ld.pt3d.M(x,y,z)`。
3. 对象方法用冒号，如 `g:Dcartesian(...)`；模块函数用点，如 `ld.surface(...)`。
4. 区分位置参数、命名选项表和 TikZ 字符串。不能把所有方法的末尾参数都写成 Lua 表。
5. 先查 `.sty` 如何读取环境正文。若目标实现将 `luadraw*` 交给 `luacode*`、`luadraw` 交给 `luacode`，纯 Lua 用前者，需要展开 TeX 宏才用后者。此实现两者都支持多行；Lua 注释用 `--`。不要把星号环境的标签转义方式照搬到宏展开环境。
6. 在环境内用 `g:Show()` 显示并保存 `.tkz`；`g:Sendtotex()` 只输出，不保存缓存。

## 快速上手

### 最小 2D 示例

```latex
\documentclass{article}
\usepackage{luadraw}
\begin{document}
\begin{luadraw*}{name=hello}
  local ld = luadraw
  local g = ld.graph:new{window={-3,3,-2,2}, size={8,5}}
  g:Daxes(nil, {drawbox=true, grid=true, gridcolor="lightgray"})
  g:Dcartesian(math.sin, {x={-3,3}, nbdots=200, draw_options="blue"})
  g:Show()
\end{luadraw*}
\end{document}
```

### 最小 3D 示例

```latex
\documentclass{article}
\usepackage[3d]{luadraw}
\begin{document}
\begin{luadraw*}{name=hello3d}
  local ld = luadraw
  local pt3d = ld.pt3d
  local S = ld.surface(function(x,y)
    return pt3d.M(x,y,math.sin(x)*math.cos(y))
  end, {ld.linspace(-3,3,30), ld.linspace(-3,3,30)})
  local g = ld.graph3d:new{
    window3d={ld.getbounds3d(S)}, viewdir={"ortho",30,60},
    adjust2d=true, size={10,8}
  }
  g:Dboxaxes3d({grid=true, gridcolor="gray"})
  g:Dfacet(S, {
    usepalette={ld.rainbow, function(f) return pt3d.isobar3d(f).z end},
    edgecolor="gray"
  })
  g:Show()
\end{luadraw*}
\end{document}
```

## 工作流程

### 1. 确认环境和绘图类型

| 需求 | 类或扩展 |
|---|---|
| 函数、参数曲线、2D 几何 | `ld.graph` |
| 参数曲面、旋转曲面、球/柱/锥/台 | `ld.graph3d` |
| 正多面体 | `ld.graph3d` + `luadraw_polyhedrons` |
| 凸多面体展开 | `luadraw_cvx_polyhedra_nets` |
| 球面区域、球面坐标轴 | `luadraw_spherical` |
| 路径标签、装饰、3D 角标 | `luadraw_decorations` |
| 线性规划 | `luadraw_linprog` |
| 外部光线追踪渲染 | `luadraw_povray`，另需 POV-Ray |
| 庞加莱上半平面或单位圆盘 | `ld.graph` + `luadraw_hyperbolicg` |
| 球棍分子模型 | `ld.graph3d` + `luadraw_mol` |
| 2D 向量场、梯度场 | `ld.graph` + `luadraw_fields` |

表中类和扩展是查找入口。确认目标版本提供所需扩展后按需加载；依赖 3D 类的扩展要在该类加载后引入：

```lua
local poly = require 'luadraw_polyhedrons' -- 返回构造函数表；第二个参数是顶点，不是边长
require 'luadraw_cvx_polyhedra_nets'
require 'luadraw_decorations'
require 'luadraw_spherical'
require 'luadraw_povray'
require 'luadraw_linprog'
```

### 2. 编写代码前确认数据结构

- 2D 函数：`g:Dcartesian(f, {x={a,b}, nbdots=n})`；参数曲线：`g:Dparametric(p, {t={a,b}, nbdots=n})`，其中 `p` 返回复数。
- 2D 多边形用 `g:Dpolyline(P, true, "fill=blue!20")`，线段/箭头用 `g:Dpolyline({A,B}, false, "->")`；`Dpoly` 是 3D 多面体方法。
- 标签顺序是 `g:Dlabel(text, point, {pos="N"})`，不是先点后文本。
- `ld.surface(f, mesh)` 和 `ld.rotcurve(p,t1,t2,axis,a1,a2,opts)` 返回**面片列表**，交给 `g:Dfacet(S, opts)`。用 `{ld.getbounds3d(S)}` 构造六元素包围盒。
- 多面体是 `{vertices=点列表, facets=顶点索引列表}`，交给 `g:Dpoly(P, opts)`；不要把 `P.facets` 当成 3D 点面片。
- 3D 点、线、路径分别用 `Ddots3d`、`Dpolyline3d`、`Dpath3d`，不是把 3D 点传给同名 2D 方法。
- `viewdir={"ortho",theta,phi}` 中 `phi` 是与正 z 轴的夹角，不是仰角。中心投影可用 `{"central",theta,phi,d,target}`；详见 API 速查表。
- `usepalette={palette, facet_to_number, minmax}` 中 `minmax` 可省略；RGB 表用于调色板和面填充，TikZ 绘制字符串/边线颜色使用颜色名。

### 3. 按版本查找接口

以下是随附 History 和源码记录的例子，不是版本号达到某值就能调用的判断表。用名称查目标源码；拼写、参数、默认值和已知缺陷都要对照实际实现：

- **3.6**：星形多边形、抛物线与路径参数化/分割、公共与平行切线、二分求根、仿射矩阵、开放管截面、平面绘图选项、球面可见/隐藏路径拆分及双线性着色。
- **3.7**：`poly2graph`、支持 TikZ 节点的 `Dpolyline2`、`Dmarkseg3d`、decorations 的 `Dangle3d`、`cutfacet2`、新增对称投影、柱/锥/台隐藏轮廓字段，以及 spherical 的 `Dhalf_sphere`、`Dquater_sphere`、`Deighth_sphere`。注意源码保留了 `Dquater_sphere` 的拼写，而 History 中的 `Dheighth_sphere` 应按实现改用 `Deighth_sphere`。
- **3.8**：双曲几何用 `ld.hg_mode` 选模型；球棍模型先加原子再加键。隐式曲线可按给定坐标网格采样，`inside3d/outside3d` 可按凸多面体裁剪面片来判断位置。另见速查表中的 `color2rgb`、向量场 `length`、半平面 `inverse`、`DSplane` 填充和球面 `gradient`。

### 4. 编译与排错

```bash
lualatex -interaction=nonstopmode -halt-on-error mydoc.tex
```

- 核对 `.log` 中加载的 `luadraw.sty` 路径与版本，排除项目副本与 TeX 发行版相互遮蔽。
- Lua 报错、`nil` 调用或 `__index chain too long`：先查真实方法名、加载选项及参数类型，见 [FAQ](references/faq.md)。
- 图形未显示：核对 `g:Show()`、窗口范围、环境的 `exec/auto` 选项。
- 若目标 `.sty` 和随附 3.8 源码一样，跳过执行时未初始化星号环境入口和出口，不要给 `luadraw*` 设置 `exec=false`，也不要让它继承 `noexec`。此时复用 `.tkz` 可用非星号 `luadraw` 配 `exec=false`，或直接 `\input{_luadraw/图名.tkz}`（按实际缓存路径调整）。
- 用 `print()` 输出调试信息；不要用不必要的 shell-escape 编译普通 TikZ 图形。

## 资源

| 文件 | 用途 |
|---|---|
| [API 速查表](references/api-reference.md) | 编写具体调用前查签名、参数类型、选项及版本变化 |
| [FAQ](references/faq.md) | 安装、命名空间、Lua/TeX 字符串、渲染、缓存和扩展排错 |
| `assets/template-2d-basic.tex` | 函数、参数曲线、2D 几何 |
| `assets/template-3d-surface.tex` | 参数曲面、旋转曲面、球/柱/锥 |
| `assets/template-3d-polyhedron.tex` | 五种正多面体、展开图、自定义多面体 |
| `assets/template-extensions.tex` | decorations、spherical、povray、linprog；双曲几何和球棍模型另见 [v3.8 配套示例](../skills/luadraw-coding/examples/version-3.8.tex) |

复制模板到 LaTeX 项目后用 `lualatex` 编译；POV-Ray 的外部渲染按模板中的可选说明执行。
