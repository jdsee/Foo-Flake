-- Sessionizer (home/cli/tmux/tmux-sessionizer.sh) ---------------------------------
-- Pick a running session or a project, then a worktree if it's a bare repo, and
-- switch to its session, creating it in that directory first.

-- Where to look for projects. depth 1 lists path/*, 2 lists path/*/*, 0 is
-- path itself. Paths that don't exist on this machine are skipped.
local project_roots = {
  { path = "~/projects", depth = 2 },
}

-- GitHub accounts offered when cloning. Any other can be typed in.
local github_accounts = { "jdsee", "linked-planet" }

local home = os.getenv("HOME")

-- Rex.app starts the server with the bare system PATH, so add the Nix profiles
-- for gh and friends.
local exec_path = table.concat({
  home .. "/.nix-profile/bin",
  "/etc/profiles/per-user/" .. os.getenv("USER") .. "/bin",
  "/run/current-system/sw/bin",
  "/nix/var/nix/profiles/default/bin",
  os.getenv("PATH") or "/usr/bin:/bin",
}, ":")

local function exec(argv, opts)
  opts = opts or {}
  opts.env = { PATH = exec_path }
  return rex.exec(argv, opts)
end

local function lines(s)
  local out = {}
  for line in s:gmatch("[^\n]+") do out[#out + 1] = line end
  return out
end

local function git(dir, ...)
  local r = exec({ "git", "--git-dir=" .. dir .. "/.git", ... })
  return r and r.ok and r.stdout or nil
end

-- The last two path parts, so personal/api and work/api, or a bare repo's
-- repo-a/main and repo-b/main, get sessions of their own.
local function session_name(dir)
  local name = dir:match("([^/]+/[^/]+)/*$") or dir:match("([^/]+)/*$")
  return (name:gsub("%.", "_"))
end

local function find_dirs(path, depth)
  local r = exec({ "find", path, "-mindepth", tostring(depth), "-maxdepth", tostring(depth), "-type", "d" })
  return r and lines(r.stdout) or {}
end

local function pick_target()
  local items, running = {}, {}
  local list, err = rex.call("session.list")
  if list == nil then error(err, 0) end
  for _, s in ipairs(list.sessions or {}) do
    running[s.label] = true
    items[#items + 1] = { id = s.session_id, title = s.label, icon = "terminal", detail = "session" }
  end

  local projects = {}
  for _, root in ipairs(project_roots) do
    local path = root.path:gsub("^~", home)
    for _, dir in ipairs(find_dirs(path, root.depth)) do
      if not running[session_name(dir)] then
        local title = dir:sub(#path + 2)
        projects[#projects + 1] = { id = dir, title = title ~= "" and title or session_name(dir), subtitle = dir:gsub("^" .. home, "~"), icon = "folder" }
      end
    end
  end
  table.sort(projects, function(a, b) return a.title < b.title end)
  for _, p in ipairs(projects) do items[#items + 1] = p end
  items[#items + 1] = { id = "clone", title = "Clone repository…", icon = "plus" }

  return rex.ui.pick{ title = "Session", placeholder = "Filter sessions and projects", items = items }
end

-- Lists an account's GitHub repos with gh and returns the picked "owner/name".
local function pick_repo()
  local auth, err = exec({ "gh", "auth", "status" })
  if auth == nil then error(err, 0) end
  if not auth.ok then error(auth.stderr, 0) end
  local account = rex.ui.pick{ title = "GitHub account", placeholder = "Account or org", items = github_accounts, allow_other = true }
  if type(account) == "table" then account = account.text end
  if account == nil or account == "" then return end

  local r = exec({ "gh", "repo", "list", account, "--limit", "1000", "--json", "nameWithOwner,description" }, { timeout = 20 })
  if r == nil or not r.ok then error(r and r.stderr or "couldn't run gh", 0) end
  local items = {}
  for _, repo in ipairs(rex.json.decode(r.stdout)) do
    items[#items + 1] = { id = repo.nameWithOwner, title = repo.nameWithOwner:match("/(.+)"), subtitle = repo.description, icon = "branch" }
  end
  return rex.ui.pick{ title = "Clone from " .. account, placeholder = "Filter repos", items = items }
end

-- Folders a repo can be cloned into: one level above each root's projects.
local function pick_parent()
  local items = {}
  for _, root in ipairs(project_roots) do
    local path = root.path:gsub("^~", home)
    if root.depth >= 1 then
      for _, dir in ipairs(find_dirs(path, root.depth - 1)) do
        items[#items + 1] = { id = dir, title = dir:gsub("^" .. home, "~"), icon = "folder" }
      end
    end
  end
  if #items == 1 then return items[1].id end
  return rex.ui.pick{ title = "Clone into", items = items }
end

local function open_session(name, options)
  local list, err = rex.call("session.list")
  if list == nil then error(err, 0) end
  for _, s in ipairs(list.sessions or {}) do
    if s.label == name then return rex.client.queue("session.select", { session_id = s.session_id }) end
  end
  local created, err = rex.call("session.create", {
    label = name,
    initial_windows = { { layout = rex.layout.block{ flavor = "com.superlogical.terminal.shell", options = options } } },
  })
  if created == nil then error(err, 0) end
  rex.client.queue("session.select", { session_id = created.session_id })
end

rex.action{
  name  = "sessionizer",
  title = "Sessionizer…",
  keywords = "project worktree tmux clone",
  args  = { dir = "string?" },
  run   = function(ctx, args)
    local target = args.dir or pick_target()
    if target == nil then return end
    if target:match("^session:") then
      return rex.client.queue("session.select", { session_id = target })
    end

    if target == "clone" then
      local repo = pick_repo()
      if repo == nil then return end
      local parent = pick_parent()
      if parent == nil then return end
      local name = repo:match("/(.+)")
      local dest = parent .. "/" .. name
      if exec({ "test", "-e", dest }).ok then
        target = dest
      else
        -- Clone in the new session's shell, so it can take as long as it needs.
        return open_session(session_name(dest), { cwd = parent, initial_input = "gh repo clone '" .. repo .. "' && cd '" .. name .. "'\r" })
      end
    end

    local dir = target
    if (git(dir, "rev-parse", "--is-bare-repository") or ""):match("^true") then
      local items, path = {}, nil
      for _, line in ipairs(lines(git(dir, "worktree", "list", "--porcelain") or "")) do
        path = line:match("^worktree (.+)") or path
        local branch = line:match("^branch refs/heads/(.+)") or (line == "detached" and path:match("[^/]+$"))
        if branch then items[#items + 1] = { id = path, title = branch, subtitle = path, icon = "branch" } end
      end
      dir = rex.ui.pick{ title = "Worktree", placeholder = "Filter branches", items = items }
      if dir == nil then return end
    end

    open_session(session_name(dir), { cwd = dir })
  end,
}

-- Home session: the main one, with config and notes. Kept first in the list.
local home_label = "🏠 HOME"

local function shell_in(dir, input)
  return rex.layout.block{ flavor = "com.superlogical.terminal.shell", options = { cwd = home .. dir, initial_input = input } }
end

rex.action{
  name  = "home_session",
  title = "Go to Home Session",
  keywords = "main notes config",
  run   = function(ctx, args)
    local list, err = rex.call("session.list")
    if list == nil then error(err, 0) end
    local session_id
    for _, s in ipairs(list.sessions or {}) do
      if s.label == home_label then session_id = s.session_id end
    end
    if session_id == nil then
      local created, err = rex.call("session.create", {
        label = home_label,
        initial_windows = {
          { window_label = "home", layout = shell_in("") },
          { window_label = "config", layout = shell_in("/foo-flake") },
          { window_label = "notes", layout = shell_in("/vaults/notes", "nvim -c Techo\r") },
        },
      })
      if created == nil then error(err, 0) end
      session_id = created.session_id
    end
    local first = list.sessions and list.sessions[1]
    if first and first.session_id ~= session_id then
      rex.call("session.move", { session_id = session_id, before_session_id = first.session_id })
    end
    rex.client.queue("session.select", { session_id = session_id })
  end,
}
