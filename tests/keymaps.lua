-- Run with the packaged configuration. The check falls through to :cquit on error.
local function keys(input)
  vim.api.nvim_feedkeys(vim.keycode(input), "xt", false)
  assert(vim.v.errmsg == "", vim.v.errmsg)
end

local function expect(actual, expected)
  assert(vim.deep_equal(actual, expected), ("expected %s, got %s"):format(vim.inspect(expected), vim.inspect(actual)))
end

assert(package.loaded.lazydev, "LazyDev was not initialized")
assert(vim.lsp.is_enabled("lua_ls"), "LuaLS was not enabled")
expect(vim.fn.maparg("gr", "n"), "")
expect(vim.keycode(vim.fn.maparg("grr", "n")), vim.keycode("<Cmd>Glance references<CR>"))
for _, key in ipairs({ "gra", "grn", "gri", "grt", "grx" }) do
  assert(vim.fn.maparg(key, "n") ~= "", key .. " missing")
end

vim.bo.buftype = "nofile"
vim.api.nvim_buf_set_lines(0, 0, -1, false, {
  "local function example(first, second)",
  "  return first + second",
  "end",
  "local function another() end",
  "local function last() end",
})
vim.bo.filetype = "lua"
vim.treesitter.get_parser():parse()

keys('"ayaf')
expect(vim.fn.getreg("a"), "local function example(first, second)\n  return first + second\nend")
keys("gg0via") -- look ahead from before the parameter list
expect(vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos(".")), { "first" })
keys("<Esc><Space>sa")
expect(vim.api.nvim_get_current_line(), "local function example(second, first)")
keys("<Space>sA")
expect(vim.api.nvim_get_current_line(), "local function example(first, second)")

keys("gg0]m")
expect(vim.fn.line("."), 4)
keys(";")
expect(vim.fn.line("."), 5)
keys(",")
expect(vim.fn.line("."), 4)
keys("[m")
expect(vim.fn.line("."), 1)

-- Character motions must reclaim repeat after a Tree-sitter motion.
keys("0fo<CR>")
expect(vim.fn.col("."), 2)
keys(";<CR>")
expect(vim.fn.col("."), 13)

vim.cmd("qa!")
