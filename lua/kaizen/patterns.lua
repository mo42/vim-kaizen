-- Default patterns: keys as reported by `keytrans()` -> suggested alternative.
return {
  -- Operator + "to end of line"
  ['d$'] = 'D',
  ['c$'] = 'C',
  ['y$'] = 'Y',

  -- Delete, then insert: use change instead
  ['cc'] = 'S',
  ['xi'] = 's',
  ['cl'] = 's',
  ['dwi'] = 'cw',
  ['d2wi'] = 'c2w',
  ['d3wi'] = 'c3w',
  ['diwi'] = 'ciw',
  ['bdw'] = 'daw',
  ['bcw'] = 'ciw',

  -- Move, then insert
  ['$a'] = 'A',
  ['^i'] = 'I',
  ['^o'] = 'o',

  -- Line-wise movement
  ['j^'] = '+',
  ['k^'] = '-',
  ['jjj'] = '3j',
  ['kkk'] = '3k',
  ['hhh'] = '3h, b, or F{char}',
  ['lll'] = '3l, w, or f{char}',
  ['~~~'] = '3~ or g~iw',

  -- Whole-buffer operations without visual mode
  ['ggVGy'] = 'ggyG or :%y',
  ['ggVGd'] = 'ggdG or :%d',
  ['ggVG='] = 'gg=G',

  -- Line-wise visual mode for a single line
  ['Vy'] = 'yy',
  ['Vd'] = 'dd',

  -- Arrow keys
  ['<Left>'] = 'h',
  ['<Down>'] = 'j',
  ['<Up>'] = 'k',
  ['<Right>'] = 'l',
}
