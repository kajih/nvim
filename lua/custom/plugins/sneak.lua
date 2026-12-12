-- Local two-character motion plugin, written in Fennel (see plugins/sneak.nvim).
-- Edit plugins/sneak.nvim/fnl/sneak/init.fnl, then run `make` in that directory.
return {
  dir = vim.fn.stdpath 'config' .. '/plugins/sneak.nvim',
  name = 'sneak',
  config = function()
    require('sneak').setup()
  end,
}
