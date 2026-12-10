-- Verus crate detection: a Cargo.toml at or above the file that declares
-- `[package.metadata.verus]` (what `cargo verus new` generates).
local M = {}

---@param manifest string path to a Cargo.toml
---@return boolean
local function declares_verus(manifest)
	local ok, lines = pcall(vim.fn.readfile, manifest)
	if not ok then
		return false
	end
	for _, line in ipairs(lines) do
		if line:match("^%s*%[package%.metadata%.verus%]") then
			return true
		end
	end
	return false
end

---@param path string file path (e.g. a buffer name)
---@return string|nil root directory of the enclosing Verus crate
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
		if declares_verus(manifest) then
			return vim.fs.dirname(manifest)
		end
	end
	return nil
end

---@param bufnr? integer defaults to the current buffer
---@return boolean
function M.is_verus_buf(bufnr)
	return M.root(vim.api.nvim_buf_get_name(bufnr or 0)) ~= nil
end

return M
