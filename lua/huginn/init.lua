local config = require("huginn.config")

local M = {}
local specs

-- Existing lazy.nvim configurations can include these specs in their single setup call.
function M.specs()
  if not specs then
    config.setup()
    specs = require("huginn.lazy")
    if config.get().ai.enabled then
      require("huginn.ai.usage").setup()
    end
    require("huginn.keymaps").setup()
  end
  return specs
end

function M.setup()
  if specs then return end

  local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

  if not vim.uv.fs_stat(lazypath) then
    local out = vim.fn.system({
      "git", "clone", "--filter=blob:none",
      "--branch=stable",
      "https://github.com/folke/lazy.nvim.git",
      lazypath,
    })
    if vim.v.shell_error ~= 0 then
      error("Failed to clone lazy.nvim:\n" .. out)
    end
  end

  vim.opt.rtp:prepend(lazypath)

  require("lazy").setup(M.specs(), { checker = { enabled = true } })
end

return M
