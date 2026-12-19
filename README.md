# vim-kaizen

[![CI](https://github.com/mo42/vim-kaizen/actions/workflows/ci.yml/badge.svg)](https://github.com/mo42/vim-kaizen/actions/workflows/ci.yml)

Inspired by the Japanese philosophy of kaizen (改善), the practice of continuous
improvement, `vim-kaizen` watches your keystrokes in Neovim and suggests shorter or
more idiomatic alternatives. Type `dwi` and it reminds you that `cw` does the same.

![vim-kaizen showing a hint in Neovim](.example.png)

## Features

- Hints for common inefficient key sequences, in a floating window or via `vim.notify`.
- Only keys you actually type count: mappings, macros and Neovim's internal
  expansions (`s` runs as `cl`) never trigger a false hint.
- Ignores Insert and Command-line mode, special buffers and file explorers.
- Add, remove or replace patterns from Lua or with commands.

## Requirements

Neovim 0.10 or newer. This is a Lua plugin; it does not work in Vim.

## Installation

| Plugin manager | Snippet |
| --- | --- |
| [lazy.nvim](https://github.com/folke/lazy.nvim) | `{ 'mo42/vim-kaizen', opts = {} }` |
| [packer.nvim](https://github.com/wbthomason/packer.nvim) | `use 'mo42/vim-kaizen'` |
| [vim-plug](https://github.com/junegunn/vim-plug) | `Plug 'mo42/vim-kaizen'` |
| Built-in packages | `git clone https://github.com/mo42/vim-kaizen ~/.local/share/nvim/site/pack/plugins/start/vim-kaizen` |

The plugin works right after installation; calling `setup()` is optional.

## Default patterns

| You typed | Instead | You typed | Instead |
| --- | --- | --- | --- |
| `d$` | `D` | `j^` | `+` |
| `c$` | `C` | `k^` | `-` |
| `y$` | `Y` | `jjj` / `kkk` | `3j` / `3k` |
| `cc` | `S` | `hhh` | `3h`, `b`, or `F{char}` |
| `xi` / `cl` | `s` | `lll` | `3l`, `w`, or `f{char}` |
| `dwi` | `cw` | `~~~` | `3~` or `g~iw` |
| `d2wi` / `d3wi` | `c2w` / `c3w` | `ggVGy` | `ggyG` or `:%y` |
| `diwi` | `ciw` | `ggVGd` | `ggdG` or `:%d` |
| `bdw` | `daw` | `ggVG=` | `gg=G` |
| `bcw` | `ciw` | `Vy` | `yy` |
| `$a` | `A` | `Vd` | `dd` |
| `^i` | `I` | `←` `↓` `↑` `→` | `h` `j` `k` `l` |
| `^o` | `o` | | |

## Configuration

These are the defaults:

```lua
require('kaizen').setup({
  enabled = true,
  -- 'float', 'notify', or function(pattern, suggestion)
  style = 'float',
  border = 'rounded',
  -- load the built-in patterns
  default_patterns = true,
  -- extra patterns, merged over the defaults; `false` disables a default
  patterns = {},
  -- filetypes in which keys are not tracked
  excluded_filetypes = { 'netrw', 'NvimTree', 'neo-tree', 'oil', 'lazy', 'mason', 'fugitive' },
})
```

Patterns use the key notation of `:h keytrans()`:

```lua
require('kaizen').setup({
  style = 'notify',
  patterns = {
    ['<C-w>j<C-w>k'] = '<C-w>p',
    lll = false,
  },
})
```

## Commands

| Command | Description |
| --- | --- |
| `:VimKaizenToggle` | Toggle hints |
| `:VimKaizenEnable` / `:VimKaizenDisable` | Turn hints on or off |
| `:VimKaizenAdd {keys} {suggestion}` | Add a pattern, e.g. `:VimKaizenAdd wwww 4w or W` |
| `:VimKaizenRemove {keys}` | Remove a pattern |
| `:VimKaizenClear` | Remove all patterns, including the defaults |
| `:VimKaizenList` | Show the active patterns |

See `:h kaizen` for the full documentation and the Lua API.

## Development

```sh
make test
```

The tests run in headless Neovim and need no other dependencies.

## Related

- [ibhagwan's (n)vim cheatsheet](https://github.com/ibhagwan/vim-cheatsheet)
- [vim-hardmode](https://github.com/dusans/vim-hardmode)
- [vim-hardtime](https://github.com/takac/vim-hardtime)

## License

MIT, see [LICENSE](LICENSE). Changes are listed in [CHANGELOG.md](CHANGELOG.md).
