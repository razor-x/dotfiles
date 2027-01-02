local M = {}

function M.setup(pi)
  local in_kitty = vim.env.KITTY_WINDOW_ID and vim.env.KITTY_LISTEN_ON
  if not in_kitty or vim.fn.executable("kitten") == 0 then
    return
  end

  local send_raw = pi.send_raw
  local list_sessions = pi.list_sessions
  pi.list_sessions = function()
    local matches = M.matches(pi)
    M.with_matches(pi, matches, list_sessions)
  end
  pi.send_raw = function(message, callback)
    local matches = M.matches(pi)
    if #matches < 2 then
      return M.with_matches(pi, matches, send_raw, message, callback)
    end
    vim.ui.select(matches, {
      prompt = "Pi sessions in this Kitty tab:",
      format_item = function(session)
        return ("%s [pid %d]"):format(session.cwd, session.pid)
      end,
    }, function(session)
      if session then
        pi.config.socket_path = session.socket
        send_raw(message, callback)
      end
    end)
  end
end

function M.matches(pi)
  if pi.config.socket_path then
    return {}
  end
  local ok, foreground = pcall(M.foreground_pids)
  if not ok or not next(foreground) then
    return {}
  end

  local cwd = vim.uv.cwd()
  local tab, same_cwd = {}, {}
  local paths = vim.fn.glob("/tmp/pi-nvim-sockets/*.sock.info", false, true)
  for _, path in ipairs(paths) do
    local valid, session = pcall(M.tab_session, path, foreground)
    if valid and session then
      table.insert(tab, session)
      if session.cwd == cwd then
        table.insert(same_cwd, session)
      end
    end
  end
  return #same_cwd > 0 and same_cwd or tab
end

function M.with_matches(pi, matches, action, ...)
  if #matches == 0 then
    return action(...)
  end
  local get_socket_path = pi.get_socket_path
  pi.get_socket_path = function()
    if #matches == 1 then
      return matches[1].socket
    end
  end
  local ok, err = pcall(action, ...)
  pi.get_socket_path = get_socket_path
  if not ok then
    error(err)
  end
end

function M.foreground_pids()
  local tab_match = "window_id:" .. vim.env.KITTY_WINDOW_ID
  local command = { "kitten", "@", "ls", "--match-tab", tab_match }
  local result = vim.system(command, { text = true }):wait(500)
  if result.code ~= 0 then
    return {}
  end
  local tab = vim.json.decode(result.stdout)[1].tabs[1]
  local pids = {}
  for _, window in ipairs(tab.windows) do
    for _, process in ipairs(window.foreground_processes or {}) do
      pids[process.pid] = true
    end
  end
  return pids
end

function M.tab_session(path, foreground)
  local socket = vim.fn.fnamemodify(path, ":r")
  local stat = vim.uv.fs_stat(socket)
  if not stat or stat.type ~= "socket" then
    return
  end
  local session = vim.json.decode(vim.fn.readfile(path, "", 1)[1])
  if type(session.pid) ~= "number" or type(session.cwd) ~= "string" then
    return
  end
  local pid = session.pid
  while pid and pid > 1 do
    if foreground[pid] then
      session.socket = socket
      return session
    end
    pid = M.parent_pid(pid)
  end
end

function M.parent_pid(pid)
  local status = vim.fn.readfile(("/proc/%d/status"):format(pid))
  return tonumber(table.concat(status, "\n"):match("\nPPid:%s+(%d+)"))
end

return M
