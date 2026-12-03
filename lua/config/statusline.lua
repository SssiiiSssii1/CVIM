local M = {}

local augroup = vim.api.nvim_create_augroup("cvim_statusline", { clear = true })

local function hi(name, opts)
  opts.link = ""
  vim.api.nvim_set_hl(0, name, opts)
end

function M.apply_highlights()
  local p = require("config.palette").get()
  if not p then
    hi("StatusLine", { bg = "NONE" })
    hi("StatusLineNC", { bg = "NONE" })
    hi("CvimStatusLineFile", { bg = "NONE" })
    hi("CvimStatusLineMeta", { bg = "NONE" })
    hi("CvimStatusLineClock", { bold = true })
    return
  end

  -- Keep the bar minimal and transparent. The clock is rendered as standalone
  -- text on the far right (no background block) with a subtle accent color.
  hi("StatusLine", { fg = p.fg, bg = "NONE" })
  hi("StatusLineNC", { fg = p.grey, bg = "NONE" })
  hi("CvimStatusLineFile", { fg = p.fg, bg = "NONE" })
  hi("CvimStatusLineMeta", { fg = p.grey, bg = "NONE" })
  hi("CvimStatusLineClock", { fg = p.cyan, bg = "NONE", bold = true })
end

local function filetype_label()
  local ft = vim.bo.filetype
  if ft == "" then
    return ""
  end
  return ft
end

function M.clock()
  -- os.date uses the system's local timezone.
  return "󰥔 " .. os.date("%I:%M %p")
end

function M.render()
  local ft = filetype_label()
  local parts = {
    "%#CvimStatusLineFile#",
    " %f",
    "%m",
    "%=",
    "%#CvimStatusLineMeta#",
  }

  if ft ~= "" then
    parts[#parts + 1] = ft .. "  "
  end

  parts[#parts + 1] = "%l:%c  %p%%  "
  parts[#parts + 1] = "%#CvimStatusLineClock#"
  parts[#parts + 1] = "%{%v:lua.require'config.statusline'.clock()%}"
  parts[#parts + 1] = "%#StatusLine#"

  return table.concat(parts)
end

local function apply()
  vim.o.laststatus = 3
  vim.o.statusline = "%!v:lua.require'config.statusline'.render()"
end

function M.setup()
  apply()
  M.apply_highlights()

  vim.api.nvim_create_autocmd("ColorScheme", {
    group = augroup,
    callback = M.apply_highlights,
  })

  -- Keep the statusline (and clock) visible even on special UIs like the
  -- Snacks dashboard, which may override statusline options.
  vim.api.nvim_create_autocmd({ "VimEnter", "BufWinEnter", "FileType", "WinEnter" }, {
    group = augroup,
    callback = apply,
  })

  local timer = vim.uv.new_timer()
  if timer then
    timer:start(60000, 60000, vim.schedule_wrap(function()
      if vim.api.nvim_get_mode().mode ~= "c" then
        vim.cmd("redrawstatus")
      end
    end))

    vim.api.nvim_create_autocmd("VimLeavePre", {
      group = augroup,
      callback = function()
        if timer and not timer:is_closing() then
          timer:stop()
          timer:close()
        end
      end,
    })
  end
end

return M
