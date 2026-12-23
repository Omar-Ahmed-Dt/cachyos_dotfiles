local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jj", "<ESC>")
map("i", "<C-b>", "<ESC>^i", { desc = "move beginning of line" })
map("i", "<C-e>", "<End>", { desc = "move end of line" })
map("i", "<C-h>", "<Left>", { desc = "move left" })
map("i", "<C-l>", "<Right>", { desc = "move right" })
map("i", "<C-j>", "<Down>", { desc = "move down" })
map("i", "<C-k>", "<Up>", { desc = "move up" })

map("n", "<C-h>", "<C-w>h", { desc = "switch window left" })
map("n", "<C-l>", "<C-w>l", { desc = "switch window right" })
map("n", "<C-j>", "<C-w>j", { desc = "switch window down" })
map("n", "<C-k>", "<C-w>k", { desc = "switch window up" })

map("n", "<Esc>", "<cmd>noh<CR>", { desc = "general clear highlights" })

map("n", "<C-s>", "<cmd>w<CR>", { desc = "general save file" })
-- map("n", "<C-i>", "<cmd>w<CR>", { desc = "general save file" })
map("n", "<C-c>", "<cmd>%y+<CR>", { desc = "general copy whole file" })

-- map("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "toggle file tree" })
--
-- map("n", "<leader>w", function()
--   local api = require("nvim-tree.api")
--   api.tree.open({
--     path = vim.fn.expand("%:p:h"),
--   })
-- end, { desc = "open nvimtree in current file dir" })

map("n", "<leader>e", "<cmd>Yazi<cr>", { desc = "open yazi at current file" })

--

-- map("n", "<leader>w", "<cmd>NvimTreeToggle<CR>", { desc = "nvimtree toggle window" })


-- map("n", "<leader>n", "<cmd>set nu!<CR>", { desc = "toggle line number" })
-- map("n", "<leader>rn", "<cmd>set rnu!<CR>", { desc = "toggle relative number" })
-- map("n", "<leader>ch", "<cmd>NvCheatsheet<CR>", { desc = "toggle nvcheatsheet" })

-- map({ "n", "x" }, "<leader>fm", function()
--   require("conform").format { lsp_fallback = true }
-- end, { desc = "general format file" })

-- global lsp mappings
-- map("n", "<leader>ds", vim.diagnostic.setloclist, { desc = "LSP diagnostic loclist" })
--
-- map("n", "<leader>b", "<cmd>enew<CR>", { desc = "buffer new" })
--
-- map("n", "<leader>b", function()
--   local dir = vim.fn.expand("%:p:h")
--   vim.cmd("cd " .. dir)
--   vim.cmd("enew")
-- end, { desc = "new buffer in current file dir" })

-- <leader>n: create a new file. Prompts for a name, pre-filled with the
-- current file's directory, then opens it (saved to disk on :w)
map("n", "<leader>n", function()
  local dir = vim.fn.expand("%:p:h")
  vim.ui.input({ prompt = "New file name: ", default = dir .. "/" }, function(input)
    if input then
      vim.cmd("edit " .. input)
    end
  end)
end, { desc = "new file in current file dir" })

map("n", "<tab>", function()
  require("nvchad.tabufline").next()
end, { desc = "buffer goto next" })

map("n", "<S-tab>", function()
  require("nvchad.tabufline").prev()
end, { desc = "buffer goto prev" })

map("n", "<leader>x", function()
  require("nvchad.tabufline").close_buffer()
end, { desc = "buffer close" })

-- Comment
map("n", "<leader>/", "gcc", { desc = "toggle comment", remap = true })
map("v", "<leader>/", "gc", { desc = "toggle comment", remap = true })

-- dash
map("n", "<leader>d", "<cmd>Nvdash<CR>", { desc = "open dash" })

-- telescope
map("n", "<leader>fb", "<cmd>Telescope buffers<CR>", { desc = "telescope find buffers" })
map("n", "<leader>fo", "<cmd>Telescope oldfiles<CR>", { desc = "telescope find oldfiles" })
map("n", "<leader>fz", "<cmd>Telescope current_buffer_fuzzy_find<CR>", { desc = "telescope find in current buffer" })

map("n", "<leader>t", function()
  require("nvchad.themes").open()
end, { desc = "telescope nvchad themes" })

-- <leader>ff: Telescope find files, searching from the current file's
-- directory (falls back to the working directory if the buffer has no file)
map("n", "<leader>ff", function()
  local dir = vim.fn.expand("%:p:h")
  if dir == "" or vim.fn.isdirectory(dir) == 0 then
    dir = vim.fn.getcwd()
  end
  require("telescope.builtin").find_files { cwd = dir }
end, { desc = "telescope find files in current file dir" })

-- terminal
-- escape terminal mode with the native <C-\><C-n> (no custom mapping needed)

-- <C-i> shares the same keycode as <Tab>, which normally goes to next buffer;
-- disable it in terminal buffers so it doesn't swap the terminal out for a file
vim.api.nvim_create_autocmd("TermOpen", {
  callback = function(args)
    map("n", "<C-i>", "<Nop>", { buffer = args.buf, desc = "disable buffer-next in terminal" })
  end,
})

-- new terminals
-- map("n", "<leader>h", function()
--   require("nvchad.term").new { pos = "sp" }
-- end, { desc = "terminal new horizontal term" })
--
-- map("n", "<leader>v", function()
--   require("nvchad.term").new { pos = "vsp" }
-- end, { desc = "terminal new vertical term" })

-- toggleable
map({ "n", "t" }, "<A-v>", function()
  require("nvchad.term").toggle { pos = "vsp", id = "vtoggleTerm" }
end, { desc = "terminal toggleable vertical term" })

-- map({ "n", "t" }, "<A-h>", function()
--   require("nvchad.term").toggle { pos = "sp", id = "htoggleTerm" }
-- end, { desc = "terminal toggleable horizontal term" })
--
-- from a file: change dir to file's dir, then toggle term
map("n", "<C-\\>", function()
  local dir = vim.fn.expand("%:p:h")
  if dir ~= "" and vim.fn.isdirectory(dir) == 1 then
    vim.cmd("lcd " .. vim.fn.fnameescape(dir))
  end
  require("nvchad.term").toggle { pos = "sp", id = "htoggleTerm" }
end, { desc = "terminal toggleable horizontal term" })

-- from the terminal: just toggle, no lcd (avoids the error)
map("t", "<C-\\>", function()
  require("nvchad.term").toggle { pos = "sp", id = "htoggleTerm" }
end, { desc = "terminal toggleable horizontal term" })

-- <S-Esc>: escape terminal-mode to normal mode without closing the terminal
-- (separate from <C-\> above, which is bound to toggling the terminal closed)
map("t", "<S-Esc>", "<C-\\><C-n>", { desc = "terminal escape to normal mode" })

--  
map({ "n", "t" }, "<A-f>", function()
  require("nvchad.term").toggle { pos = "float", id = "floatTerm" }
end, { desc = "terminal toggle floating term" })

map("n", "<tab>", function()
  require("nvchad.tabufline").next()
end, { desc = "buffer goto next" })

map("n", "<S-tab>", function()
  require("nvchad.tabufline").prev()
end, { desc = "buffer goto prev" })

map("n", "<leader>x", function()
  require("nvchad.tabufline").close_buffer()
end, { desc = "buffer close" })



-- whichkey
-- map("n", "<leader>wK", "<cmd>WhichKey <CR>", { desc = "whichkey all keymaps" })
--
-- map("n", "<leader>wk", function()
--   vim.cmd("WhichKey " .. vim.fn.input "WhichKey: ")
-- end, { desc = "whichkey query lookup" })

-- map("n", "<leader>ff", function()
--   require("fzf-lua").files()
-- end, { desc = "Find files (fzf)" })
--
-- map("n", "<leader>fg", function()
--   require("fzf-lua").live_grep()
-- end, { desc = "Live grep (fzf)" })
