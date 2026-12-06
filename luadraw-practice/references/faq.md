# luadraw 常见问题 FAQ

以用户指定版本为目标；未指定时，排查项目实际加载的包。本页的签名、示例和具体缺陷依据随附 [3.8 源码](../luadraw-v3.8/files/) 和 [API 速查表](api-reference.md)。遇到相似报错，先对照目标版本的手册、`.sty` 与相关 Lua 模块，不要单凭版本号判断成因。

目录：[安装](#一环境安装与配置) · [编译错误](#二编译错误排查) · [Lua 语法](#三lua-语法问题) · [渲染](#四图形与渲染) · [扩展](#五扩展模块) · [调试与缓存](#六性能与调试)

---

## 一、环境安装与配置

### Q1: 如何安装 luadraw？

**方式 A — TeX Live / MiKTeX 包管理器（推荐）**

luadraw 已包含在 TeX Live 和 MiKTeX 中。安装 TeX Live 后执行：

```bash
tlmgr install luadraw
```

MiKTeX 用户：

```bash
mpm --install=luadraw
```

**方式 B — 安装本项目随附的 3.8**（从仓库根目录运行）

```bash
cd luadraw-practice/luadraw-v3.8
l3build install          # 需要 l3build
```

或手动复制：
- `files/` → `texmf/tex/lualatex/luadraw/`
- `doc/` → `texmf/doc/lualatex/luadraw/`

包管理器安装的版本不一定与仓库相同。在项目目录用 `kpsewhich luadraw.sty` 定位文件，再从 `.log` 核对实际加载的路径和版本；只有选择随附包时才应预期 `2026/12/06 version 3.8`。按任务检查模块，例如绘制球棍模型才需 `kpsewhich luadraw_mol.lua`；所用模块和 `.sty` 应来自同一安装。随附包的 3D 类需用 `\usepackage[3d]{luadraw}` 加载。

### Q2: luadraw 依赖什么？

- **LuaLaTeX**（必须）— 不支持 pdflatex 或 xelatex
- **TikZ / PGF** — 通常随 TeX 发行版安装
- **l3build**（仅源码安装时需要）

### Q3: 如何用 LuaLaTeX 编译？

```bash
lualatex mydoc.tex
```

在编辑器（如 TeXstudio / VS Code LaTeX Workshop）中，确保编译器设为 `lualatex` 而非 `pdflatex`。

### Q4: 如何确认 luadraw 已正确安装？

先核对目标 `.sty` 提供的环境及图形类，再编译最小测试文件。以下示例使用随附实现的 `luadraw*`：

```latex
\documentclass{article}
\usepackage{luadraw}
\begin{document}
\begin{luadraw*}{name=test}
  local ld = luadraw
  local g = ld.graph:new{window={-3,3,-2,2}, size={6,4}}
  g:Daxes()
  g:Dcartesian(function(x) return x^2 end, {x={-3,3}, nbdots=50})
  g:Show()
\end{luadraw*}
\end{document}
```

如果输出一条抛物线即安装成功。

---

## 二、编译错误排查

### Q5: `! LuaTeX error ... module 'luadraw' not found`

**原因**：Lua 找不到 luadraw 包。

**解决**：
1. 确认用 `lualatex` 编译，而非 `pdflatex`
2. 运行 `tlmgr install luadraw` 或重装
3. 刷新 TeX 文件名数据库：`mktexlsr`

### Q6: `! LuaTeX error ... attempt to index global 'graph' (a nil value)`

**常见原因**：图例使用全局 `graph`，而加载的实现通过 `luadraw` 导出类。先查实际模块的导出位置。

**迁移示例**：v3.0 的命名空间变更可导致此错误；当目标实现导出 `luadraw.graph` 时，按下例改写：

```lua
-- 旧写法（v2.x，已废弃）
local g = graph:new{...}

-- 新写法（v3.0+）
local ld = luadraw
local g = ld.graph:new{...}
```

### Q7: `! LaTeX error: Environment luadraw undefined`

**原因**：未加载包或编译器不对。

**解决**：
1. 导言区添加 `\usepackage{luadraw}`
2. 确保用 `lualatex` 编译

### Q8: 虚数单位、3D 点或方法调用出现 nil 错误

2D 使用 `ld.cpx.I`、`ld.cpx.Z(x,y)`，3D 使用 `ld.pt3d.M(x,y,z)`。不要使用不存在的 `ld.I`、`pt3d.point3d`。

```lua
local ld = luadraw
local p = 3 + 2*ld.cpx.I
```

调用不存在的方法还可能报 `__index chain too long; possible loop`。先核对名称：函数图是 `Dcartesian`，参数曲线是 `Dparametric`，框形坐标轴用 `Daxes(nil, {drawbox=true})`，不是 `Dfunction`、`Dparamcurve`、`Dboxaxes`。

### Q9: 图形未出现在 PDF 中

**排查清单**：
1. 确认调用了 `g:Show()` 或 `g:Sendtotex()`
2. 检查 `window` / `window3d` 范围是否包含绘制内容
3. 确认 `\begin{luadraw}{name=...}...\end{luadraw}` 正确闭合
4. 查看 `.log` 文件中是否有 Lua 错误（Lua 错误有时不会中断编译）

---

## 三、Lua 语法问题

### Q10: 函数与表方法有什么区别？

luadraw 使用**冒号语法**调用对象方法，用**点语法**调用模块函数：

```lua
local ld = luadraw

-- 对象方法（冒号语法，有 self）
local g = ld.graph:new{window={-1,1,-1,1}}
g:Daxes()           -- g 是 self

-- 模块函数（点语法，无 self）
local pts = ld.linspace(0, 1, 10)
```

### Q11: 如何传递 options 表？

Lua 中 `func{...}` 等价于 `func({...})`，仅当表是唯一参数时可省略括号。但位置参数表与命名选项表**不等价**：

```lua
g:Dcartesian(math.sin, {x={-3,3}, nbdots=100, draw_options="blue"})
g:Dparametric(function(t) return ld.cpx.Z(math.cos(t),math.sin(t)) end,
  {t={0,2*math.pi}, nbdots=100})
g:Dpolyline({0,1,1+ld.cpx.I}, true, "fill=blue!20")
```

曲线的采样区间和点数用 `x` / `t`、`nbdots`；多段线的 `close` 是位置布尔参数，`draw_options` 是字符串。不要写成 `Dcartesian(f, {-3,3,100})`。

### Q12: 如何在 luadraw 环境中写多行 Lua？

先查目标 `.sty` 的环境定义。下例所用实现中，`luadraw` 与 `luadraw*` 都支持多行 Lua；执行纯 Lua 并生成缓存时，用不展开 TeX 宏的星号环境。需要展开宏时用非星号环境；只读缓存时另查跳过执行的分支（见 Q21）：

```latex
\begin{luadraw*}{name=multiline}
  local ld = luadraw
  local g = ld.graph:new{window={-2,2,-2,2}}
  g:Dcircle(0,1)
  g:Dlabel("$\\alpha$",1,{pos="N"})
  g:Show()
\end{luadraw*}
```

在上例的星号环境中，Lua 短字符串里的 TeX 反斜杠须写成 `\\`，也可用长字符串 `[[$\alpha$]]`。Lua 注释用 `--`，不是 `%`。非星号环境先经过 TeX 处理；长字符串不能保护内容免于 TeX 展开，要按该环境的读取方式核对 Lua 最终收到的文本。裸 `luacode*` 不会设置新的 `graph_name`，不要用它替代命名绘图环境后直接调用 `Show()`。

### Q13: 复数如何表示 2D 点？

luadraw 2D 坐标使用复数。虚数单位是 `ld.cpx.I`：

```lua
local ld = luadraw
local A = 1 + 2*ld.cpx.I
local B = 3 + 4*ld.cpx.I
g:Dpolyline({A,B})
```

---

## 四、图形与渲染

### Q14: 如何调整图形大小？

在 `graph:new` / `graph3d:new` 的 `size` 字段中设置（单位 cm）：

```lua
local g = ld.graph:new{
    window = {-5, 5, -3, 3},
    size = {10, 6},        -- 宽 10cm, 高 6cm
}
```

### Q15: 如何自定义坐标轴样式？

```lua
g:Daxes(nil, {
    drawbox = true,
    grid = true,
    gridcolor = "lightgray",
})
```

或自定义刻度标签：

```lua
g:Daxes({0,1,1}, {
    legend = {"$x$", "$y$"},
    arrows = "->",
})
```

### Q16: 3D 图形视角如何控制？

在 `graph3d:new` 中用 `viewdir`：

```lua
local g = ld.graph3d:new{
    viewdir = {"ortho",30,60},
    adjust2d = true,
}
```

- 正交投影是 `"ortho"`，不是 `"parallel"`；`{30,60}` 也是正交投影简写。
- 两角依次是方位角 `theta`、视线与正 z 轴的夹角 `phi`（度）；`phi` 不是仰角。
- 中心投影用 `{"central",theta,phi,d,target}` 或 `{"central",camera,target}`；`camera`、`target` 是 3D 点。
- 坐标平面投影用字符串，如 `"xOy"`；3.7 新增 `"yOx"`、`"zOx"`、`"zOy"` 等对称模式。不要把任意 3D 向量包在表里冒充 `viewdir`。

### Q17: 如何给面片着色？

**统一颜色**：

```lua
g:Dfacet(facets, {color = ld.Crimson, edgecolor = "yellow!70!black", edgewidth = 2})
```

**按值着色（调色板）**：

```lua
local color_func = function(facet)
    local G = pt3d.isobar3d(facet)
    return G.z
end
g:Dfacet(facets, {
    usepalette = {ld.rainbow, color_func},
    edgecolor = "gray",
    reverse = true,
})
```

`ld.surface()` 返回面片列表，直接传给 `Dfacet`；没有 `.facets`、`.bbox` 或 `.func` 字段。包围盒用 `{ld.getbounds3d(facets)}`。`ld.Gray` 是 RGB 颜色表，不是灰度调色板；可用 `{ld.Black,ld.White}` 构造灰度调色板。

### Q18: 图形模糊或渲染不完整

**可能原因**：
- 面片数量不足 → 增加 `linspace` 的采样数
- 面片方向（法线）反转 → 使用 `reverse = true`
- 多个对象互相遮挡 → 用 `Dmixfacet` 或 `Dscene3d` 统一处理深度排序；逐次调用 `Dfacet` 不会跨调用排序

---

## 五、扩展模块

### Q19: 如何加载扩展模块？

先在目标安装中查需要的模块，并按同版手册确认它返回构造器还是给现有类注册方法。以下是随附实现中的加载方式，按需选用：

```lua
require 'luadraw_decorations'          -- 装饰
local poly = require 'luadraw_polyhedrons'  -- 多面体（返回表）
require 'luadraw_spherical'            -- 球面
require 'luadraw_povray'               -- PovRay
require 'luadraw_linprog'              -- 线性规划
require 'luadraw_fields'               -- 向量场与梯度场
require 'luadraw_hyperbolicg'          -- 2D 双曲几何
require 'luadraw_mol'                  -- 球棍模型，需要 [3d]
```

`luadraw_polyhedrons` 返回构造函数表，例如 `poly.cube(C,S)` 的 `C` 是中心，`S` 是一个顶点，不是边长。其余这些扩展主要通过加载时给 `luadraw` 和绘图类添加方法来使用，无需保存 `require` 的返回值。

### Q20: decorations 模块加载后旧代码报错？

decorations 扩展 `Dpolyline`、`Dline`、`Dcircle` 等方法，保留基础位置参数调用，并支持命名选项表。例如 `g:Dpolyline(L, {close=true, label="$P$", draw_options="blue"})`；`label` 是字符串，位置和节点样式另用 `pos`、`node_options` 等字段。具体字段见 API 速查表。

### 为什么圆盘里的线不对，或分子的键端颜色不对？

- `ld.hg_mode` 是模块状态，不是图形选项。圆盘图在 `require 'luadraw_hyperbolicg'` 后设置 `ld.hg_mode="disc"`，后续上半平面图再设为 `"plane"`。切换模式不会转换已有点；用 `hg_plane2disc` 或 `hg_disc2plane` 转换。
- 建立 `local mol=g:newMol(0.25,0.07)` 后先调用 `mol.addAtom(A,"O")` 等登记所有原子，再 `mol.addBond({A,B})`；两个闭包都用点，不用冒号。若先加键，模块会在找不到端点时采用默认半径和灰色。`g:Dmol(mol)` 不依赖 POV-Ray。

### 为什么隐式曲线漏画，或切割出的交点不在曲面上？

- `ld.implicit(f,{xs,ys})` 直接收坐标列表；绘图方法写 `g:Dimplicit(f,{grid={xs,ys}})`。显式列表适合两轴步长不同的网格；3.8 的旧式计数网格会交换生成两轴列表时使用的点数，两个计数不同时可能取到 `nil`。
- `cutfacet2` 只按面片边上的变号找交点；其二分更新在中点函数值恰为零时仍会丢失根。这个 3.7 已知问题在 3.8 的 `luadraw_build3d.lua` 中仍可见。平面裁切用 `ld.cutfacet`。

---

## 六、性能与调试

### Q21: 编译很慢怎么办？

- 减少 `linspace` 的采样数（如 100 → 50）
- 避免在循环中反复创建图形对象
- 先用 `g:Show()` 生成 `.tkz`，随后用非星号 `\begin{luadraw}{name=图名,exec=false} ... \end{luadraw}` 复用；也可直接 `\input{_luadraw/图名.tkz}`。3.8 的 `luadraw.sty` 在 `exec=false` 分支只定义非星号环境的入口和出口；`luadraw*` 不宜配 `exec=false` 或继承 `noexec`。`Sendtotex()` 不保存缓存。

### Q22: 如何调试 Lua 代码？

在 luadraw 环境中使用 `print()`，输出会出现在 `.log` 文件中：

```lua
print("debug: value = " .. tostring(x))
```

也可用 `tex.print()` 直接向 PDF 输出文本：

```lua
tex.print("当前值: " .. tostring(x))
```

### Q23: 如何缓存中间数据？

```lua
local ld = luadraw
local f = assert(io.open(ld.cachedir .. "data.csv", "w"))
f:write("1.0 2.0 3.0\n")
f:close()
```

`ld.cachedir` 指向缓存目录，默认 `_luadraw/`，可通过包选项 `cachedir=目录名` 修改。以上代码适合放在 `luadraw*` 中。中间数据须显式读回；复用图形 `.tkz` 见 Q21。
