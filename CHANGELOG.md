# Changelog

## v0.1.0

- Only keys the user typed are considered. Mappings, macros and Neovim's own
  expansions (`s`, `x`, `D`, `Y`, `S`, …) no longer trigger false hints, so
  `d$` → `D` and `y$` → `Y` are now enabled.
- Fixed `<Left>`/`<Right>` suggesting the wrong direction.
- Fixed `:VimKaizenClear`, which did not clear anything.
- User patterns longer than the built-in ones now work.
- Corrected suggestions: `j^` → `+`, `k^` → `-`, `ggVGy` → `ggyG`; removed
  `dsi` and `dpi`. Added `c$`, `diwi`, `bdw`, `bcw`, `hhh`, `lll`, `ggVGd`,
  `ggVG=`, `Vy` and `Vd`.
- Insert mode, special buffers and file explorers reset the key history.
- A hint is shown once per match; the floating window leaves Insert mode,
  sizes itself to its content and closes with `q`, `<Esc>` or `<CR>`.
- New `require('kaizen').setup()` with `style` (`float`, `notify` or a
  function), `border`, `patterns`, `default_patterns` and
  `excluded_filetypes`.
- New commands `:VimKaizenEnable`, `:VimKaizenDisable`, `:VimKaizenRemove`
  and `:VimKaizenList`. `:VimKaizenAdd` accepts suggestions with spaces.
- The code moved to `lua/kaizen/`; the global `_G.vim_kaizen_*` variables and
  functions are gone. Use the Lua API instead.
- Requires Neovim 0.10.

## v0.0.2

- `:VimKaizenAdd` for user-defined patterns.

## v0.0.1

- Initial release.
