-- Run with: nvim --headless --clean -u NONE -l tests/kaizen_spec.lua
local root = vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h:h')
vim.opt.runtimepath:prepend(root)
vim.cmd('runtime plugin/kaizen.lua')

local kaizen = require('kaizen')

local hints = {}
local function reset(opts)
  hints = {}
  kaizen.setup(vim.tbl_extend('force', {
    style = function(pattern, suggestion)
      table.insert(hints, { pattern, suggestion })
    end,
  }, opts or {}))
  vim.cmd('enew!')
  vim.bo.buftype = ''
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'one two three four', 'five six seven', 'eight nine ten', 'eleven' })
  vim.api.nvim_win_set_cursor(0, { 1, 4 })
end

--- Feed keys as if typed by the user, then process scheduled callbacks.
local function type_keys(keys)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), 'tx', false)
  vim.wait(20, function()
    return false
  end)
end

local failures, count = 0, 0
local function test(name, fn)
  count = count + 1
  local ok, err = pcall(fn)
  if ok then
    print('ok   ' .. name)
  else
    failures = failures + 1
    print('FAIL ' .. name .. '\n     ' .. tostring(err))
  end
end

local function eq(expected, actual)
  if not vim.deep_equal(expected, actual) then
    error(string.format('expected %s, got %s', vim.inspect(expected), vim.inspect(actual)), 2)
  end
end

test('tokenize splits special keys', function()
  eq({ '<C-w>', 'j', '<Right>', 'x' }, kaizen._tokenize('<C-w>j<Right>x'))
  eq({ '<lt>', 'a' }, kaizen._tokenize('<lt>a'))
  eq({ 'ä', 'b' }, kaizen._tokenize('äb'))
end)

test('normalize canonicalizes key notation', function()
  eq('<Right>', kaizen._normalize('<right>'))
  eq('<Space>x', kaizen._normalize(' x'))
end)

test('detects a simple pattern', function()
  reset()
  type_keys('cl<Esc>')
  eq({ { 'cl', 's' } }, hints)
end)

test('detects d$ and y$', function()
  reset()
  type_keys('d$')
  type_keys('y$')
  eq({ { 'd$', 'D' }, { 'y$', 'Y' } }, hints)
end)

test('no false positives for built-in shorthands', function()
  reset()
  type_keys('s<Esc>')
  type_keys('S<Esc>')
  type_keys('x')
  type_keys('D')
  type_keys('Y')
  type_keys('C<Esc>')
  eq({}, hints)
end)

test('arrow keys suggest the right direction', function()
  reset()
  type_keys('<Right>')
  type_keys('<Left>')
  eq({ { '<Right>', 'l' }, { '<Left>', 'h' } }, hints)
end)

test('fires once, then starts over', function()
  reset()
  type_keys('jjjj')
  eq({ { 'jjj', '3j' } }, hints)
end)

test('insert mode breaks a sequence', function()
  reset()
  type_keys('jji<Esc>j')
  eq({}, hints)
end)

test('keys produced by mappings are ignored', function()
  reset()
  vim.keymap.set('n', 'Q', 'jjj')
  type_keys('Q')
  vim.keymap.del('n', 'Q')
  eq({}, hints)
end)

test('excluded filetypes are ignored', function()
  reset()
  vim.bo.filetype = 'netrw'
  type_keys('jjj')
  eq({}, hints)
end)

test('special buffers are ignored', function()
  reset()
  vim.bo.buftype = 'nofile'
  type_keys('jjj')
  eq({}, hints)
end)

test('disable and enable', function()
  reset()
  kaizen.disable()
  type_keys('jjj')
  eq({}, hints)
  kaizen.enable()
  type_keys('jjj')
  eq({ { 'jjj', '3j' } }, hints)
end)

test('user patterns longer than the defaults', function()
  reset()
  kaizen.add('wwwwwww', '7w')
  type_keys('wwwwwww')
  eq({ { 'wwwwwww', '7w' } }, hints)
end)

test('clear removes all patterns', function()
  reset()
  kaizen.clear()
  type_keys('jjj')
  eq({}, hints)
  eq({}, kaizen.list())
end)

test('remove a single pattern', function()
  reset()
  eq(true, kaizen.remove('jjj'))
  eq(false, kaizen.remove('jjj'))
  type_keys('jjj')
  eq({}, hints)
end)

test('setup: disable defaults and add patterns', function()
  reset({ default_patterns = false, patterns = { ['<right>'] = 'l' } })
  eq({ ['<Right>'] = 'l' }, kaizen.list())
end)

test('setup: false disables a default pattern', function()
  reset({ patterns = { jjj = false } })
  eq(nil, kaizen.list()['jjj'])
end)

test(':VimKaizenAdd joins the suggestion', function()
  reset()
  vim.cmd('VimKaizenAdd wwww 4w or W')
  eq('4w or W', kaizen.list()['wwww'])
end)

test('float style opens and closes a window', function()
  reset({ style = 'float' })
  local win = vim.api.nvim_get_current_win()
  type_keys('jjj')
  local cur = vim.api.nvim_get_current_win()
  assert(cur ~= win, 'float should be focused')
  eq('editor', vim.api.nvim_win_get_config(cur).relative)
  type_keys('q')
  eq(win, vim.api.nvim_get_current_win())
  assert(not vim.api.nvim_win_is_valid(cur), 'float should be closed')
end)

test('float style leaves insert mode', function()
  reset({ style = 'float' })
  vim.api.nvim_feedkeys('dwi', 'tx!', false)
  vim.wait(50, function()
    return false
  end)
  eq('n', vim.api.nvim_get_mode().mode)
  eq('kaizen', vim.bo.filetype)
  type_keys('<Esc>')
end)

print(string.format('\n%d tests, %d failures', count, failures))
os.exit(failures == 0 and 0 or 1)
