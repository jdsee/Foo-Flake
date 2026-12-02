-- lualine
-- https://github.com/nvim-lualine/lualine.nvim

local function winbar_filename()
  local filename = vim.fn.expand('%f')
  if filename == '' then
    return '[No Name]'

  elseif vim.bo.modified then
    return '%#DiagnosticError# ● ' .. filename .. '%*'
  elseif vim.bo.readonly then
    return '%#DiagnosticWarn# [RO] ' .. filename .. '%*'
  else
    return filename
  end
end

-- Hint set by jdsee/notes.lua in the Techo migration tab.
local techo_hint = {
  function() return vim.w.techo_hint end,
  cond = function() return vim.w.techo_hint ~= nil end,
}

return {
  'nvim-lualine/lualine.nvim',
  config = function()
    require('lualine').setup {
      options = {
        theme = 'auto',
        globalstatus = true,
        section_separators = '', -- the bars have no background (lualine/themes/silverpoint.lua)
      },
      sections = {
        lualine_c = { 'filename' }
      },
      winbar = {
        lualine_a = { techo_hint },
        lualine_z = { winbar_filename }
      },
      inactive_winbar = {
        lualine_a = { techo_hint },
        lualine_z = { winbar_filename }
      }
    }
  end,
}
