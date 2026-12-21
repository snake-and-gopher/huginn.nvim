local M = {}

function M.open()
  local executable = vim.fn.exepath("opencode")
  if executable == "" then
    vim.notify("Huginn: install OpenCode and add opencode to PATH", vim.log.levels.WARN)
    return
  end

  local root = vim.fs.root(0, { ".sdet.yaml", "pyproject.toml", ".git" })
    or vim.fn.getcwd()
  vim.cmd("botright new")
  local ok, job = pcall(vim.fn.jobstart, { executable }, { cwd = root, term = true })
  if not ok or job <= 0 then
    vim.cmd.close()
    vim.notify("Huginn: could not start OpenCode", vim.log.levels.ERROR)
    return
  end
  vim.cmd.startinsert()
end

return M
