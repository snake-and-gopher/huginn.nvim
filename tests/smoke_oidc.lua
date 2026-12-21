vim.env.XDG_DATA_HOME = vim.fn.tempname()
-- Exercise first login without contacting a provider or opening a browser.
local auth = require("huginn.ai.auth")
assert(auth.logout("test"), "logout without an existing credentials file")
local stopped = false
local opened = false
vim.ui.open = function(url)
  assert(not vim.in_fast_event())
  assert(url:find("code_challenge_method=S256", 1, true))
  opened = true
  return {}
end
local system = vim.system
vim.system = function(args, opts, done)
  if args[1] == "curl" then
    local discovery = args[3]:find("openid%-configuration")
    local response = discovery and {
      authorization_endpoint = "https://example.test/auth",
      token_endpoint = "https://example.test/token",
    } or { access_token = "test-token", expires_in = 60 }
    done({ code = 0, stdout = vim.json.encode(response) })
    return {}
  elseif opts and opts.stdout and args[2] == "-u" then
    assert(type(done) == "function")
    opts.stdout(nil, "PORT=123")
    opts.stdout(nil, "45\ncode=sample\n")
    return { kill = function(_, signal)
      stopped = true
      done({ code = 0, signal = signal })
    end }
  end
  return system(args, opts, done)
end
auth.login("test", {
  auth = { type = "oidc", issuer = "https://example.test", client_id = "test" },
})
assert(vim.wait(2000, function() return auth.status("test") end), "first login stores credentials")
assert(opened and stopped)
assert(auth.get("test").access_token == "test-token")
assert(auth.logout("test"))
assert(not auth.status("test"))
print("Huginn OIDC smoke test: OK")
vim.cmd("qa!")
