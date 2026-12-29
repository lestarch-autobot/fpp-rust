-- FPP language server integration for Neovim, built on the native `vim.lsp`
-- client (no external plugins required, Neovim >= 0.11).
--
-- Point `opts.server_path` at the `fpp_lsp_server` executable of fpp-rust
-- (README.md, "Requirements").

local M = {}

local defaults = {
  -- Absolute path to the `fpp_lsp_server` executable. The default assumes it is
  -- resolvable on $PATH; override with the full path.
  server_path = "fpp_lsp_server",
  -- Server logging level: debug | info | warn | error | off.
  log_level = "error",
  -- Markers used to locate the workspace root, in priority order.
  root_markers = { ".fpp-lsp", "locs.fpp", ".git" },
}

M.config = vim.deepcopy(defaults)

--- Build the command used to launch the language server.
---@return string[]
function M.server_cmd()
  return {
    M.config.server_path,
    "--stdio",
    "--log-level",
    M.config.log_level,
  }
end

--- The workspace root of a buffer: the nearest directory above it with the
--- first of `root_markers` that any directory above it has. (Neovim 0.11 takes a
--- list of markers as of equal priority, so they are looked up one by one.)
---@param bufnr integer
---@return string
function M.root_dir(bufnr)
  for _, marker in ipairs(M.config.root_markers) do
    local root = vim.fs.root(bufnr, marker)
    if root then
      return root
    end
  end
  return vim.fn.getcwd()
end

local checked = {}

--- Warn, once for each server, if it is not the fpp-rust build: the server of
--- fpp-tools (`pip install fprime-fpp-lsp`) has the same name.
---@param server_path string
local function warn_if_other_server(server_path)
  if checked[server_path] then
    return
  end
  checked[server_path] = true
  -- An executable that cannot be run raises; starting it says so
  pcall(vim.system, { server_path, "--version" }, { text = true, timeout = 5000 }, function(result)
    local version = vim.trim(result.stdout or "")
    if result.code == 0 and not version:find("(fpp-rust)", 1, true) then
      vim.schedule(function()
        vim.notify(
          ("FPP: %s is not the fpp-rust build (its version: %s)"):format(server_path, version),
          vim.log.levels.WARN
        )
      end)
    end
  end)
end

--- Start (or reuse) the FPP language server for the current buffer.
local function start_client()
  warn_if_other_server(M.config.server_path)
  local bufnr = vim.api.nvim_get_current_buf()

  vim.lsp.start({
    name = "fpp",
    cmd = M.server_cmd(),
    root_dir = M.root_dir(bufnr),
    cmd_env = { RUST_BACKTRACE = "1" },
  }, { bufnr = bufnr })
end

--- Configure and enable the FPP language server.
---@param opts table|nil Overrides for `server_path`, `log_level`, `root_markers`.
function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", vim.deepcopy(defaults), opts or {})

  local group = vim.api.nvim_create_augroup("FppLsp", { clear = true })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "fpp",
    callback = start_client,
  })

  -- Project configuration lives in a `.fpp-lsp` file at the workspace root, which
  -- the server discovers and reloads on change. This command asks the server to
  -- re-run discovery on demand.
  vim.api.nvim_create_user_command("FppReloadWorkspace", function()
    local client = vim.lsp.get_clients({ name = "fpp", bufnr = 0 })[1]
    if not client then
      vim.notify("FPP: no language server is attached to this buffer", vim.log.levels.WARN)
      return
    end
    -- `client:request` requires a handler when none is registered for the
    -- method: without one it raises on every use
    client:request("fpp/reloadWorkspace", nil, function(err)
      if err then
        vim.notify("FPP: reload failed: " .. tostring(err.message), vim.log.levels.ERROR)
      else
        vim.notify("FPP: project configuration reloaded", vim.log.levels.INFO)
      end
    end)
  end, { desc = "FPP: re-run project discovery (.fpp-lsp)" })
end

return M
