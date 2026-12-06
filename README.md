# luadraw-skills

面向 Luadraw 的绘图 skill：先构造几何对象，再选择绘制顺序和渲染方式，最后用 LuaLaTeX 验证输出。

当前版本 `0.1.0`，变更见 [CHANGELOG.md](CHANGELOG.md)。

## 仓库结构

```text
luadraw-skills/
├── skills/luadraw-coding/     # skill 本体，自包含，可单独复制分发
│   ├── SKILL.md               # 入口；front matter 只保留 name 和 description
│   ├── LICENSE
│   ├── references/            # 00 为完整英文指南，01–05 为主题参考，06 为 3.6 至 3.8 的 API 与迁移说明
│   ├── examples/              # 可编译的 LuaLaTeX 示例
│   └── scripts/check-skill.lua
├── docs/
│   ├── guide-cn.md            # 中文指南
│   ├── guide-en.md            # 英文指南，与 skill 内 references/00-guide-en.md 逐字节一致
│   └── maintaining.md         # 维护、验证、发布流程(英文)
├── luadraw-practice/          # 中文实践指南、模板及核对用的 luadraw-v3.8/ 源码和手册
├── corpus/                    # 可选的案例语料库(不随 skill 分发)
├── CHANGELOG.md
└── LICENSE
```

## 安装

把 agent 的 skill 搜索目录指向 `skills/`，或只复制 `skills/luadraw-coding/`。
解压或复制后的结构必须是 `<skills-root>/luadraw-coding/SKILL.md`，不要多嵌套一层。

skill 目录内所有链接都指向目录内部。`corpus/` 是可选的，文档里出现的 `corpus/...`
文件名只是来源标注，存在时才读取。官方手册示例取自仓库内的 v3.8 英文手册，目录见[语料库说明](corpus/README.md)。

## 依赖

- LuaLaTeX
- Luadraw：用户指定版本时按指定版本核对；未指定时，以文档实际加载的包及其配套手册为准。
- TikZ、`xcolor`、`luacode`；现有两个基础示例还使用 `standalone` 和 `fourier-otf`

skill 不打包 Luadraw，也不要求安装特定版本。仓库保留 `luadraw-practice/luadraw-v3.8/`，用于复现官方语料和已验证的示例。其他版本能否使用某个接口，要查对应实现，不能由示例的版本号推断。

## 快速验证

```bash
lua skills/luadraw-coding/scripts/check-skill.lua
```

预期输出 `Luadraw skill layout: OK`。示例编译和发布流程见 [docs/maintaining.md](docs/maintaining.md)。
项目运行流程、API 更新顺序、官方语料生成规则和三轮审核要求见 [AGENTS.md](AGENTS.md)。

入门可从[圆与半径](skills/luadraw-coding/examples/minimal-2d.tex)开始，再看[透明盒中的圆柱和球](skills/luadraw-coding/examples/glass-box-3d.tex)：`Classifyfacet` 分出前后面，先画背面，再画内部物体，最后画正面；`g:Shift` 用同一坐标系并排展示两幅图。

[`version-3.8.tex`](skills/luadraw-coding/examples/version-3.8.tex) 演示双曲多边形和水分子的球棍模型。[节点连线与空间标记](skills/luadraw-coding/examples/version-3.7.tex)以及实践模板保留原文；其中的历史版本号表示编写背景，不是当前运行版本。
参见 [v3.8 接口与迁移说明](skills/luadraw-coding/references/06-version-3.8.md)。

## License

skill 自身使用 MIT License，见 [LICENSE](LICENSE)。Luadraw 源码、官方文档和第三方案例各自拥有
版权或许可证，`corpus/` 中的内容需遵守对应来源的许可和署名要求。
