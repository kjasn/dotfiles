local function flash_jump()
	local origin = vim.api.nvim_get_current_win()
	require("flash").jump()
	local target = vim.api.nvim_get_current_win()
	if target == origin then
		return
	end

	-- Flash changes the window, but MiniFiles restores its own focus on refresh.
	local state = MiniFiles.get_explorer_state()
	for _, win in ipairs(state and state.windows or {}) do
		if win.win_id == target then
			local depth = vim.fn.index(state.branch, win.path) + 1
			local cursor = vim.api.nvim_win_get_cursor(target)
			MiniFiles.set_branch(state.branch, { depth_focus = depth })
			vim.api.nvim_win_set_cursor(0, cursor)
			return
		end
	end
end

local function copy_relative_path()
	local entry = MiniFiles.get_fs_entry()
	if not entry then
		return vim.notify("No file or directory under cursor", vim.log.levels.WARN)
	end

	local cwd = vim.split(vim.fn.getcwd(), "/", { trimempty = true })
	local target = vim.split(entry.path, "/", { trimempty = true })
	local i = 1
	while cwd[i] and cwd[i] == target[i] do
		i = i + 1
	end

	local parts = {}
	for _ = i, #cwd do
		table.insert(parts, "..")
	end
	vim.list_extend(parts, target, i)
	local path = #parts == 0 and "." or table.concat(parts, "/")
	vim.fn.setreg("+", path, "v")
	vim.notify("Copied: " .. path)
end

return {
	"nvim-mini/mini.nvim",
	lazy = true,
	keys = {
		{
			"<leader>E",
			":lua MiniFiles.open()<cr>",
			desc = "File Structure(cwd)",
		},
		{
			"<leader>e",
			":lua MiniFiles.open(vim.api.nvim_buf_get_name(0))<cr>:lua MiniFiles.reveal_cwd()<cr>",
			desc = "File Structure (Current File)",
		},
	},
	config = function()
		require("mini.files").setup()
		vim.api.nvim_create_autocmd("User", {
			pattern = "MiniFilesBufferCreate",
			callback = function(event)
				local buf = event.data.buf_id
				-- vim.keymap.set("n", "s", flash_jump, { buffer = buf, desc = "Flash" })
				vim.keymap.set("n", "gy", copy_relative_path, { buffer = buf, desc = "Copy Path Relative to CWD" })
			end,
		})
	end,
}
