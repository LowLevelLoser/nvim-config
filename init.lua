--------------------
--     configs    --
--------------------
vim.api.nvim_command('filetype plugin indent on')
vim.api.nvim_command('syntax on')
vim.cmd.colorscheme("retrobox")
vim.g.mapleader = " "

--vim.opt.hlsearch = false
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.list = true
vim.opt.smartindent = true
vim.o.swapfile = false

-- Search settings
vim.opt.ignorecase = true                          -- Case insensitive search
vim.opt.smartcase = true                           -- Case sensitive if uppercase in search
vim.opt.incsearch = true                           -- Show matches as you type

--vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.softtabstop = 4
vim.o.tabstop = 4

-- File explorer
vim.g.netrw_banner = 0
vim.g.netrw_winsize = 20
vim.g.netrw_altv = 1
vim.g.netrw_keepdir = 0
vim.g.netrw_liststyle = 3

-- Open netrw in a vertical split on the right
vim.g.netrw_browse_split = 4

-- Open the tree
vim.keymap.set("n", "<leader>e", function()
    vim.cmd("Lexplore")
    vim.cmd("wincmd L")
    vim.cmd("vertical resize 20")
end)


vim.api.nvim_create_autocmd("FileType", {
	pattern = "netrw",
	callback = function()
		vim.keymap.set("n", "a", function()
			local name = vim.fn.input("New file: ")
			if name == "" then return end

			local dir = vim.fn.expand("%:p:h")
			vim.fn.system({ "touch", dir .. "/" .. name })

		end, { buffer = true })
	end,
})

local pinned_files = {
  vim.fn.expand("~/.config/nvim/init.lua"),
  vim.fn.expand("~/Documents/todo.md"),
}

local function startup_dashboard()
  if vim.fn.argc() ~= 0 then
    return
  end

  local pinned = {}
  local recent = {}
  local seen = {}

  local function add_file(list, path)
    path = vim.fn.fnamemodify(path, ":p")

    if vim.fn.filereadable(path) == 1 and not seen[path] then
      seen[path] = true
      list[#list + 1] = path
    end
  end

  -- Pinned files
  for _, path in ipairs(pinned_files) do
    add_file(pinned, path)
  end

  -- Recent files
  for _, path in ipairs(vim.v.oldfiles) do
    add_file(recent, path)
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_set_current_buf(buf)

  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].filetype = "markdown"

  -- Always show 10 files per page total.
  -- Pinned files consume some of those slots.
  local recent_per_page = 10 - #pinned

  local recent_page = 1

  local total_pages = math.max(
    1,
    math.ceil(#recent / recent_per_page)
  )

  local lines = {}
  local line_to_file = {}
  local number_to_file = {}

  local first_pinned_line
  local first_recent_line

  local function add_file_line(path, number)
    local filename = vim.fn.fnamemodify(path, ":t")
    local display_path = vim.fn.fnamemodify(path, ":~:.")

    lines[#lines + 1] = string.format(
      "%d) **%s** `%s`",
      number,
      filename,
      display_path
    )

    local line = #lines

    line_to_file[line] = path
    number_to_file[tostring(number)] = path
  end

  local function render()
    lines = {}
    line_to_file = {}
    number_to_file = {}
    first_pinned_line = nil
    first_recent_line = nil

    lines[#lines + 1] = "# Neovim"
    lines[#lines + 1] = ""

    -- =========================================
    -- Pinned
    -- =========================================

    lines[#lines + 1] = "## Pinned"
    lines[#lines + 1] = ""

    for index, path in ipairs(pinned) do
      if not first_pinned_line then
        first_pinned_line = #lines + 1
      end

      local number = index % 10 - 1

      add_file_line(path, number)
    end

    if #pinned == 0 then
      lines[#lines + 1] = "_No pinned files_"
    end

    lines[#lines + 1] = ""
    lines[#lines + 1] = "## Recently opened"
    lines[#lines + 1] = ""

    -- =========================================
    -- Recent
    -- =========================================

    if #recent == 0 then
      lines[#lines + 1] = "_No recent files_"
    else
      local start_index =
        ((recent_page - 1) * recent_per_page) + 1

      local end_index = math.min(
        start_index + recent_per_page - 1,
        #recent
      )

      for index = start_index, end_index do
        if not first_recent_line then
          first_recent_line = #lines + 1
        end

        -- Continue numbering after pinned files.
        local number = #pinned + (index - start_index)


        add_file_line(recent[index], number)
      end

      lines[#lines + 1] = ""
      lines[#lines + 1] = string.format(
        "_Page %d/%d — [ previous, ] next_",
        recent_page,
        total_pages
      )
    end

    -- =========================================
    -- Update buffer
    -- =========================================

    vim.bo[buf].modifiable = true

    vim.api.nvim_buf_set_lines(
      buf,
      0,
      -1,
      false,
      lines
    )

    vim.bo[buf].modifiable = false

    -- Put cursor on first file.
    local cursor_line =
      first_pinned_line
      or first_recent_line
      or 1

    vim.api.nvim_win_set_cursor(
      0,
      { cursor_line, 0 }
    )
  end

  local function open_file(path)
    if path then
      vim.cmd("edit " .. vim.fn.fnameescape(path))
    end
  end

  local opts = {
    buffer = buf,
    silent = true,
    noremap = true,
    nowait = true,
  }

  -- =========================================
  -- Number keys
  --
  -- These ignore the cursor position completely.
  -- =========================================

  for number = 0, 9 do
    vim.keymap.set("n", tostring(number), function()
      local path = number_to_file[tostring(number)]

      if path then
        open_file(path)
      end
    end, opts)
  end

  -- =========================================
  -- Open file under cursor
  -- =========================================

  vim.keymap.set("n", "<CR>", function()
    local line = vim.api.nvim_win_get_cursor(0)[1]
    local path = line_to_file[line]

    if path then
      open_file(path)
    end
  end, opts)

  -- =========================================
  -- Previous page
  -- =========================================

  vim.keymap.set("n", "[", function()
    if recent_page > 1 then
      recent_page = recent_page - 1
      render()
    end
  end, opts)

  -- =========================================
  -- Next page
  -- =========================================

  vim.keymap.set("n", "]", function()
    if recent_page < total_pages then
      recent_page = recent_page + 1
      render()
    end
  end, opts)

  render()
end

vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    vim.schedule(startup_dashboard)
  end,
})


local function autopair(open, close)
    -- Opening character: insert the pair unless the closing character is
    -- already under the cursor.
    vim.keymap.set("i", open, function()
        local col = vim.fn.col(".")
        local line = vim.fn.getline(".")
        local next_char = line:sub(col, col)

        return open .. close .. "<Left>"
    end, { expr = true, noremap = true })

    -- Closing character: move over it if it is already present.
    if open ~= close then
        vim.keymap.set("i", close, function()
            local col = vim.fn.col(".")
            local line = vim.fn.getline(".")
            local next_char = line:sub(col, col)

            if next_char == close then
                return "<Right>"
            end

            return close
        end, { expr = true, noremap = true })
    end
end


autopair("(", ")")
autopair("[", "]")
autopair("{", "}")
autopair('"', '"')
--autopair("'", "'")
--autopair("`", "`")

local function surround_visual(open, close, key)
    vim.keymap.set("x", key, 'c' .. open .. close .. '<Left><C-r>"', {
        noremap = true,
        silent = true,
    })
end

surround_visual("(", ")", "<leader>(")
surround_visual("[", "]", "<leader>[")
surround_visual("{", "}", "<leader>{")
surround_visual('"', '"', '<leader>"')
surround_visual("'", "'", "<leader>'")


-- Create undo directory if it doesn't exist
local undodir = vim.fn.expand("~/.vim/undodir")
if vim.fn.isdirectory(undodir) == 0 then
  vim.fn.mkdir(undodir, "p")
end

-- File handling
vim.opt.backup = false                             -- Don't create backup files
vim.opt.writebackup = false                        -- Don't create backup before writing
vim.opt.swapfile = false                           -- Don't create swap files
vim.opt.undofile = true                            -- Persistent undo
vim.opt.undodir = vim.fn.expand("~/.vim/undodir")  -- Undo directory
vim.opt.updatetime = 300                           -- Faster completion
vim.opt.timeoutlen = 500                           -- Key timeout duration
vim.opt.ttimeoutlen = 0                            -- Key code timeout
vim.opt.autoread = true                            -- Auto reload files changed outside vim
vim.opt.autowrite = false                          -- Don't auto save


vim.cmd([[
  autocmd! BufEnter * if &ft ==# 'help' | wincmd L | endif
]])

vim.opt.termguicolors = true

vim.opt.scrolloff = 8
vim.opt.signcolumn = "yes"

vim.opt.splitbelow = true
vim.opt.splitright = true

--folding
vim.opt.foldmethod = "manual" --manual
vim.opt.foldnestmax = 10
vim.opt.foldenable = false
vim.opt.foldlevel = 2

-- keybinds

--vim.keymap.set("n", "<leader>fe", vim.cmd.Ex)

vim.keymap.set("n", "<C-h>", ":noh <CR>")

vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

vim.keymap.set("n", "J", "mzJ`z")
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")


-- greatest remap ever: According to the primagen
vim.keymap.set("x", "<leader>p", [["_dP]])

-- next greatest remap ever : asbjornHaland (basically leader yank to yank into your system clipboard)
vim.keymap.set({"n", "v"}, "<leader>y", [["+y]])
vim.keymap.set("n", "<leader>Y", [["+Y]])

vim.keymap.set({"n", "v"}, "<leader>d", [["_d]])

-- replace
vim.keymap.set("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]],{desc = "replace string"})
vim.keymap.set("v", "<leader>s", "\"ly:%s/<C-r>l/<C-r>l/gI<Left><Left><Left>", {desc = "replace string"})
--vim.keymap.set("v", "<leader>s", [[:%s/<C-r>/<C-r>/gI<Left><Left><Left>]],{desc = "replace string"})

-- auto bash chmod
vim.keymap.set("n", "<leader>x", "<cmd>!chmod +x %<CR>", { silent = true }, {desc = "make bash script executable"})

-- handles splits
vim.keymap.set("n", "|", "<cmd>vsplit<cr>")
vim.keymap.set("n", "_", "<cmd>split<cr>")
vim.keymap.set("n", "<leader>hv", "<cmd>wincmd L<cr>")
vim.keymap.set("n", "<leader>vh", "<cmd>wincmd J<cr>")

-- Split resizing
vim.keymap.set("n", "<M-h>", "<cmd>vertical resize -2<cr>")
vim.keymap.set("n", "<M-l>", "<cmd>vertical resize +2<cr>")
vim.keymap.set("n", "<M-j>", "<cmd>resize -2<cr>")
vim.keymap.set("n", "<M-k>", "<cmd>resize +2<cr>")

-- write & quit shortcuts
vim.keymap.set("n", "<C-s>", "<cmd>w<cr>", {desc = "Save"})
vim.keymap.set("n", "<C-q>", "<cmd>q<cr>", {desc = "Quit"})
vim.keymap.set("n", "<leader>wq", "<cmd>x<cr>", {desc = "Save and Quit"})

-- man pages
vim.keymap.set("n", "mm", "<cmd>:Man<CR>")

-- Tabs
vim.keymap.set("n", "<M-n>", "<cmd>tabnew<CR>", { desc = "New tab" })
vim.keymap.set("n", "<M-c>", "<cmd>tabclose<CR>", { desc = "Close tab" })
vim.keymap.set("n", "<M-.>", "<cmd>tabnext<CR>", { desc = "Next tab" })
vim.keymap.set("n", "<M-,>", "<cmd>tabprevious<CR>", { desc = "Previous tab" })

vim.keymap.set("v", "<leader>b", "mZomAy<cmd>let ft = &filetype | split | enew | execute 'set filetype=' . ft<cr>p<cr>", {desc = "copy string to buffer"})
--vim.keymap.set("n", "<leader>r", "gg\"lyG<cmd>bd!<cr>`av`zx\"lP", {desc = "replace buffer string"})

vim.keymap.set("n", "<leader>r", function()
    local choice = vim.fn.confirm("Replace buffer string and close?", "&Yes\n&No", 2)
    if choice == 1 then
        -- This executes your original macro sequence
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("gg\"lyG<cmd>bd!<cr>`Av`Zx\"lP", true, false, true), "n", false)
    else
        print("Action cancelled")
    end
end, { desc = "replace buffer string with confirmation" })

vim.keymap.set("n", "<leader>c", ":nohlsearch<CR>", { desc = "Clear search highlights" })

-- uctags
vim.opt.tags = "./tags;,tags"

vim.keymap.set("n", "<leader>ct", "<cmd>!uctags -R .<CR>", {
    desc = "Regenerate tags",
})


-- status line
vim.opt.laststatus = 3
vim.opt.showmode = false
vim.opt.cmdheight = 1

function umode()
  local modes = {
    n = "NORMAL",
    i = "INSERT",
    v = "VISUAL",
    V = "V-LINE",
    ["\22"] = "V-BLOCK",
    c = "COMMAND",
    R = "REPLACE",
    t = "TERMINAL",
  }

  return modes[vim.fn.mode()] or vim.fn.mode()
end

-- Filename
function status_filename()
  if vim.bo.modified then
    return "%#StatusFilenameModified#*%t%*"
  else
    return "%#StatusFilename#%t%*"
  end
end

-- Statusline colors
vim.api.nvim_set_hl(0, "StatusFilename", {
  --fg = "#FFFFFF",
})

vim.api.nvim_set_hl(0, "StatusFilenameModified", {
  bg = "#F63333",
  --bg = "NONE",
  --bold = true,
  italic = true,
})

vim.opt.statusline = table.concat({
  " ",
  "%#StatusMode#",
  "%{%v:lua.umode()%}",
  "%#StatusLine#",
  " | ",
  "%#StatusFiletype#",
  "%{&filetype}",
  "%#StatusLine#",
  " | ",

  -- Filename
  "%{%v:lua.status_filename()%}",

  "%=",

  "%#StatusPosition#",
  "%l:%c",
  "%#StatusLine#",
  " | ",
  "%#StatusPercent#",
  "%p%%",
  " ",
})

vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
  end,
})


-- microscope for some reson anything after this shit doesn't work


local M = {}

local function run_fzf(preview_cmd, is_grep)
  local width = math.floor(vim.o.columns * 0.85)
  local height = math.floor(vim.o.lines * 0.8)
  local row = math.floor((vim.o.lines - height) / 2)
  local col = math.floor((vim.o.columns - width) / 2)

  local tmpfile = vim.fn.tempname()

  local buf = vim.api.nvim_create_buf(false, true)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    style = 'minimal',
    width = width,
    height = height,
    row = row,
    col = col,
    border = 'rounded',
  })

  local fzf_command
  if is_grep then
    fzf_command = string.format(
      "fzf --cycle --ansi --disabled --delimiter ':' " ..
      "--bind \"start:reload:rg --column --line-number --hidden --no-heading --color=always --smart-case ''\" " ..
      "--bind \"change:reload:rg --column --line-number --hidden --no-heading --color=always --smart-case {q} || true\" " ..
      "--preview '%s' --preview-window 'right,60%%,border-left,+{2}+3/3' " ..
      "--bind \"enter:execute(echo {} > %s)+abort\"",
      preview_cmd, tmpfile
    )
  else
    fzf_command = string.format(
      "fzf --cycle --ansi --delimiter ':' --preview '%s' --preview-window 'right,60%%,border-left' " ..
      "--bind \"enter:execute(echo {} > %s)+abort\"",
      preview_cmd, tmpfile
    )
  end

  vim.fn.termopen(fzf_command, {
    on_exit = function()
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_close(win, true)
      end

      if vim.fn.filereadable(tmpfile) == 1 then
        local lines = vim.fn.readfile(tmpfile)
        vim.fn.delete(tmpfile)

        if #lines > 0 and lines[1] ~= "" then
          local selection = lines[1]
          if is_grep then
            local file, lnum = selection:match("^([^:]+):(%d+):")
            if file and lnum then
              vim.cmd(string.format("edit +%s %s", lnum, vim.fn.fnameescape(file)))
            end
          else
            local file = selection:match("^[^\n]+")
            if file then
              vim.cmd(string.format("edit %s", vim.fn.fnameescape(file)))
            end
          end
        end
      end
    end,
  })

  vim.cmd('startinsert')
end

vim.api.nvim_create_user_command('MiniGrep', function()
   run_fzf(
		[[bat --color=always --style=numbers -n {1} --highlight-line {2} ]],
	   true
   )
end, {})

vim.api.nvim_create_user_command('MiniFiles', function()
  run_fzf([[bat --color=always -n {}]], false)
end, {})

vim.keymap.set('n', '<leader>ff', ':MiniFiles<CR>', { silent = true })
vim.keymap.set('n', '<leader>fg', ':MiniGrep<CR>', { silent = true })

return M
