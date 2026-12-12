-- Fennel experimentation: Conjure REPL + parinfer.
return {
  {
    'Olical/conjure',
    ft = { 'fennel' },
    init = function()
      -- Kör systemets fennel-binär istället för Neovims inbyggda LuaJIT
      vim.g['conjure#filetype#fennel'] = 'conjure.client.fennel.stdio'
      -- localleader is <Space>, which collides with <leader>e / <leader>l;
      -- put all Conjure mappings under <leader>c instead (e.g. <leader>ceb).
      vim.g['conjure#mapping#prefix'] = '<leader>c'
      -- The two most-used evals get easy keys; a list means "no prefix".
      -- <leader><leader> is a pure prefix: never map it bare, or every
      -- <leader><leader>x mapping makes it wait for timeoutlen.
      vim.g['conjure#mapping#eval_current_form'] = { '<leader><leader>ee' }
      vim.g['conjure#mapping#eval_root_form'] = { '<leader><leader>er' }
    end,
  },
  { 'eraserhd/parinfer-rust', build = 'cargo build --release', ft = { 'fennel' } },
}
