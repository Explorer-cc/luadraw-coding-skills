# corpus/ — 官方手册示例与社区案例

官方示例取自仓库随附的 [Luadraw v3.8 英文手册源码](../luadraw-practice/luadraw-v3.8/doc/src/body-en/)。每个文件首行标明来源；官方示例还标明原文行号。手册中的片段可能需要前文定义，不都是可单独编译的文档。两个社区目录保留作者原文。语料不随 skill 分发。

| 子目录 | 来源 | 文件数 | 命名规则 |
|---|---|---|---|
| `luadraw-doc-en/` | v3.8 英文手册的 132 个 `demo`、34 个 `Luacode` 和 16 个 `TeXcode` 块 | 182 | 有绘图 `name` 的示例按名称命名；其余按章节及代码块标识命名 |
| `luadraw-doc-history/` | 旧手册摘录中与当前同名示例正文不同的部分，保留原代码和出处，仅供对照 | 17 | 与 `luadraw-doc-en/` 中的对应文件同名 |
| `stackexchange/` | tex.stackexchange 用户 nidarfp（作者本人）全部 236 个回答中的代码块 | 281 | `a<回答id>-q<问题id>-s<票数>-b<块号>.<ext>` |
| `github-discussions/` | github.com/pfradin/luadraw/discussions 全部 246 个讨论中 pfradin 的评论代码块（673 条评论、410 个代码块） | 407 | `d<讨论号>-<标题slug>-c<评论id>-b<块号>.<ext>` |

扩展名约定（保证注释语法正确）：

- `.tex` — LaTeX/LuaLaTeX 文档或 luadraw 环境，头注释 `%`
- `.lua` — 纯 Lua 代码，头注释 `--`
- `.pov` — POV-Ray SDL，头注释 `//`
- `.obj` — Wavefront OBJ 数据，头注释 `#`
- `.txt` — 终端输出/纯文字说明，头注释 `#`
