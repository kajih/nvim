-- Fennel experimentation: Conjure REPL + parinfer.
return {
  {
    'Olical/conjure',
    ft = { 'fennel' },
    init = function()
      -- Kör systemets fennel-binär istället för Neovims inbyggda LuaJIT
      vim.g['conjure#filetype#fennel'] = 'conjure.client.fennel.stdio'
      -- localleader is <Space>, which collides with <leader>e / <leader>l;
      -- put all Conjure mappings under <leader>c instead (e.g. <leader>cee).
      vim.g['conjure#mapping#prefix'] = '<leader>c'
    end,
  },
  { 'eraserhd/parinfer-rust', build = 'cargo build --release', ft = { 'fennel' } },
}
