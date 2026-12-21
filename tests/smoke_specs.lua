-- Embedding Huginn in an existing lazy.nvim configuration must not call setup again.
package.loaded.lazy = { setup = function() error("nested lazy.setup") end }
local huginn = require("huginn")
local specs = huginn.specs()
assert(#specs > 0)
assert(huginn.specs() == specs)
huginn.setup()
assert(vim.fn.exists(":HuginnAIAuth") == 2)
assert(vim.fn.exists(":HuginnAIUsage") == 2)
print("Huginn embedded specs smoke test: OK")
vim.cmd("qa!")
