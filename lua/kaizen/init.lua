local M = {}

local defaults = {
  -- Start with the plugin enabled.
  enabled = true,
  -- How to show a hint: 'float', 'notify', or function(pattern, suggestion).
  style = 'float',
  -- Border of the floating window (see `:h nvim_open_win()`).
  border = 'rounded',
  -- Load the built-in patterns (see lua/kaizen/patterns.lua).
  default_patterns = true,
  -- Extra patterns, merged over the defaults. Set a value to `false` to
  -- disable a built-in pattern.
  patterns = {},
  -- Filetypes in which key presses are not tracked.
  excluded_filetypes = {
    'netrw',
    'NvimTree',
    'neo-tree',
    'oil',
    'lazy',
    'mason',
    'fugitive',
  },
}

local state = {
  config = vim.deepcopy(defaults),
  patterns = {}, -- normalized pattern -> suggestion
  max_len = 0, -- longest pattern, counted in keys
  buffer = {}, -- most recently typed keys
  ns = nil,
}

--- Normalize a key sequence to the notation returned by keytrans(), so that
--- e.g. '<right>' and '<Right>' are the same pattern.
---@param keys string
---@return string
local function normalize(keys)
  return vim.fn.keytrans(vim.api.nvim_replace_termcodes(keys, true, true, true))
end

--- Split a keytrans() string into individual keys: '<C-w>jx' -> {'<C-w>', 'j', 'x'}.
---@param keys string
---@return string[]
local function tokenize(keys)
  local tokens = {}
  local i = 1
  while i <= #keys do
    local tok
    if keys:sub(i, i) == '<' then
      tok = keys:match('^<[^<>]+>', i)
    end
    tok = tok or keys:match('^[%z\1-\127\194-\244][\128-\191]*', i) or keys:sub(i, i)
    table.insert(tokens, tok)
    i = i + #tok
  end
  return tokens
end

local function recompute_max_len()
  state.max_len = 0
  for pat in pairs(state.patterns) do
    state.max_len = math.max(state.max_len, #tokenize(pat))
  end
  state.buffer = {}
end

--- Only track keys in Normal, Visual and Operator-pending mode.
local function trackable(mode)
  local c = mode:sub(1, 1)
  return c == 'n' or c == 'v' or c == 'V' or c == '\22'
end

local function trackable_buffer()
  return vim.bo.buftype == '' and not vim.tbl_contains(state.config.excluded_filetypes, vim.bo.filetype)
end

local function help_tag_exists(tag)
  local ok, tags = pcall(vim.fn.getcompletion, tag, 'help')
  return ok and vim.tbl_contains(tags, tag)
end

local function show_float(pattern, suggestion)
  -- Patterns like `dwi` or `cl` leave the user in Insert mode.
  if vim.api.nvim_get_mode().mode:sub(1, 1) == 'i' then
    vim.cmd.stopinsert()
  end

  local lines = {
    ' You typed:  ' .. pattern,
    ' Instead:    ' .. suggestion,
    '',
  }
  if help_tag_exists(suggestion) then
    table.insert(lines, string.format(' See ":help %s".', suggestion))
  end
  table.insert(lines, ' Press q or <Esc> to close.')

  local width = 0
  for _, l in ipairs(lines) do
    width = math.max(width, vim.fn.strdisplaywidth(l) + 1)
  end
  local height = #lines

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = 'wipe'
  vim.bo[buf].filetype = 'kaizen'

  local win = vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    width = width,
    height = height,
    col = math.max(0, math.floor((vim.o.columns - width) / 2)),
    row = math.max(0, math.floor((vim.o.lines - height) / 2) - 1),
    style = 'minimal',
    border = state.config.border,
    title = ' kaizen ',
    title_pos = 'center',
  })

  local function close()
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end
  for _, lhs in ipairs({ 'q', '<Esc>', '<CR>' }) do
    vim.keymap.set('n', lhs, close, { buffer = buf, nowait = true, silent = true })
  end
  vim.api.nvim_create_autocmd('WinLeave', { buffer = buf, once = true, callback = close })
end

local function show_hint(pattern, suggestion)
  local style = state.config.style
  if type(style) == 'function' then
    style(pattern, suggestion)
  elseif style == 'notify' then
    vim.notify(string.format('kaizen: you typed %s, try %s instead', pattern, suggestion), vim.log.levels.INFO)
  else
    show_float(pattern, suggestion)
  end
end

--- Record typed keys and show a hint when the most recent keys match a pattern.
---@param typed string keys in keytrans() notation
local function on_typed(typed)
  for _, key in ipairs(tokenize(typed)) do
    table.insert(state.buffer, key)
  end
  while #state.buffer > state.max_len do
    table.remove(state.buffer, 1)
  end

  -- Longest match wins.
  for i = 1, #state.buffer do
    local pat = table.concat(state.buffer, '', i)
    local suggestion = state.patterns[pat]
    if suggestion then
      state.buffer = {}
      -- Let Neovim finish processing the key before opening a window.
      vim.schedule(function()
        show_hint(pat, suggestion)
      end)
      return
    end
  end
end

local function on_key(_, typed)
  -- `typed` is empty for keys that come from mappings, macros or Neovim's
  -- own expansions (e.g. `s` is executed as `cl`), so we only look at what
  -- the user actually pressed.
  if not state.config.enabled or typed == nil or typed == '' then
    return
  end
  if not trackable(vim.api.nvim_get_mode().mode) or not trackable_buffer() then
    state.buffer = {}
    return
  end
  on_typed(vim.fn.keytrans(typed))
end

local function load_patterns()
  state.patterns = {}
  local merged = {}
  if state.config.default_patterns then
    merged = vim.deepcopy(require('kaizen.patterns'))
  end
  for pat, suggestion in pairs(state.config.patterns or {}) do
    merged[pat] = suggestion
  end
  for pat, suggestion in pairs(merged) do
    if suggestion then
      state.patterns[normalize(pat)] = suggestion
    end
  end
  recompute_max_len()
end

local function attach()
  if not state.ns then
    state.ns = vim.api.nvim_create_namespace('kaizen')
    vim.on_key(on_key, state.ns)
  end
end

--- Configure the plugin. Calling it is optional; the plugin works with the
--- defaults out of the box.
---@param opts? table
function M.setup(opts)
  state.config = vim.tbl_deep_extend('force', vim.deepcopy(defaults), opts or {})
  -- Lists and pattern tables should be replaced, not merged by index.
  if opts and opts.excluded_filetypes then
    state.config.excluded_filetypes = opts.excluded_filetypes
  end
  load_patterns()
  attach()
end

--- Initialize with defaults unless setup() has already been called.
function M._init()
  if not state.ns then
    M.setup(state.config)
  end
end

function M.enable()
  state.config.enabled = true
  state.buffer = {}
end

function M.disable()
  state.config.enabled = false
  state.buffer = {}
end

---@return boolean
function M.is_enabled()
  return state.config.enabled
end

function M.toggle()
  if state.config.enabled then
    M.disable()
  else
    M.enable()
  end
  return state.config.enabled
end

--- Add a pattern or replace the suggestion of an existing one.
---@param pattern string
---@param suggestion string
function M.add(pattern, suggestion)
  if type(pattern) ~= 'string' or pattern == '' or type(suggestion) ~= 'string' then
    error('kaizen.add(): expected a non-empty pattern and a suggestion string', 2)
  end
  state.patterns[normalize(pattern)] = suggestion
  recompute_max_len()
end

--- Remove a pattern. Returns whether it existed.
---@param pattern string
---@return boolean
function M.remove(pattern)
  local key = normalize(pattern)
  local existed = state.patterns[key] ~= nil
  state.patterns[key] = nil
  recompute_max_len()
  return existed
end

--- Remove all patterns, including the defaults.
function M.clear()
  state.patterns = {}
  recompute_max_len()
end

--- A copy of the active patterns.
---@return table<string, string>
function M.list()
  return vim.deepcopy(state.patterns)
end

-- Exposed for tests.
M._tokenize = tokenize
M._normalize = normalize

return M
