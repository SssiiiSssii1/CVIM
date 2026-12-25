-- Terminal keymaps.
local map = vim.keymap.set
local util = require("config.keymaps.util")

map("t", "<M-w>", function()
  vim.cmd.stopinsert()
  vim.cmd.close()
end, { desc = "Close terminal window" })

map({ "n", "t" }, "<C-/>", function()
  util.terminal(util.project_root())
end, { desc = "Toggle terminal at project root" })
map({ "n", "t" }, "<C-_>", function()
  util.terminal(util.project_root())
end, { desc = "Toggle terminal at project root (alternate key)" })

-- Interrupt the running job, then clear the terminal once the shell prompt is
-- back. /proc/<pid>/stat gives the shell's and terminal's process groups.
local clear_timers = {}

local shells = {
  bash = true, zsh = true, fish = true, sh = true, dash = true, ksh = true,
  mksh = true, csh = true, tcsh = true, nu = true, elvish = true,
}

local function terminal_info(pid)
  local file = io.open(("/proc/%d/stat"):format(pid), "r")
  if not file then
    return
  end
  local stat = file:read("*l")
  file:close()
  if not stat then
    return
  end
  local comm = stat:match("^%d+ %((.*)%)")
  -- Strip pid and comm; remaining field 3 is pgrp (stat field 5) and field 6
  -- is tpgid (stat field 8).
  local fields = vim.split(stat:match("^.*%)%s+(.*)$") or "", "%s+")
  return comm, tonumber(fields[3]), tonumber(fields[6])
end

local function clear_terminal(chan)
  -- Ctrl+L redraws the prompt and clears the screen in bash/zsh/fish.
  vim.fn.chansend(chan, "\x0c")
end

map("t", "<C-c>", function()
  local buf = vim.api.nvim_get_current_buf()
  local chan = vim.bo[buf].channel
  if not chan or chan == 0 then
    return
  end

  -- Cancel any previous clear timer for this buffer.
  local previous = clear_timers[buf]
  if previous then
    previous:stop()
    previous:close()
    clear_timers[buf] = nil
  end

  local pid = vim.fn.jobpid(chan)
  local comm, shell_group, foreground_group
  if pid and pid > 0 then
    comm, shell_group, foreground_group = terminal_info(pid)
  end

  if not shell_group or not foreground_group then
    -- Unknown process state: interrupt only, never clear early.
    vim.fn.chansend(chan, "\x03")
    return
  end

  -- A shell at its prompt owns the foreground group; anything else is a job.
  local is_shell = shells[comm] == true
  local at_prompt = is_shell and (foreground_group <= 0 or foreground_group == shell_group)
  if at_prompt then
    clear_terminal(chan)
    return
  end

  vim.fn.chansend(chan, "\x03")

  local timer = vim.uv.new_timer()
  if not timer then
    return
  end
  local deadline = vim.uv.now() + 3000
  clear_timers[buf] = timer
  timer:start(25, 25, vim.schedule_wrap(function()
    local alive = vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].channel == chan
    local ready

    if alive then
      if is_shell then
        -- Wait for the shell to regain the foreground group after the job exits.
        local current_pid = vim.fn.jobpid(chan)
        local current_group
        if current_pid and current_pid > 0 then
          _, _, current_group = terminal_info(current_pid)
        end
        ready = current_group and (current_group <= 0 or current_group == shell_group)
      else
        -- Non-shell jobs have no prompt; wait for the job to exit.
        ready = vim.fn.jobwait({ chan }, 0)[1] ~= -1
      end
    end

    if not alive or ready or vim.uv.now() >= deadline then
      timer:stop()
      timer:close()
      clear_timers[buf] = nil
      -- Only clear when a shell is still alive to redraw its prompt.
      if ready and is_shell then
        clear_terminal(chan)
      end
    end
  end))
end, { desc = "Interrupt foreground job, then clear terminal" })
