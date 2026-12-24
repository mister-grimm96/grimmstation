return {
	{
		"Vigemus/iron.nvim",
		ft = { "python" },
		config = function()
			local iron = require("iron.core")
			local view = require("iron.view")
			local common = require("iron.fts.common")

			iron.setup({
				config = {
					scratch_repl = true,

					repl_definition = {
						python = {
							command = { "bash", "-c", "stty -echo; exec ipython --no-autoindent" },
							format = common.bracketed_paste_python,
							block_dividers = { "# %%", "#%%" },
						},
					},

					repl_open_cmd = view.split.horizontal.botright(15),
				},

				keymaps = {
					toggle_repl = "<leader>rr",
					restart_repl = "<leader>rR",

					send_line = "<leader>sl",
					visual_send = "<leader>sc",
					send_file = "<leader>sf",

					send_paragraph = "<leader>sp",
					send_code_block = "<leader>sb",
					send_code_block_and_move = "<leader>sn",

					interrupt = "<leader>si",
					exit = "<leader>sq",
					clear = "<leader>cl",
				},

				highlight = {
					italic = true,
				},

				ignore_blank_lines = true,
			})

			vim.keymap.set("n", "<leader>rf", "<cmd>IronFocus<CR>")
			vim.keymap.set("n", "<leader>rh", "<cmd>IronHide<CR>")
		end,
	},
}
