return {
	{
		"nvim-telescope/telescope.nvim",
		tag = "0.1.8",
		dependencies = { "nvim-lua/plenary.nvim" },
		config = function()
			local builtin = require("telescope.builtin")
			-- Two streaming passes with disjoint results (no sort, so results show immediately):
			-- 1. hidden files that git doesn't ignore, minus .env files
			-- 2. .env files even when gitignored
			-- Heavy dirs are excluded via .telescopeignore because .gitignore doesn't apply
			-- outside a repo (e.g. ~). rg still honours --ignore-file under --no-ignore.
			local ignore_file = vim.fn.stdpath("config") .. "/.telescopeignore"
			local excludes = "--ignore-file " .. vim.fn.shellescape(ignore_file)
			local find_files = function()
				builtin.find_files({
					find_command = {
						"sh",
						"-c",
						"rg --files --hidden "
							.. excludes
							.. " --glob '!.env*'; rg --files --hidden --no-ignore "
							.. excludes
							.. " --glob '.env*'",
					},
				})
			end

			vim.keymap.set("n", "<C-p>", function()
				find_files()
			end, { desc = "Find files" })
			vim.keymap.set("n", "<leader>tg", builtin.live_grep, { desc = "Telescope live grep" })
			vim.keymap.set("n", "<leader>tf", function()
				local ok = pcall(builtin.git_files)
				if not ok then
					find_files()
				end
			end, { desc = "Telescope git files" })
		end,
	},
	{
		"nvim-telescope/telescope-ui-select.nvim",
		config = function()
			require("telescope").setup({
				defaults = {
					preview = { treesitter = false },
				},
				extensions = {
					["ui-select"] = {
						require("telescope.themes").get_dropdown({}),
					},
				},
			})
			require("telescope").load_extension("ui-select")
		end,
	},
}
