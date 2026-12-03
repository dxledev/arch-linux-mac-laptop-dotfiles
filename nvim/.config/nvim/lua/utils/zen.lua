-- Zen mode: toggles syntax highlighting off. All code text is drawn in a
-- single colour (the theme's plain-variable colour) instead of the theme's colours.
local M = {}

M.active = false
M.dim_was_enabled = false

local group = vim.api.nvim_create_augroup("ZenMode", { clear = true })

local syntax_groups = {
  "Comment", "Constant", "String", "Character", "Number", "Boolean", "Float",
  "Identifier", "Function", "Statement", "Conditional", "Repeat", "Label",
  "Operator", "Keyword", "Exception", "PreProc", "Include", "Define", "Macro",
  "PreCondit", "Type", "StorageClass", "Structure", "Typedef", "Special",
  "SpecialChar", "Tag", "Delimiter", "SpecialComment", "Debug", "Underlined",
  "Todo", "Title", "Directory",
}

-- Text colour: whatever plain variables (e.g. `position`) use in the theme.
local function text_color()
  for _, name in ipairs({ "@variable.parameter", "@variable", "Normal" }) do
    local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
    if hl.fg or hl.ctermfg then
      return { fg = hl.fg, ctermfg = hl.ctermfg }
    end
  end
  return { fg = "NONE", ctermfg = "NONE" }
end

local saved = {}

local function restore()
  for name, hl in pairs(saved) do
    vim.api.nvim_set_hl(0, name, hl)
  end
  saved = {}
end

local function paint()
  restore()
  local color = text_color()
  local groups = vim.list_extend({}, syntax_groups)
  for _, name in ipairs(vim.fn.getcompletion("", "highlight")) do
    if name:sub(1, 1) == "@" or name:match("^Treesitter") or name:match("^LspReference") then
      groups[#groups + 1] = name
    end
  end
  for _, name in ipairs(groups) do
    saved[name] = vim.api.nvim_get_hl(0, { name = name, link = true })
    vim.api.nvim_set_hl(0, name, color)
  end
end

local function stop_buffer(buf)
  if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buftype == "" then
    pcall(vim.treesitter.stop, buf)
    vim.b[buf].zen_syntax = vim.bo[buf].syntax ~= "" and vim.bo[buf].syntax or vim.b[buf].zen_syntax
    vim.bo[buf].syntax = "off"
  end
end

function M.enable()
  M.active = true
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    stop_buffer(buf)
  end
  pcall(vim.lsp.semantic_tokens.enable, false)
  -- Snacks dim (also used by Snacks zen) fades everything outside the cursor scope.
  local ok, dim = pcall(function()
    return _G.Snacks and Snacks.dim
  end)
  if ok and dim and dim.enabled then
    M.dim_was_enabled = true
    dim.disable()
  end
  paint()

  vim.api.nvim_clear_autocmds({ group = group })
  vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
    group = group,
    callback = function(ev)
      vim.schedule(function()
        stop_buffer(ev.buf)
      end)
    end,
  })
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = function()
      vim.schedule(paint)
    end,
  })
end

function M.disable()
  M.active = false
  vim.api.nvim_clear_autocmds({ group = group })
  pcall(vim.lsp.semantic_tokens.enable, true)
  restore()
  if M.dim_was_enabled then
    M.dim_was_enabled = false
    pcall(function()
      Snacks.dim.enable()
    end)
  end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buftype == "" then
      local ft = vim.bo[buf].filetype
      if ft ~= "" then
        local lang = vim.treesitter.language.get_lang(ft)
        if not (lang and pcall(vim.treesitter.start, buf, lang)) then
          vim.bo[buf].syntax = ft
        end
      end
    end
  end
end

-- Called by the theme loader after a theme (re)applies.
function M.reapply()
  if M.active then
    paint()
  end
end

function M.toggle()
  if M.active then
    M.disable()
  else
    M.enable()
  end
  vim.notify("Zen mode " .. (M.active and "on" or "off"), vim.log.levels.INFO, { title = "Zen" })
end

return M
