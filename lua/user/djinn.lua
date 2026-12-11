-- rust-djinn crate detection and its LSP. A djinn crate has a Cargo.toml at or
-- above the file that declares `[package.metadata.djinn]`.
--
-- rust-djinn-lsp runs *alongside* rust-analyzer (it only serves the `djinn!`
-- specs: status hints, smoke-test diagnostics, code lenses, commands). Its
-- binary comes from the project's devshell.
local M = {}

---@param manifest string path to a Cargo.toml
---@return boolean
local function declares_djinn(manifest)
	local ok, lines = pcall(vim.fn.readfile, manifest)
	if not ok then
		return false
	end
	for _, line in ipairs(lines) do
		if line:match("^%s*%[package%.metadata%.djinn%]") then
			return true
		end
	end
	return false
end

---@param path string file path (e.g. a buffer name)
---@return string|nil root directory of the enclosing djinn crate
function M.root(path)
	if path == "" then
		return nil
	end
	local manifests = vim.fs.find("Cargo.toml", {
		upward = true,
		path = vim.fs.dirname(vim.fs.normalize(path)),
		limit = math.huge,
	})
	for _, manifest in ipairs(manifests) do
		if declares_djinn(manifest) then
			return vim.fs.dirname(manifest)
		end
	end
	return nil
end

---Whether `dir` or a crate below it (a workspace member) is a djinn crate.
---Bounded: skips dot-dirs (.git, .djinnscratch jails) and `target`.
---@param dir string
---@param depth? integer levels below `dir` to search (default 4)
---@return boolean
function M.has_djinn_crate(dir, depth)
	depth = depth or 4
	local manifest = dir .. "/Cargo.toml"
	if vim.uv.fs_stat(manifest) and declares_djinn(manifest) then
		return true
	end
	if depth == 0 then
		return false
	end
	for name, kind in vim.fs.dir(dir) do
		if kind == "directory" and name ~= "target" and name ~= "node_modules" and not name:match("^%.") then
			if M.has_djinn_crate(dir .. "/" .. name, depth - 1) then
				return true
			end
		end
	end
	return false
end

---@param bufnr? integer defaults to the current buffer
---@return boolean
function M.is_djinn_buf(bufnr)
	return M.root(vim.api.nvim_buf_get_name(bufnr or 0)) ~= nil
end

local AGENT = "claude" -- djinn's own default is "codex"

---@param bufnr integer
---@return string|nil name of the fn/rel the cursor is in
local function enclosing_fn(bufnr)
	local row = vim.api.nvim_win_get_cursor(0)[1]
	for l = row, 1, -1 do
		local line = vim.api.nvim_buf_get_lines(bufnr, l - 1, l, false)[1] or ""
		local name = line:match("fn%s+([%w_]+)%s*%(") or line:match("rel%s+([%w_]+)%s*%(")
		if name then
			return name
		end
	end
end

local function command(client, bufnr, cmd, with_name, extra)
	return function()
		local args = { vim.uri_from_bufnr(bufnr) }
		if with_name then
			table.insert(args, enclosing_fn(bufnr) or "")
		end
		vim.list_extend(args, extra or {})
		client:request("workspace/executeCommand", { command = cmd, arguments = args }, function(err)
			if err then
				vim.notify(err.message or vim.inspect(err), vim.log.levels.ERROR)
			end
		end, bufnr)
	end
end

---@param client vim.lsp.Client
---@param bufnr integer
local function on_attach(client, bufnr)
	local function map(keys, fn, desc)
		vim.keymap.set("n", keys, fn, { buffer = bufnr, desc = "djinn: " .. desc })
	end
	map("<leader>di", command(client, bufnr, "djinn.implement", false, { AGENT }), "implement (" .. AGENT .. ")")
	map("<leader>dv", command(client, bufnr, "djinn.verify"), "verify")
	map("<leader>ds", command(client, bufnr, "djinn.smokeTest"), "smoke-test")
	map("<leader>do", command(client, bufnr, "djinn.openObligations", true), "open obligations")
	map("<leader>dp", command(client, bufnr, "djinn.openProofs", true), "open proofs")
	map("<leader>dg", command(client, bufnr, "djinn.openGuide"), "guide")
	map("<leader>dS", command(client, bufnr, "djinn.status"), "status")
	map("<leader>dl", vim.lsp.codelens.run, "run code lens on line")
	-- Proof status per fn arrives as inlay hints (shown by lsp-endhints).
	vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
end

function M.setup()
	local ok, wk = pcall(require, "which-key")
	if ok then
		wk.add({ { "<leader>d", group = "djinn" } })
	end
	vim.lsp.config("rust_djinn", {
		cmd = { "rust-djinn-lsp" },
		filetypes = { "rust" },
		root_dir = function(bufnr, on_dir)
			local root = M.root(vim.api.nvim_buf_get_name(bufnr))
			if root and vim.fn.executable("rust-djinn-lsp") == 1 then
				on_dir(root)
			end
		end,
		on_attach = on_attach,
	})
	vim.lsp.enable("rust_djinn")
end

return M
