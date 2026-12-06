# Changelog

## Unreleased

- 两套 skill 按实际使用的 Luadraw 核对 API，不限定版本。`luadraw-practice/luadraw-v3.8/` 是本次语料和兼容性验证的来源。验证输出统一放在 `build/skill-verification/`，实际版本从编译日志读取。
- [v3.8 接口与迁移说明](skills/luadraw-coding/references/06-version-3.8.md) 补入双曲几何和球棍模型接口，另设[配套示例](skills/luadraw-coding/examples/version-3.8.tex)。保留[节点连线和空间标记示例](skills/luadraw-coding/examples/version-3.7.tex)以及原有模板，作为新版本的兼容性用例。
- [语料库](corpus/README.md) 中的官方示例改取自 v3.8 英文手册；与新稿不同的旧手册摘录保存在 `corpus/luadraw-doc-history/`，第三方案例保留原始出处。
- 延续此前迁移中积累的约束：TikZ 命名节点与 Lua 变换矩阵的关系、`Dangle3d` 的扩展依赖、非星号环境的缓存复用方式、`cutfacet2` 的中点限制，以及用 `.fls` 核对加载来源的做法。
- 保留 v3.5 语料整理所得的[几何与渲染技巧索引](skills/luadraw-coding/references/05-corpus-techniques.md)，包括何时值得提取辅助函数；[透明盒示例](skills/luadraw-coding/examples/glass-box-3d.tex) 演示前后面分层与并排布局。
- 完整英文指南的源文件在 `skills/luadraw-coding/references/00-guide-en.md`，`docs/guide-en.md` 是逐字节相同的副本，与 `docs/guide-cn.md` 并列。
- `assets/` 改名为 `corpus/`；中文指南移入 `docs/guide-cn.md`。
- 删除 `VERSION` 和 skill 内 `README.md`；skill front matter 只保留标准的 `name` 和 `description`，发布版本由根目录 README、changelog 和 git tag 记录。

## 0.1.0

- 第一版可用 skill：入口、主题参考、验证脚本和最小示例。
