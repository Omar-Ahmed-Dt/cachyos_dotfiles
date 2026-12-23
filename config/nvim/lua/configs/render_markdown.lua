-- ~/.config/nvim/lua/configs/render_markdown.lua
-- Colors are pulled from the active base46 theme, so switching themes in
-- chadrc (or via :Telescope themes) re-skins markdown automatically.
local M = {}

local function palette()
  local ok, base46 = pcall(require, "base46")
  local c = ok and base46.get_theme_tb "base_30" or {}
  local mix = require("base46.colors").mix

  -- fallback = everforest soft
  local p = {
    bg = c.black or "#333C43",
    bg_dim = c.darker_black or "#293136",
    bg1 = c.one_bg or "#3A464C",
    bg2 = c.one_bg2 or "#434F55",
    bg3 = c.one_bg3 or "#4D5960",
    grey = c.grey_fg2 or c.grey_fg or "#859289",
    lgrey = c.light_grey or "#9DA9A0",
    fg = c.white or "#D3C6AA",
    red = c.red or "#E67E80",
    orange = c.orange or "#E69875",
    yellow = c.yellow or "#DBBC7F",
    green = c.vibrant_green or c.green or "#A7C080",
    aqua = c.teal or c.cyan or "#83C092",
    blue = c.blue or "#7FBBB3",
    purple = c.purple or "#D699B6",
  }

  -- tinted heading bands: accent blended into the background
  for _, name in ipairs { "red", "orange", "yellow", "green", "blue", "purple", "aqua" } do
    p[name .. "_bg"] = mix(p[name], p.bg, 82)
  end

  return p
end

local function set_highlights()
  local c = palette()
  local hl = vim.api.nvim_set_hl

  -- Headings: H1 red -> H6 purple, each with a tinted full-width band
  local heads = { "red", "orange", "yellow", "green", "blue", "purple" }
  for i, name in ipairs(heads) do
    hl(0, "RenderMarkdownH" .. i, { fg = c[name], bold = true })
    hl(0, "RenderMarkdownH" .. i .. "Bg", { fg = c[name], bg = c[name .. "_bg"], bold = true })
  end
  -- raw heading text (visible in insert mode / under cursor)
  for i, name in ipairs(heads) do
    hl(0, "@markup.heading." .. i .. ".markdown", { fg = c[name], bold = true })
  end

  -- Code
  hl(0, "RenderMarkdownCode", { bg = c.bg2 })
  -- top bar holding the language label (e.g. " bash"), a shade lighter than the body
  -- fg here colors the label text, so it must contrast with bg
  hl(0, "RenderMarkdownCodeBorder", { fg = c.yellow, bg = c.bg3, bold = true })
  hl(0, "RenderMarkdownCodeInline", { fg = c.orange, bg = c.bg2 })
  hl(0, "RenderMarkdownCodeInfo", { fg = c.yellow, bg = c.bg3, bold = true })
  hl(0, "RenderMarkdownCodeFallback", { fg = c.grey })

  -- Lists / checkboxes
  hl(0, "RenderMarkdownBullet", { fg = c.aqua })
  hl(0, "RenderMarkdownUnchecked", { fg = c.grey })
  hl(0, "RenderMarkdownChecked", { fg = c.green })
  hl(0, "RenderMarkdownTodo", { fg = c.yellow })
  hl(0, "RenderMarkdownCancelled", { fg = c.red })
  hl(0, "RenderMarkdownImportant", { fg = c.orange })

  -- Quotes (cycle per nesting level)
  local quotes = { "aqua", "blue", "purple", "green", "yellow", "orange" }
  for i, name in ipairs(quotes) do
    hl(0, "RenderMarkdownQuote" .. i, { fg = c[name] })
  end
  hl(0, "RenderMarkdownQuote", { fg = c.aqua })

  -- Links
  hl(0, "RenderMarkdownLink", { fg = c.blue, underline = true })
  hl(0, "RenderMarkdownLinkTitle", { fg = c.blue })
  hl(0, "RenderMarkdownWikiLink", { fg = c.purple, underline = true })

  -- Tables
  hl(0, "RenderMarkdownTableHead", { fg = c.yellow, bold = true })
  hl(0, "RenderMarkdownTableRow", { fg = c.bg3 })
  hl(0, "RenderMarkdownTableFill", { fg = c.bg3 })

  -- Callouts
  hl(0, "RenderMarkdownInfo", { fg = c.blue })
  hl(0, "RenderMarkdownSuccess", { fg = c.green })
  hl(0, "RenderMarkdownHint", { fg = c.aqua })
  hl(0, "RenderMarkdownWarn", { fg = c.yellow })
  hl(0, "RenderMarkdownError", { fg = c.red })

  -- Misc
  hl(0, "RenderMarkdownDash", { fg = c.bg3 })
  hl(0, "RenderMarkdownSign", { fg = c.bg3 })
  hl(0, "RenderMarkdownMath", { fg = c.purple })
  hl(0, "RenderMarkdownInlineHighlight", { fg = c.bg, bg = c.yellow })
  hl(0, "RenderMarkdownIndent", { fg = c.bg2 })
  hl(0, "RenderMarkdownHtmlComment", { fg = c.grey, italic = true })

  -- Emphasis
  hl(0, "@markup.strong", { fg = c.orange, bold = true })
  hl(0, "@markup.italic", { fg = c.purple, italic = true })
  hl(0, "@markup.strikethrough", { fg = c.grey, strikethrough = true })

  -- Comments inside code blocks (theme grey vanishes on the block bg)
  hl(0, "RenderMarkdownCodeComment", { fg = c.lgrey, italic = true })
end

M.setup = function()
  set_highlights()

  require("render-markdown").setup {
    enabled = true,
    render_modes = { "n", "c", "t" },
    -- show raw markdown only on the cursor line, rendered everywhere else
    anti_conceal = {
      enabled = true,
      above = 0,
      below = 0,
    },

    heading = {
      sign = false,
      icons = { "󰼏 ", "󰎨 ", "󰼑 ", "󰎲 ", "󰼓 ", "󰎴 " },
      position = "inline",
      width = "full",
      left_pad = 1,
      right_pad = 2,
      border = true,
      border_virtual = true,
      above = "▄",
      below = "▀",
    },

    paragraph = { left_margin = 0 },

    code = {
      sign = false,
      style = "full",
      width = "block",
      min_width = 60,
      left_pad = 2,
      right_pad = 4,
      position = "left",
      language_icon = true,
      language_name = true,
      border = "thick",
      inline_pad = 1,
    },

    dash = {
      icon = "─",
      width = "full",
    },

    bullet = {
      icons = { "●", "○", "◆", "◇" },
      right_pad = 1,
    },

    checkbox = {
      right_pad = 1,
      unchecked = { icon = "󰄱 ", highlight = "RenderMarkdownUnchecked" },
      checked = { icon = "󰄵 ", highlight = "RenderMarkdownChecked", scope_highlight = "@markup.strikethrough" },
      custom = {
        todo = { raw = "[-]", rendered = "󰥔 ", highlight = "RenderMarkdownTodo" },
        cancelled = { raw = "[~]", rendered = "󰜺 ", highlight = "RenderMarkdownCancelled", scope_highlight = "@markup.strikethrough" },
        important = { raw = "[!]", rendered = "󰀦 ", highlight = "RenderMarkdownImportant" },
      },
    },

    quote = {
      icon = "▋",
      repeat_linebreak = true,
    },

    pipe_table = {
      preset = "round",
      cell = "padded",
      alignment_indicator = "┅",
    },

    link = {
      image = "󰥶 ",
      email = "󰀓 ",
      hyperlink = "󰌹 ",
      custom = {
        github = { pattern = "github%.com", icon = " " },
        gitlab = { pattern = "gitlab%.com", icon = " " },
        youtube = { pattern = "youtube%.com", icon = " " },
        stackoverflow = { pattern = "stackoverflow%.com", icon = " " },
        wiki = { pattern = "wikipedia%.org", icon = "󰖬 " },
      },
    },

    sign = { enabled = false },

    -- needs utftex/latex2text; enable if you install one
    latex = { enabled = false },

    indent = {
      enabled = false,
    },

    html = {
      comment = { conceal = false },
    },

    win_options = {
      conceallevel = { default = vim.o.conceallevel, rendered = 3 },
      concealcursor = { default = vim.o.concealcursor, rendered = "" },
    },
  }

  local group = vim.api.nvim_create_augroup("RenderMarkdownRice", { clear = true })

  -- Re-skin whenever the theme changes (base46 reload / :colorscheme)
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = vim.schedule_wrap(set_highlights),
  })

  -- Brighter comments only in markdown windows; real source files keep theme comments
  local function brighten_comments()
    vim.opt_local.winhighlight:append {
      ["@comment"] = "RenderMarkdownCodeComment",
      Comment = "RenderMarkdownCodeComment",
    }
  end
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "markdown",
    callback = brighten_comments,
  })
  -- plugin is lazy-loaded on ft=markdown, so the first buffer already fired FileType
  if vim.bo.filetype == "markdown" then
    brighten_comments()
  end
end

return M
