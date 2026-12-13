-- Fennel experimentation: Conjure REPL + parinfer.
return {
  {
    'Olical/conjure',
    ft = { 'fennel' },
    init = function()
      -- Kör systemets fennel-binär istället för Neovims inbyggda LuaJIT
      vim.g['conjure#filetype#fennel'] = 'conjure.client.fennel.stdio'
      -- Conjure keeps its default <localleader> prefix; localleader is
      -- backslash (settings.lua), so e.g. \ee, \er, \eb, \ls.
    end,
  },
  { 'eraserhd/parinfer-rust', build = 'cargo build --release', ft = { 'fennel' } },
}
