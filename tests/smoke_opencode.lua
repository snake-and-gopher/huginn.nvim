local root = vim.fn.tempname() .. " project"
vim.fn.mkdir(root .. "/nested", "p")
vim.fn.writefile({ "[project]" }, root .. "/pyproject.toml")
local executable = root .. "/opencode"
vim.fn.writefile({ "#!/bin/sh", "pwd > opencode-cwd" }, executable)
assert(vim.fn.setfperm(executable, "rwx------") == 1)
vim.env.PATH = root
vim.cmd.edit(vim.fn.fnameescape(root .. "/nested/test.py"))
require("huginn.keymaps").setup()
assert(vim.fn.exists(":HuginnOpenCode") == 2)
vim.cmd.HuginnOpenCode()
assert(vim.bo.buftype == "terminal")
assert(vim.wait(2000, function() return vim.fn.filereadable(root .. "/opencode-cwd") == 1 end))
assert(vim.fn.readfile(root .. "/opencode-cwd")[1] == root)
vim.fn.delete(root, "rf")
print("Huginn OpenCode smoke test: OK")
vim.cmd("qa!")
