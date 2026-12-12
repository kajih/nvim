-- Generated from fnl/sneak/init.fnl by `make`. Do not edit.
local api = vim.api
local ns = api.nvim_create_namespace("sneak")
local M = {}
local state = {chars = nil, owner = "ft", backward = false}
local function pattern(chars)
  local _1_
  if chars:find("%u") then
    _1_ = "\\C"
  else
    _1_ = "\\c"
  end
  return ("\\V" .. _1_ .. vim.fn.escape(chars, "\\"))
end
local function clear_highlights(buf)
  if api.nvim_buf_is_valid(buf) then
    return api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  else
    return nil
  end
end
local function highlight(pat)
  local buf = api.nvim_get_current_buf()
  local here = api.nvim_win_get_cursor(0)
  local group = api.nvim_create_augroup("sneak-highlight", {clear = true})
  clear_highlights(buf)
  for _, m in ipairs(vim.fn.matchbufline(buf, pat, vim.fn.line("w0"), vim.fn.line("w$"))) do
    api.nvim_buf_set_extmark(buf, ns, (m.lnum - 1), m.byteidx, {end_col = (m.byteidx + #m.text), hl_group = "Sneak"})
  end
  local function _4_(ev)
    if ((ev.event == "CursorMoved") and vim.deep_equal(api.nvim_win_get_cursor(0), here)) then
      return false
    else
      clear_highlights(buf)
      return true
    end
  end
  return api.nvim_create_autocmd({"CursorMoved", "InsertEnter", "WinLeave", "BufLeave"}, {group = group, callback = _4_})
end
M.jump = function(bytes, backward, count)
  local chars
  local function _6_()
    local tbl_26_ = {}
    local i_27_ = 0
    for _, b in ipairs(bytes) do
      local val_28_ = string.char(b)
      if (nil ~= val_28_) then
        i_27_ = (i_27_ + 1)
        tbl_26_[i_27_] = val_28_
      else
      end
    end
    return tbl_26_
  end
  chars = table.concat(_6_())
  local pat = pattern(chars)
  local mode = api.nvim_get_mode().mode
  local flags
  if backward then
    flags = "bW"
  else
    flags = "W"
  end
  if (mode == "n") then
    vim.cmd("normal! m'")
  else
  end
  local found = 0
  for _ = 1, count do
    if (vim.fn.search(pat, flags) > 0) then
      found = (found + 1)
    else
    end
  end
  if (found == 0) then
    return api.nvim_echo({{("sneak: \"" .. chars .. "\" not found"), "WarningMsg"}}, false, {})
  elseif not vim.startswith(mode, "no") then
    return highlight(pat)
  else
    return nil
  end
end
local function command(chars, backward, count)
  return string.format("<Cmd>lua require('sneak').jump({%s}, %s, %d)<CR>", table.concat({chars:byte(1, -1)}, ","), tostring(backward), count)
end
local function read_char()
  local ok, c = pcall(vim.fn.getcharstr)
  if (ok and (c ~= string.char(27))) then
    return c
  else
    return nil
  end
end
local function sneak_expr(backward, cancel)
  local function _13_()
    local c1 = read_char()
    local c2 = (c1 and read_char())
    if c2 then
      local chars = (c1 .. c2)
      state.chars = chars
      state.backward = backward
      state.owner = "sneak"
      return command(chars, backward, vim.v.count1)
    else
      return cancel
    end
  end
  return _13_
end
local function repeat_expr(reverse, native)
  local function _15_()
    if ((state.owner == "sneak") and state.chars) then
      return command(state.chars, (state.backward ~= reverse), vim.v.count1)
    else
      return native
    end
  end
  return _15_
end
local function ft_expr(key)
  local function _17_()
    state.owner = "ft"
    return key
  end
  return _17_
end
M.setup = function()
  api.nvim_set_hl(0, "Sneak", {link = "Search", default = true})
  local map
  local function _18_(modes, lhs, rhs, desc)
    return vim.keymap.set(modes, lhs, rhs, {expr = true, desc = desc})
  end
  map = _18_
  map("n", "s", sneak_expr(false, ""), "Sneak forward")
  map("n", "S", sneak_expr(true, ""), "Sneak backward")
  map("x", "s", sneak_expr(false, ""), "Sneak forward")
  map("x", "Z", sneak_expr(true, ""), "Sneak backward")
  map("o", "z", sneak_expr(false, "<Esc>"), "Sneak forward")
  map("o", "Z", sneak_expr(true, "<Esc>"), "Sneak backward")
  map({"n", "x", "o"}, ";", repeat_expr(false, ";"), "Repeat sneak or f/t")
  map({"n", "x", "o"}, ",", repeat_expr(true, ","), "Repeat sneak or f/t, reversed")
  for _, key in ipairs({"f", "F", "t", "T"}) do
    map({"n", "x", "o"}, key, ft_expr(key), nil)
  end
  return nil
end
return M
