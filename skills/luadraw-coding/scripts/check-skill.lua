-- Validate the Luadraw skill layout. Works from any directory and checks only
-- files inside the skill directory:
--   lua path/to/luadraw-coding/scripts/check-skill.lua

local script = arg and arg[0] or ""
local root = script:gsub("\\", "/"):match("^(.*)/scripts/[^/]*$") or ".."
if script:gsub("\\", "/"):match("^scripts/[^/]*$") then root = "." end

local function read(rel)
  local file = io.open(root .. "/" .. rel, "rb")
  if not file then return nil end
  local text = file:read("*a")
  file:close()
  return text
end

local required = {
  "SKILL.md",
  "LICENSE",
  "references/00-guide-en.md",
  "examples/minimal-2d.tex",
  "examples/glass-box-3d.tex",
  "examples/version-3.7.tex",
  "examples/version-3.8.tex",
  "references/01-skeleton-and-workflow.md",
  "references/02-style-and-state.md",
  "references/03-rendering-and-patterns.md",
  "references/04-sources-and-validation.md",
  "references/05-corpus-techniques.md",
  "references/06-version-3.8.md",
}

local text, missing = {}, {}
for _, path in ipairs(required) do
  text[path] = read(path)
  if not (text[path] and text[path]:find("%S")) then missing[#missing + 1] = path end
end

if #missing > 0 then
  io.stderr:write("Missing or empty required skill files:\n")
  for _, path in ipairs(missing) do io.stderr:write("  ", path, "\n") end
  os.exit(1)
end

local skill = text["SKILL.md"]
assert(skill:find("name: luadraw%-coding"), "SKILL.md has no skill name")
assert(text["LICENSE"]:find("MIT License", 1, true), "LICENSE is not MIT")

-- Self-containment: no link may leave the skill directory.
for path, body in pairs(text) do
  assert(not body:find("../../", 1, true), path .. " links outside the skill directory")
end
-- These entry points must be reachable without the repository README.
for _, path in ipairs {
  "references/00-guide-en.md", "references/05-corpus-techniques.md", "examples/glass-box-3d.tex",
} do
  assert(skill:find("`" .. path .. "`", 1, true) or skill:find("](" .. path .. ")", 1, true),
    "SKILL.md does not route to " .. path)
end
for ref in skill:gmatch("`([^`]*00%-guide%-en%.md)`") do
  assert(ref == "references/00-guide-en.md", "SKILL.md has a bad guide path: " .. ref)
end
for path, body in pairs(text) do
  if path:match("^references/") then
    for ref in body:gmatch("`(%.%./[^`]*)`") do
      local target = (ref:gsub("[,;.]+$", ""))
      assert(read("references/" .. target), path .. " links to a missing file: " .. target)
    end
  end
end

print("Luadraw skill layout: OK")
