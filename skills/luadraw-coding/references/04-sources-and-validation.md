# Sources and validation

Canonical full text: `00-guide-en.md`.

## Source priority

Target the user's specified version. If none is specified, use the package the document actually loads; consult the compilation log to identify it.

1. The target implementation, including extensions and `luadraw.sty` —
   authoritative for names, defaults, and behavior;
2. Its matching manual — explanations, restrictions, and complete demos;
3. `corpus/luadraw-doc-en/` — extracted `demo`, `Luacode` and `TeXcode`
   blocks from the repository's v3.8 English manual;
4. `corpus/luadraw-doc-history/` — older manual listings retained when they
   differ from the current extracts; use them to compare techniques;
5. `corpus/stackexchange/` and `corpus/github-discussions/` — the author's
   community answers and fixes. The Stack Exchange filename includes the
   answer score: use it to find leads, not as evidence for an API contract.

The `luadraw-v3.8/` prefix identifies snapshot evidence, not a required skill
path or runtime. The snapshot contains `files/` (including `extensions/`),
`doc/src/body-en/` and `doc/luadraw-doc-en.pdf`. The skill works without that tree.
In this repository the alias resolves to `luadraw-practice/luadraw-v3.8/`;
the package declaration is `2026/12/06 version 3.8`.
The corpus is available in the repository, not required by the standalone
skill. See `corpus/README.md` for its inventory and naming rules. A block
can be a fragment rather than a complete LuaLaTeX document. For release
details and discrepancies between History and implementation, see
[Version 3.8](06-version-3.8.md).

## Asset conventions

- `.tex`: LaTeX/LuaLaTeX document or Luadraw environment; source comment uses `%`.
- `.lua`: pure Lua module or code block; source comment uses `--`.
- `.pov`: POV-Ray SDL; source comment uses `//`.
- `.obj`: Wavefront OBJ data; source comment uses `#`.
- `.txt`: terminal output or prose; source comment uses `#`.

Cite the source file and symbol (for example, `luadraw_graph3d.lua`,
`Classifyfacet`); cite a manual section by title or a demo by `name=`.
If a corpus file moves or its body changes, recheck references to it in both
guides and topic pages. An old `file:line` may still exist but point to a
different example; keep the original attribution when citing a historical body.

## Verification levels

- Lua-only change: `luac -p path/to/file.lua`.
- Luadraw code change: compile a representative LuaLaTeX document.
- Rendering change: inspect the generated PDF or image, not only logs.
- Animation change: exercise at least the first, middle, and final frame.
- Reference-only change: check that the named symbol, section or example
  contains the behavior being described.

A successful syntax check does not prove that a Luadraw method exists or that
TikZ options render correctly. Report the actual check performed.

## Option defaults

Before omitting or writing an option, read the method in the target source
and consult the matching manual section. Report the source used.
Experience, memory, example code, and History entries are not evidence of a
default. Header comments can be stale; implementation wins.

## Full checklist

The complete submission checklist is the appendix of
`00-guide-en.md`.
