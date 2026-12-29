-- Tier-1 behavioral tests for the FPP Neovim plugin.
--
-- These run under `nvim --headless` (via nvim-busted-action / nlua) so the full
-- `vim` API is available. The first group exercises plugin logic only; the
-- group "against the server" starts the real `fpp_lsp_server` (the path in
-- $FPP_LSP_SERVER, else `target/release` or `target/debug` of this repository)
-- and runs every command the plugin registers. A missing server fails it.

describe("fpp.nvim", function()
  local fpp

  local plugin_root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h") .. "/"
  package.path = plugin_root .. "lua/?.lua;" .. plugin_root .. "lua/?/init.lua;" .. package.path

  before_each(function()
    -- Reload the module fresh so each test sees default config.
    package.loaded["fpp"] = nil
    fpp = require("fpp")
  end)

  describe("filetype detection", function()
    it("maps .fpp and .fppi to the fpp filetype", function()
      -- ftdetect/fpp.lua registers the mapping via vim.filetype.add.
      dofile(plugin_root .. "ftdetect/fpp.lua")

      assert.are.equal("fpp", vim.filetype.match({ filename = "component.fpp" }))
      assert.are.equal("fpp", vim.filetype.match({ filename = "types.fppi" }))
    end)
  end)

  describe("setup()", function()
    it("uses documented defaults", function()
      fpp.setup()
      assert.are.equal("fpp_lsp_server", fpp.config.server_path)
      assert.are.equal("error", fpp.config.log_level)
      assert.are.same({ ".fpp-lsp", "locs.fpp", ".git" }, fpp.config.root_markers)
    end)

    it("merges user overrides over defaults", function()
      fpp.setup({ server_path = "/venv/bin/fpp_lsp_server", log_level = "debug" })
      assert.are.equal("/venv/bin/fpp_lsp_server", fpp.config.server_path)
      assert.are.equal("debug", fpp.config.log_level)
      -- Unspecified keys keep their defaults.
      assert.are.same({ ".fpp-lsp", "locs.fpp", ".git" }, fpp.config.root_markers)
    end)

    it("reflects overrides in the launch command", function()
      fpp.setup({ server_path = "/venv/bin/fpp_lsp_server", log_level = "warn" })
      assert.are.same(
        { "/venv/bin/fpp_lsp_server", "--stdio", "--log-level", "warn" },
        fpp.server_cmd()
      )
    end)

    it("registers the FileType autocmd and reload command", function()
      fpp.setup()

      local autocmds = vim.api.nvim_get_autocmds({
        group = "FppLsp",
        event = "FileType",
        pattern = "fpp",
      })
      assert.is_true(#autocmds > 0)

      assert.is_not_nil(vim.api.nvim_get_commands({})["FppReloadWorkspace"])
    end)
  end)

  -- Every user command of the plugin, against the real server. The list is
  -- compared with what `setup()` registers, so a new command without a case
  -- here fails.
  describe("against the server", function()
    local commands = { "FppReloadWorkspace" }
    local dir, notices, notify

    local function server()
      local candidates = {
        -- (not nil: `ipairs` would stop there)
        vim.env.FPP_LSP_SERVER or "",
        plugin_root .. "../../target/release/fpp_lsp_server",
        plugin_root .. "../../target/debug/fpp_lsp_server",
      }
      for _, path in ipairs(candidates) do
        if path ~= "" and vim.fn.executable(path) == 1 then
          return vim.fn.fnamemodify(path, ":p")
        end
      end
      error("no fpp_lsp_server below " .. plugin_root .. ": build it or set FPP_LSP_SERVER")
    end

    local function attached()
      local client = vim.lsp.get_clients({ name = "fpp", bufnr = 0 })[1]
      return client and client.initialized and client or nil
    end

    before_each(function()
      dir = vim.fn.tempname()
      vim.fn.mkdir(dir, "p")
      -- The workspace root is the directory of `locs.fpp`
      vim.fn.writefile({}, dir .. "/locs.fpp")
      vim.fn.writefile({ "constant a = nosuch" }, dir .. "/a.fpp")
      notices = {}
      notify = vim.notify
      vim.notify = function(message, level) -- luacheck: ignore 122
        table.insert(notices, { message, level })
      end
      dofile(plugin_root .. "ftdetect/fpp.lua")
      vim.cmd("filetype on")
      fpp.setup({ server_path = server() })
    end)

    after_each(function()
      vim.notify = notify -- luacheck: ignore 122
      for _, client in ipairs(vim.lsp.get_clients({ name = "fpp" })) do
        client:stop(true)
      end
      vim.cmd("silent! bwipeout!")
      vim.fn.delete(dir, "rf")
    end)

    it("has a case for every command that setup() registers", function()
      -- What a new setup() adds to the commands of an editor without them
      for _, name in ipairs(commands) do
        pcall(vim.api.nvim_del_user_command, name)
      end
      local before = vim.api.nvim_get_commands({})
      fpp.setup({ server_path = server() })
      local registered = {}
      for name in pairs(vim.api.nvim_get_commands({})) do
        if not before[name] then
          table.insert(registered, name)
        end
      end
      table.sort(registered)
      assert.are.same(commands, registered)
    end)

    it("FppReloadWorkspace makes the server read a new .fpp-lsp", function()
      vim.cmd("edit " .. vim.fn.fnameescape(dir .. "/a.fpp"))
      assert.are.equal("fpp", vim.bo.filetype)
      assert.is_true(vim.wait(30000, function() return attached() ~= nil end, 20))
      -- Without a project configuration the file is not analyzed
      vim.wait(1000, function() return #vim.diagnostic.get(0) > 0 end, 20)
      assert.are.same({}, vim.diagnostic.get(0))

      -- The server learns about the new file from this command alone: the
      -- client of this test does not report file changes
      vim.fn.writefile({ "scanWorkspace: true" }, dir .. "/.fpp-lsp")
      vim.cmd("FppReloadWorkspace")

      assert.is_true(vim.wait(30000, function() return #vim.diagnostic.get(0) > 0 end, 20))
      local diagnostics = vim.diagnostic.get(0)
      assert.are.equal(1, #diagnostics)
      assert.are.equal("symbol nosuch is not defined", diagnostics[1].message)
      -- and the command says that the server answered
      assert.is_true(vim.wait(30000, function()
        for _, notice in ipairs(notices) do
          if notice[1] == "FPP: project configuration reloaded" then
            return true
          end
        end
        return false
      end, 20))
    end)

    -- Fourteenth review, finding 8: the root was the repository, where the
    -- server finds no `.fpp-lsp`, and nothing was analyzed
    it("takes the directory of .fpp-lsp below a git repository as the root", function()
      vim.fn.delete(dir .. "/locs.fpp")
      vim.fn.mkdir(dir .. "/.git", "p")
      vim.fn.mkdir(dir .. "/project", "p")
      vim.fn.writefile({ "scanWorkspace: true" }, dir .. "/project/.fpp-lsp")
      vim.fn.writefile({ "constant a = nosuch" }, dir .. "/project/a.fpp")
      vim.cmd("edit " .. vim.fn.fnameescape(dir .. "/project/a.fpp"))
      assert.is_true(vim.wait(30000, function() return attached() ~= nil end, 20))
      assert.are.equal(vim.uv.fs_realpath(dir .. "/project"), vim.uv.fs_realpath(attached().root_dir))
      assert.is_true(vim.wait(30000, function() return #vim.diagnostic.get(0) > 0 end, 20))
      assert.are.equal("symbol nosuch is not defined", vim.diagnostic.get(0)[1].message)
    end)

    -- Seventeenth review, finding 3: `$` is no character of a word to
    -- Neovim (`iskeyword`), so for the candidate `module` after a typed
    -- `$m` the text `$module` was put after the `$`: `$$module`. The
    -- server says what is replaced (`textEdit`). Each case types part of a
    -- use in a model that the reference accepts
    -- (`fpp_lsp_server/tests/models/completion-insert`), accepts a
    -- candidate of the completion of Neovim, and the text is the model.
    -- The keys are typed in a second Neovim (Insert mode waits for keys,
    -- so the one that runs the test cannot be in it).
    it("writes the name of an accepted completion", function()
      local model = plugin_root .. "../../fpp_lsp_server/tests/models/completion-insert/"
      vim.fn.writefile({ "scanWorkspace: true" }, dir .. "/.fpp-lsp")
      for _, name in ipairs({ "a.fpp", "b.fpp", "fw.fpp" }) do
        vim.fn.writefile(vim.fn.readfile(model .. name), dir .. "/" .. name)
      end
      local whole = vim.fn.readfile(model .. "b.fpp")
      local editor = vim.fn.jobstart({ vim.v.progpath, "--embed", "--headless", "-u", "NONE", "-n" }, { rpc = true })
      local function there(code, ...)
        return vim.rpcrequest(editor, "nvim_exec_lua", code, { ... })
      end
      local function keys(text)
        vim.rpcrequest(editor, "nvim_input", text)
      end
      there([[
        local root, server, file = ...
        vim.opt.rtp:prepend(root)
        dofile(root .. "ftdetect/fpp.lua")
        vim.cmd("filetype on")
        require("fpp").setup({ server_path = server })
        vim.cmd.edit(file)
      ]], plugin_root, server(), dir .. "/b.fpp")
      assert.is_true(vim.wait(30000, function()
        return there([[
          local client = vim.lsp.get_clients({ name = "fpp", bufnr = 0 })[1]
          return client ~= nil and client.initialized == true
        ]])
      end, 20))
      -- line, what is typed in it up to the cursor, what is after the
      -- cursor, the candidate
      local cases = {
        { 1, "constant x = $module.$c", "", "constant" },
        { 1, "constant x = $module.c", "", "constant" },
        { 1, "constant x = $m", ".$constant", "module" },
        { #whole, "constant z = $module.p", "", "plain" },
      }
      for _, case in ipairs(cases) do
        local line, typed, rest, label = unpack(case)
        local said = typed .. "|" .. rest .. ", " .. label
        there([[
          local whole, line, text, column = ...
          vim.api.nvim_buf_set_lines(0, 0, -1, false, whole)
          vim.api.nvim_buf_set_lines(0, line - 1, line, false, { text })
          vim.api.nvim_win_set_cursor(0, { line, column })
        ]], whole, line, typed .. rest, #typed - 1)
        -- Insert mode after the last character typed, and the completion
        -- of the client
        keys("a<C-x><C-o>")
        local offered = {}
        vim.wait(30000, function()
          offered = there("return vim.fn.complete_info({ 'items' }).items")
          return #offered > 0
        end, 20)
        local at
        for index, item in ipairs(offered) do
          if vim.tbl_get(item, "user_data", "nvim", "lsp", "completion_item", "label") == label then
            at = index - 1
          end
        end
        if at == nil then
          keys("<C-e><Esc>")
        end
        assert.is_truthy(at, said .. ": not offered: " .. vim.inspect(offered))
        for _ = 0, #offered do
          if there("return vim.fn.complete_info({ 'selected' }).selected") == at then
            break
          end
          keys("<C-n>")
        end
        assert.are.equal(at, there("return vim.fn.complete_info({ 'selected' }).selected"), said)
        keys("<C-y><Esc>")
        assert.is_true(vim.wait(30000, function()
          return there("return vim.api.nvim_get_mode().mode") == "n"
        end, 20), said)
        assert.are.same(whole, there("return vim.api.nvim_buf_get_lines(0, 0, -1, false)"), said)
      end
      vim.fn.jobstop(editor)
    end)

    -- Review of area 6, E2, and of area 5: what no case told from its defect
    -- (`tests/plants/nvim`)
    it("starts in the working directory where no marker is, with a backtrace", function()
      vim.fn.delete(dir .. "/locs.fpp")
      assert.is_nil(vim.fs.root(dir, fpp.config.root_markers))
      vim.cmd("edit " .. vim.fn.fnameescape(dir .. "/a.fpp"))
      assert.is_true(vim.wait(30000, function() return attached() ~= nil end, 20))
      assert.are.equal(vim.uv.fs_realpath(vim.fn.getcwd()), vim.uv.fs_realpath(attached().root_dir))
      assert.are.same({ RUST_BACKTRACE = "1" }, attached().config.cmd_env)
    end)

    it("setup() a second time leaves one start for a file", function()
      fpp.setup({ server_path = server() })
      assert.are.equal(1, #vim.api.nvim_get_autocmds({ group = "FppLsp", event = "FileType" }))
    end)

    it("FppReloadWorkspace says the error of the server", function()
      vim.cmd("edit " .. vim.fn.fnameescape(dir .. "/a.fpp"))
      assert.is_true(vim.wait(30000, function() return attached() ~= nil end, 20))
      local client = attached()
      local request = client.request
      client.request = function(_, method, _, handler)
        assert.are.equal("fpp/reloadWorkspace", method)
        handler({ code = -32603, message = "no such workspace" })
        return true, 1
      end
      vim.cmd("FppReloadWorkspace")
      client.request = request
      assert.are.same({ "FPP: reload failed: no such workspace", vim.log.levels.ERROR }, notices[#notices])
    end)

    it("FppReloadWorkspace asks the server of this buffer, not one of another", function()
      vim.cmd("edit " .. vim.fn.fnameescape(dir .. "/a.fpp"))
      assert.is_true(vim.wait(30000, function() return attached() ~= nil end, 20))
      vim.cmd("new")
      assert.are.equal(1, #vim.lsp.get_clients({ name = "fpp" }))
      vim.cmd("FppReloadWorkspace")
      -- (the server may have said something of the workspace before)
      assert.are.same(
        { "FPP: no language server is attached to this buffer", vim.log.levels.WARN },
        notices[#notices]
      )
      vim.cmd("silent! bwipeout!")
    end)

    it("FppReloadWorkspace without a server says so and does not raise", function()
      vim.cmd("enew")
      vim.cmd("FppReloadWorkspace")
      assert.are.same(
        { { "FPP: no language server is attached to this buffer", vim.log.levels.WARN } },
        notices
      )
    end)
  end)
end)
