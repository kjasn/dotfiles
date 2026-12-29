return {
	"folke/snacks.nvim",
	opts = {
		bigfile = {
			size = 512 * 1024,
			-- Keep Snacks' large-file optimizations without restoring syntax highlighting.
			setup = function(ctx)
				if vim.fn.exists(":NoMatchParen") ~= 0 then
					vim.cmd("NoMatchParen")
				end
				Snacks.util.wo(0, { foldmethod = "manual", foldenable = false, statuscolumn = "", conceallevel = 0 })
				vim.b.completion = false
				vim.b.minianimate_disable = true
				vim.b.minihipatterns_disable = true
				vim.treesitter.stop(ctx.buf)
				vim.bo[ctx.buf].syntax = "OFF"
			end,
		},
	},
}
