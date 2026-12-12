-- nvim-treesitter `main` branch: only installs parsers/queries.
-- Highlighting is started via Neovim's built-in vim.treesitter.start().
-- Folding is configured in settings.lua (vim.treesitter.foldexpr).
-- Requires the `tree-sitter` CLI to compile parsers.
return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false,
  build = ':TSUpdate',
  config = function()
    require('nvim-treesitter').install {
      'c',
      'lua',
      'vim',
      'vimdoc',
      'query',
      'rust',
      'go',
      'python',
      'markdown',
      'markdown_inline',
      'fennel',
    }

    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
      desc = 'Start treesitter highlighting when a parser is available',
      callback = function(args)
        pcall(vim.treesitter.start, args.buf)
      end,
    })
  end,
}
