if vim.g.loaded_kaizen then
  return
end
vim.g.loaded_kaizen = true

if vim.fn.has('nvim-0.10') == 0 then
  vim.notify('vim-kaizen requires Neovim 0.10 or newer', vim.log.levels.WARN)
  return
end

local kaizen = require('kaizen')
kaizen._init()

local command = vim.api.nvim_create_user_command

command('VimKaizenEnable', function()
  kaizen.enable()
end, { desc = 'Enable kaizen hints' })

command('VimKaizenDisable', function()
  kaizen.disable()
end, { desc = 'Disable kaizen hints' })

command('VimKaizenToggle', function()
  local enabled = kaizen.toggle()
  vim.notify('vim-kaizen ' .. (enabled and 'enabled' or 'disabled'))
end, { desc = 'Toggle kaizen hints' })

command('VimKaizenAdd', function(opts)
  local pattern = opts.fargs[1]
  local suggestion = table.concat(opts.fargs, ' ', 2)
  if suggestion == '' then
    vim.notify('Usage: :VimKaizenAdd {keys} {suggestion}', vim.log.levels.ERROR)
    return
  end
  kaizen.add(pattern, suggestion)
end, { nargs = '+', desc = 'Add a kaizen pattern' })

command('VimKaizenRemove', function(opts)
  if not kaizen.remove(opts.args) then
    vim.notify('vim-kaizen: no such pattern: ' .. opts.args, vim.log.levels.WARN)
  end
end, {
  nargs = 1,
  complete = function(arglead)
    return vim.tbl_filter(function(p)
      return vim.startswith(p, arglead)
    end, vim.tbl_keys(kaizen.list()))
  end,
  desc = 'Remove a kaizen pattern',
})

command('VimKaizenClear', function()
  kaizen.clear()
  vim.notify('vim-kaizen: cleared all patterns')
end, { desc = 'Remove all kaizen patterns' })

command('VimKaizenList', function()
  local patterns = kaizen.list()
  local keys = vim.tbl_keys(patterns)
  table.sort(keys)
  local lines = {}
  for _, k in ipairs(keys) do
    table.insert(lines, string.format('%-10s %s', k, patterns[k]))
  end
  vim.notify(#lines > 0 and table.concat(lines, '\n') or 'vim-kaizen: no patterns')
end, { desc = 'List kaizen patterns' })
