-- Zenbones flavour with the background and text colours of Rex's Silver Point
-- theme (Rex.app themes.json). Accents stay zenbones' muted defaults.
local colors_name = "silverpoint"
vim.g.colors_name = colors_name

local lush = require "lush"
local hsluv = lush.hsluv
local util = require "zenbones.util"
local generator = require "zenbones.specs"

-- No background of its own, so the terminal's blurred glass shows through, as in Rex
vim.g.silverpoint = vim.tbl_extend("keep", vim.g.silverpoint or {}, { transparent_background = true })

local bg = vim.o.background
local palette = bg == "light"
  and util.palette_extend({ bg = hsluv "#f4f4f4", fg = hsluv "#1a1a1a" }, bg)
  or util.palette_extend({ bg = hsluv "#131313", fg = hsluv "#b4b4b4" }, bg)

lush(generator.generate(palette, bg, generator.get_global_config(colors_name, bg)))
require("zenbones.term").apply_colors(palette)

-- Solid bars look harsh over the glass: only faint shades, which Ghostty draws
-- see-through too (background-opacity-cells in ghostty.nix)
local function shade(group, dark, light)
  local fg = vim.api.nvim_get_hl(0, { name = group, link = false }).fg
  vim.api.nvim_set_hl(0, group, { fg = fg, bg = bg == "light" and light or dark })
end
shade("WinBar", "#262626", "#e0e0e0")
shade("WinBarNC", "#1c1c1c", "#eaeaea")
shade("StatusLine", nil, nil)
shade("StatusLineNC", nil, nil)
vim.api.nvim_set_hl(0, "CursorLine", { bg = bg == "light" and "#e8e8e8" or "#1e1e1e" })
