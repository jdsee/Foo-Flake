-- Notes workflow (手帳): one long-running tasks.md + one note per ISO week.
--   :Techo opens tasks.md (left) and this week's note (right) in a new tab, adding today's heading.
--   <CR>   toggles the checkbox on the current line(s) in any markdown buffer.
--          In tasks.md, ticking a top-level task moves it (with its indented
--          children) to `# Done` under today's `## <day>` heading.
-- Older Done days are folded; only the newest one stays open.
-- When :Techo creates a new weekly note, a migration tab opens (prev | current week):
--   ]] / [[ jump between headings (built-in), >> copies the section into this week.
--   q closes the tab, :TechoMigrate opens it again.
-- Checkboxes render as □ / ✔, done tasks dimmed and struck through.
local M = {}

local vault = vim.fn.expand(vim.g.notes_vault or '~/vaults/notes')
local tasks_file = vault .. '/tasks.md'
local weekdays = { 'So', 'Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa' }

local function today()
  return weekdays[tonumber(os.date '%w') + 1] .. ' ' .. os.date '%d.%m.'
end

local function get_lines()
  return vim.api.nvim_buf_get_lines(0, 0, -1, false)
end

local function find_done(lines)
  for i, l in ipairs(lines) do
    if l == '# Done' then return i end
  end
end

local function check(line)
  return (line:gsub('^(%s*[-*] )%[ %]', '%1[x]', 1))
end

local function toggle_line(line)
  local checked = check(line)
  if checked ~= line then return checked end
  return (line:gsub('^(%s*[-*] )%[[xX]%]', '%1[ ]', 1))
end

local function toggle(first, last)
  local lines = vim.api.nvim_buf_get_lines(0, first - 1, last, false)
  vim.api.nvim_buf_set_lines(0, first - 1, last, false, vim.tbl_map(toggle_line, lines))
end

local function open_newest_done_day()
  local lines = get_lines()
  for i = (find_done(lines) or #lines) + 1, #lines do
    if lines[i]:match '^## ' then return pcall(vim.cmd, i .. 'foldopen') end
  end
end

-- Tick an open top-level task above `# Done` and move it there; otherwise plain toggle.
local function done()
  local row = vim.api.nvim_win_get_cursor(0)[1]
  local lines = get_lines()
  local d = find_done(lines)
  if not lines[row]:match '^[-*] %[ %]' or (d and row > d) then return toggle(row, row) end

  local last = row
  while lines[last + 1] and lines[last + 1]:match '^%s+%S' do last = last + 1 end
  local block = vim.tbl_map(check, vim.list_slice(lines, row, last))
  vim.api.nvim_buf_set_lines(0, row - 1, last, false, {})

  lines = get_lines()
  d = find_done(lines)

  local heading = '## ' .. today()
  local h
  for i = d + 1, #lines do
    if lines[i]:match '^## ' then
      if lines[i] == heading then h = i end
      break
    end
  end
  if not h then
    vim.api.nvim_buf_set_lines(0, d, d, false, { '', heading })
    lines = get_lines()
    h = d + 2
  end

  local at = h
  while lines[at + 1] and lines[at + 1] ~= '' and not lines[at + 1]:match '^#' do at = at + 1 end
  vim.api.nvim_buf_set_lines(0, at, at, false, block)
  vim.cmd 'normal! zx'
  open_newest_done_day()
end

function M.tick()
  if vim.api.nvim_buf_get_name(0) == tasks_file then return done() end
  toggle(vim.fn.line '.', vim.fn.line '.')
end

local function week_file()
  return vault .. '/weekly/' .. os.date '%G-W%V' .. '.md'
end

-- Copy the section under the cursor (heading + body up to the next heading of the
-- same or higher level) to the end of this week's note, then jump to the next section.
-- Day headings (`# Mo 23.11.`) only carry their body over.
function M.promote()
  local lines = get_lines()
  local h, level
  for i = vim.fn.line '.', 1, -1 do
    level = lines[i]:match '^(#+)%s'
    if level then h = i; level = #level; break end
  end
  if not h then return vim.notify('Techo: no heading above cursor', vim.log.levels.WARN) end

  local stop = #lines + 1
  for i = h + 1, #lines do
    local l = lines[i]:match '^(#+)%s'
    if l and #l <= level then stop = i; break end
  end
  local block = vim.list_slice(lines, level == 1 and h + 1 or h, stop - 1)
  while block[1] == '' do table.remove(block, 1) end
  while block[#block] == '' do table.remove(block) end

  if #block > 0 then
    local buf = vim.fn.bufadd(week_file())
    vim.fn.bufload(buf)
    if vim.api.nvim_buf_get_lines(buf, -2, -1, false)[1] ~= '' then table.insert(block, 1, '') end
    vim.api.nvim_buf_set_lines(buf, -1, -1, false, block)
    vim.api.nvim_buf_call(buf, function() vim.cmd 'silent write' end)
    vim.notify('Techo: promoted ' .. lines[h])
  end
  vim.api.nvim_win_set_cursor(0, { math.min(stop, #lines), 0 })
end

-- Migration tab: last week's note (left) | this week's (right), with >> to promote
-- sections (`.` repeats) and q to close the tab.
local function migrate()
  local current = week_file()
  local prev
  for _, f in ipairs(vim.fn.glob(vault .. '/weekly/*.md', false, true)) do
    if f < current then prev = f end
  end
  if not prev then return vim.notify('Techo: no previous weekly note', vim.log.levels.WARN) end

  vim.cmd('tabnew ' .. vim.fn.fnameescape(prev))
  vim.cmd('rightbelow vsplit ' .. vim.fn.fnameescape(current))
  vim.cmd 'normal! G'
  vim.w.techo_hint = 'MIGRATION → ' .. vim.fn.fnamemodify(current, ':t:r') .. ' (this week)'
  vim.cmd 'wincmd p'
  vim.cmd 'normal! gg'
  vim.w.techo_hint = 'MIGRATION ← ' .. vim.fn.fnamemodify(prev, ':t:r') .. '   ]]/[[ jump · >> promote · q close'

  local buf = vim.api.nvim_get_current_buf()
  vim.keymap.set('n', '>>', function()
    vim.o.operatorfunc = "v:lua.require'jdsee.notes'.promote"
    return 'g@l'
  end, { buffer = buf, expr = true, desc = 'Promote section to this week' })
  vim.keymap.set('n', 'q', '<cmd>tabclose<CR>', { buffer = buf, desc = 'Close migration tab' })
  -- Back to normal >> and q once the migration window is closed.
  vim.api.nvim_create_autocmd('BufWinLeave', {
    buffer = buf,
    once = true,
    callback = function()
      pcall(vim.keymap.del, 'n', '>>', { buffer = buf })
      pcall(vim.keymap.del, 'n', 'q', { buffer = buf })
    end,
  })
end

local function open_week()
  vim.fn.mkdir(vault .. '/weekly', 'p')
  local is_new = vim.fn.filereadable(week_file()) == 0
  vim.cmd.tabedit(vim.fn.fnameescape(week_file()))

  local heading = '# ' .. today()
  local lines = get_lines()
  if not vim.tbl_contains(lines, heading) then
    if #lines == 1 and lines[1] == '' then
      vim.api.nvim_buf_set_lines(0, 0, -1, false, {
        '---',
        'id: ' .. os.date '%G-W%V',
        'aliases:',
        '  - "KW ' .. os.date '%V %G' .. '"',
        'tags:',
        '  - weekly-notes',
        '---',
        heading,
        '',
      })
    else
      vim.api.nvim_buf_set_lines(0, -1, -1, false, { '', heading, '' })
    end
    vim.cmd 'silent write'
  end

  if vim.fn.filereadable(tasks_file) == 0 then
    vim.fn.writefile({ '# Now', '', '# Soon', '', '# Later', '', '# Done' }, tasks_file)
  end
  vim.cmd('leftabove vsplit ' .. vim.fn.fnameescape(tasks_file))
  vim.cmd 'wincmd p'
  vim.cmd 'normal! G'
  if is_new then migrate() end
end

vim.api.nvim_create_user_command('Techo', open_week, { desc = "Open tasks and this week's note" })
vim.api.nvim_create_user_command('TechoMigrate', migrate, { desc = "Promote notes from last week's note" })

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'markdown',
  callback = function(ev)
    -- Enter / o / O continue lists: task line -> `- [ ] `, bullet -> `- `.
    vim.opt_local.comments = 'b:- [ ],b:-,b:*,n:>'
    vim.opt_local.formatoptions:append 'ro'
    -- Keep checkboxes rendered on the cursor line in all modes.
    vim.opt_local.concealcursor = 'nic'
    -- Via operatorfunc so `.` repeats it.
    vim.keymap.set('n', '<CR>', function()
      vim.o.operatorfunc = "v:lua.require'jdsee.notes'.tick"
      return 'g@l'
    end, { buffer = ev.buf, expr = true, desc = 'Toggle checkbox' })
    vim.keymap.set('x', '<CR>', function()
      local a, b = vim.fn.line 'v', vim.fn.line '.'
      toggle(math.min(a, b), math.max(a, b))
      vim.api.nvim_feedkeys(vim.keycode '<Esc>', 'n', false)
    end, { buffer = ev.buf, desc = 'Toggle checkboxes' })
  end,
})

vim.api.nvim_create_autocmd('BufWinEnter', {
  pattern = tasks_file,
  callback = function()
    vim.opt_local.foldmethod = 'expr'
    vim.opt_local.foldexpr = 'MarkdownFold()' -- from the built-in markdown ftplugin
    vim.opt_local.foldlevel = 1
    open_newest_done_day()
  end,
})

-- Checkbox look: □ (warn colour) / ✔ (ok colour) + dimmed, struck-through text.
-- Needs conceallevel >= 1 (set in after/ftplugin/markdown.lua).
local function set_highlights()
  local comment = vim.api.nvim_get_hl(0, { name = 'Comment', link = false })
  vim.api.nvim_set_hl(0, 'TechoUnchecked', { link = 'DiagnosticWarn', default = true })
  vim.api.nvim_set_hl(0, 'TechoChecked', { link = 'DiagnosticOk', default = true })
  vim.api.nvim_set_hl(0, 'TechoCheckedText', { fg = comment.fg, strikethrough = true, default = true })
end
set_highlights()
vim.api.nvim_create_autocmd('ColorScheme', { callback = set_highlights })

local ns = vim.api.nvim_create_namespace 'techo'
vim.api.nvim_set_decoration_provider(ns, {
  on_win = function(_, _, buf) return vim.bo[buf].filetype == 'markdown' end,
  on_line = function(_, _, buf, row)
    local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1] or ''
    local col, mark = line:match '^%s*[-*] ()(%[[ xX]%])'
    if not col then return end
    local checked = mark ~= '[ ]'
    vim.api.nvim_buf_set_extmark(buf, ns, row, col - 1, {
      end_col = col + 2,
      conceal = checked and '✔' or '□',
      hl_group = checked and 'TechoChecked' or 'TechoUnchecked',
      ephemeral = true,
    })
    if checked and #line > col + 2 then
      vim.api.nvim_buf_set_extmark(buf, ns, row, col + 2, { end_col = #line, hl_group = 'TechoCheckedText', ephemeral = true })
    end
  end,
})

return M
