------------------------
-- package management --
------------------------


local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable", -- latest stable release
		lazypath,
	})
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	-- colorscheme --
	{'catppuccin/nvim', name = "catppuccin"},
	{ "ellisonleao/gruvbox.nvim", name = "gruvbox"},
	'folke/tokyonight.nvim',


	-- indent lines --
	{
		"lukas-reineke/indent-blankline.nvim", main = "ibl", opts = {}
	},
	-- tree-sitter (higlighting) --
	{
		'nvim-treesitter/nvim-treesitter',
		dependencies = {
			'nvim-treesitter/nvim-treesitter-textobjects',
		},
		config = function()
			pcall(require('nvim-treesitter.install').update { with_sync = true })
		end,
	},
	'nvim-treesitter/playground',


	-- autopairs --
	{
		'windwp/nvim-autopairs',
		config = function()
			require('nvim-autopairs').setup()
		end,
	},

	-- telescope --
	{
		'nvim-telescope/telescope.nvim', tag = '0.1.4',
		-- or                              , branch = '0.1.1',
		dependencies = { 'nvim-lua/plenary.nvim' }
	},

	-- undotree --
	'mbbill/undotree',

	-- tabline --
	'romgrk/barbar.nvim',
	'nvim-tree/nvim-web-devicons',


	-- lua line --
	{
		'nvim-lualine/lualine.nvim',
		requires = { 'kyazdani42/nvim-web-devicons', opt = true }
	},


	-- lsp zero --
	{
		'VonHeikemen/lsp-zero.nvim',
		branch = 'v1.x',
		dependencies = {
			-- LSP Support
			{'neovim/nvim-lspconfig'},             -- Required
			{'williamboman/mason.nvim'},           -- Optional
			{'williamboman/mason-lspconfig.nvim'}, -- Optional
			-- Autocompletion
			{'hrsh7th/nvim-cmp'},         -- Required
			{'hrsh7th/cmp-nvim-lsp'},     -- Required
			{'hrsh7th/cmp-buffer'},       -- Optional
			{'hrsh7th/cmp-path'},         -- Optional
			{'saadparwaiz1/cmp_luasnip'}, -- Optional
			{'hrsh7th/cmp-nvim-lua'},     -- Optional
			-- Snippets
			{'L3MON4D3/LuaSnip'},             -- Required
			{'rafamadriz/friendly-snippets'}, -- Optional
			-- icons
			{'nvim-tree/nvim-web-devicons'}
		}
	},

	--lsp stuff 
	'neovim/nvim-lspconfig',

	-- Snippets --
	'L3MON4D3/LuaSnip',
	'rafamadriz/friendly-snippets',

	-- Autocompletion icons (doesn't work)--
	'onsails/lspkind.nvim',

	-- diagnostics with trouble --
	{
		"folke/trouble.nvim",
		opts = {}, -- for default options, refer to the configuration section for custom setup.
		cmd = "Trouble",
		keys = {
			{
				"<leader>xx",
				"<cmd>Trouble diagnostics toggle<cr>",
				desc = "Diagnostics (Trouble)",
			},
			{
				"<leader>xX",
				"<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
				desc = "Buffer Diagnostics (Trouble)",
			},
			{
				"<leader>cs",
				"<cmd>Trouble symbols toggle focus=false<cr>",
				desc = "Symbols (Trouble)",
			},
			{
				"<leader>cl",
				"<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
				desc = "LSP Definitions / references / ... (Trouble)",
			},
			{
				"<leader>xL",
				"<cmd>Trouble loclist toggle<cr>",
				desc = "Location List (Trouble)",
			},
			{
				"<leader>xQ",
				"<cmd>Trouble qflist toggle<cr>",
				desc = "Quickfix List (Trouble)",
			},
		},
	},

	-- multiline edit --
	--'mg979/vim-visual-multi',

	-- which key -- it got annoying use it if you want
	--{
		--    "folke/which-key.nvim",
		--    config = function()
			--    vim.o.timeout = true
			--    vim.o.timeoutlen = 800
			--    require("which-key").setup({
				--    -- your configuration comes here
				--    -- or leave it empty to use the default settings
				--    -- refer to the configuration section below
				--    })
				--    end,
				--},

				-- file tree --
				{
					'nvim-tree/nvim-tree.lua',
					requires = {
						'nvim-tree/nvim-web-devicons', -- optional, for file icons
					},
				},

				-- smart splits --
				'mrjones2014/smart-splits.nvim',

				-- notifications --
				--'rcarriga/nvim-notify',

				-- context --
				{
					"utilyre/barbecue.nvim",
					name = "barbecue",
					version = "*",
					dependencies = {
						"SmiteshP/nvim-navic",
						"nvim-tree/nvim-web-devicons", -- optional dependency
					},
					opts = {
						-- configurations go here
					},
				},

				-- vimpeccable (useful for configuration stuffs) --
				'svermeulen/vimpeccable',
					-- custom start screen --
					{
						'goolord/alpha-nvim',
						requires = { 'nvim-tree/nvim-web-devicons' },
						config = function ()
							require'alpha'.setup(require'alpha.themes.startify'.config)
						end
					},

					-- minimap --
					'stevearc/aerial.nvim',

					-- scroll bar --
					'petertriho/nvim-scrollbar',

					-- godot stuff --
					'lommix/godot.nvim',

					-- debugging --
					'theHamsta/nvim-dap-virtual-text',

					{ 'kosayoda/nvim-lightbulb' },
					{ 'weilbith/nvim-code-action-menu', cmd = 'CodeActionMenu',},

							-- Refactoring --
							{
								"ThePrimeagen/refactoring.nvim",
								dependencies = {
									"nvim-lua/plenary.nvim",
									"nvim-treesitter/nvim-treesitter",
								},
								config = function()
									require("refactoring").setup()
								end,
							},
							-- live markdown --
							{
								"iamcco/markdown-preview.nvim",
								cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
								ft = { "markdown" },
								build = function() vim.fn["mkdp#util#install"]() end,
								--"iamcco/markdown-preview.nvim",
								--cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
								--build = "cd app && yarn install",
								--init = function()
									--    vim.g.mkdp_filetypes = { "markdown" }
									--end,
									--ft = { "markdown" }, 
								},

								{
									"lervag/vimtex",
									lazy = false,     -- we don't want to lazy load VimTeX
									-- tag = "v2.15", -- uncomment to pin to a specific release
									init = function()
										-- VimTeX configuration goes here, e.g.
										vim.g.vimtex_view_method = "mupdf"
									end
								},
								-- readline --
								--'linty-org/readline.nvim'
								{
									'turbio/bracey.vim'
								},
								{
									'chomosuke/typst-preview.nvim',
									lazy = false, -- or ft = 'typst'
									version = '1.*',
									opts = {}, -- lazy.nvim will implicitly calls `setup {}`
								}
							})
