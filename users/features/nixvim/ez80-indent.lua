-- Indent for ez80asm (https://github.com/AgonPlatform/agon-ez80asm) source.
--
-- ez80 instructions and macro calls get one shiftwidth; labels, assembler
-- directives and new blank lines stay at column 0. In insert mode the line
-- is re-indented when its first word is finished (see indentkeys in
-- indent/ez80.lua), so a new line starts at 0 and moves once you've typed
-- an opcode.
local M = {}

local function set(words)
  local t = {}
  for w in words:gmatch("%S+") do
    t[w] = true
  end
  return t
end

-- The ASSEMBLER entries of agon-ez80asm's instruction table
-- (src/instruction.c).
local directives = set([[
  align ascii asciz assume blkb blkl blkp blkw byte cpu db defb defs defw dl
  ds dw dw24 dw32 else endif endmacro endrelocate equ fillbyte if incbin
  include macro org relocate
]])

-- Returns the indent this line should have (nil = leave it alone), and the
-- byte column just past the token that decided it.
local function classify(line)
  if line == "" then
    return 0, 1
  end
  if line:match("^%s*$") or line:match("^%s*;") then
    return nil
  end

  -- ez80asm labels always end in ':' (anything else is parsed as a command).
  local label = line:match("^%s*[^%s;:]+:")
  if label then
    return 0, #label + 1
  end

  local tok, stop = line:match("^%s*([^%s;]+)()")
  tok = tok:lower()

  -- `.org`, `.db`, ...: the dotted form is always a directive.
  if tok:sub(1, 1) == "." then
    return 0, stop
  end
  if directives[tok] then
    return 0, stop
  end
  -- Everything else is an instruction (incl. suffixed `rst.lis`) or a macro
  -- call; macros can come from an `include`, so they can't be listed here.
  return vim.fn.shiftwidth(), stop
end

function M.get()
  local lnum = vim.v.lnum
  local line = vim.fn.getline(lnum)
  local ind, stop = classify(line)
  if ind == nil then
    return -1
  end
  -- While typing, only re-indent at the end of the first word; after that
  -- (operands, strings, comments) the line's indent is left as it is.
  if vim.fn.mode():sub(1, 1) == "i" and lnum == vim.fn.line(".") and vim.fn.col(".") > stop then
    return -1
  end
  return ind
end

return M
