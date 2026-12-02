-- Lualine theme for colors/silverpoint.lua: no backgrounds, so the bars sit
-- on the terminal's glass like the rest. lualine's 'auto' theme picks it up.
local light = vim.o.background == "light"
local fg = light and "#1a1a1a" or "#b4b4b4"
local dim = light and "#8e8e8e" or "#707070"

local active = {
  a = { fg = fg, bg = "NONE", gui = "bold" },
  b = { fg = fg, bg = "NONE" },
  c = { fg = dim, bg = "NONE" },
}
local inactive = { a = { fg = dim, bg = "NONE" }, b = { fg = dim, bg = "NONE" }, c = { fg = dim, bg = "NONE" } }

return { normal = active, insert = active, visual = active, replace = active, command = active, inactive = inactive }
