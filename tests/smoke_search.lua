local root = vim.fn.tempname()
vim.fn.mkdir(root .. "/nested", "p")
vim.fn.writefile({ "[project]" }, root .. "/pyproject.toml")
vim.cmd.edit(vim.fn.fnameescape(root .. "/nested/example.py"))
local selected
package.loaded["telescope.builtin"] = {
  find_files = function(opts) selected = { "files", opts.cwd } end,
  live_grep = function(opts) selected = { "text", opts.cwd } end,
}
for _, spec in ipairs(require("huginn").specs()) do
  if spec[1] == "nvim-telescope/telescope.nvim" then
    assert(spec.cmd == "Telescope")
    assert(spec.keys[1][1] == "<leader>ff")
    spec.keys[1][2]()
    assert(vim.deep_equal(selected, { "files", root }))
    assert(spec.keys[2][1] == "<leader>fg")
    spec.keys[2][2]()
    assert(vim.deep_equal(selected, { "text", root }))
    print("Huginn Telescope smoke test: OK")
    vim.cmd("qa!")
  end
end
error("Telescope spec is missing")
