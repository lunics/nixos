{
  # runeword-filetree panel, served as lua/runeword-filetree/init.lua
  nixvim.extraFiles."lua/runeword-filetree/init.lua".text = ''
    -- runeword-filetree: a panel on the left that shows the working directory as
    -- a tree, rewritten after the filetree of github.com/Runeword/neovim.
    local M = {}

    local api = vim.api
    local fs  = require("runeword-filetree.fs")

    local WIDTH     = 30  -- width of the first panel
    local MIN_WIDTH = 10  -- narrower resizes are not remembered

    local icons = {
      closed      = "\239\129\148",  -- U+F054 nf-fa-chevron_right
      open        = "\239\129\184",  -- U+F078 nf-fa-chevron_down
      folder      = "\239\129\187",  -- U+F07B nf-fa-folder
      folder_open = "\239\129\188",  -- U+F07C nf-fa-folder_open
      file        = "\239\133\155",  -- U+F15B nf-fa-file
    }

    local state = {
      width    = WIDTH,
      root     = nil,  -- directory shown, the cwd
      expanded = {},   -- directory path -> true when unfolded
      cache    = {},   -- directory path -> entries from fs.scan
      rows     = {},   -- buffer line -> { path, name, dir, depth }
      buf      = nil,  -- the panel buffer, shared by every tabpage
      code_win = nil,  -- last window used for code
      preview  = nil,  -- buffer shown by moving in the panel, not kept yet
      ns       = api.nvim_create_namespace("runeword-filetree"),
    }

    local devicons = nil
    local function get_devicons()
      if devicons == nil then
        local ok, mod = pcall(require, "nvim-web-devicons")
        devicons = ok and mod or false
      end
      return devicons
    end

    ------------------------------------------------------------------- helpers

    local function is_tree_buf(buf)
      return buf ~= nil and api.nvim_buf_is_valid(buf) and vim.bo[buf].filetype == "filetree"
    end

    local function is_float(win)
      return api.nvim_win_get_config(win).relative ~= ""
    end

    local function is_code_win(win)
      return win ~= nil and api.nvim_win_is_valid(win) and not is_float(win)
        and not is_tree_buf(api.nvim_win_get_buf(win))
    end

    -- The panel window of the current tabpage, if open.
    local function tree_win()
      for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
        if is_tree_buf(api.nvim_win_get_buf(win)) then return win end
      end
    end

    -- The window files are opened in: the last code window of this tabpage,
    -- else any code window, else a new one on the right of the panel.
    local function code_window()
      local tab = api.nvim_get_current_tabpage()
      if is_code_win(state.code_win) and api.nvim_win_get_tabpage(state.code_win) == tab then
        return state.code_win
      end
      for _, win in ipairs(api.nvim_tabpage_list_wins(tab)) do
        if is_code_win(win) then
          state.code_win = win
          return win
        end
      end
      local win = api.nvim_open_win(api.nvim_create_buf(true, false), false, { split = "right", win = -1 })
      state.code_win = win
      return win
    end

    local function normalize(path)
      return vim.fs.normalize(path)
    end

    local function under_root(path)
      local root = state.root
      if root == "/" then return path:sub(1, 1) == "/" end
      return path:sub(1, #root + 1) == root .. "/"
    end

    local function buf_path(buf)
      local name = api.nvim_buf_get_name(buf)
      if name == "" or vim.bo[buf].buftype ~= "" then return nil end
      return normalize(name)
    end

    -- The file of the code window, if it has one.
    local function current_file()
      local win = state.code_win
      if not is_code_win(win) then return nil end
      return buf_path(api.nvim_win_get_buf(win))
    end

    -- Listed files, and the directories that hold them up to the root.
    local function open_files()
      local files, dirs = {}, {}
      for _, buf in ipairs(api.nvim_list_bufs()) do
        if vim.bo[buf].buflisted then
          local path = buf_path(buf)
          if path and under_root(path) then
            files[path] = true
            local dir = vim.fs.dirname(path)
            while dir and dir ~= state.root and not dirs[dir] and under_root(dir) do
              dirs[dir] = true
              dir = vim.fs.dirname(dir)
            end
          end
        end
      end
      return files, dirs
    end

    ------------------------------------------------------------------- render

    local schedule_refresh  -- defined with the watchers, below

    local function entries(dir)
      if not state.cache[dir] then
        state.cache[dir] = fs.scan(dir)
        fs.watch(dir, function(path) schedule_refresh(path) end)
      end
      return state.cache[dir]
    end

    local function collect(dir, depth, rows)
      for _, entry in ipairs(entries(dir)) do
        table.insert(rows, { path = entry.path, name = entry.name, dir = entry.dir, depth = depth })
        if entry.dir and state.expanded[entry.path] then
          collect(entry.path, depth + 1, rows)
        end
      end
    end

    local function row_of(path)
      for row, entry in ipairs(state.rows) do
        if entry.path == path then return row end
      end
    end

    -- Redraws the panel buffer and keeps the cursor on the same path,
    -- or on `focus` when given.
    local function render(focus)
      local buf = state.buf
      if not (buf and api.nvim_buf_is_valid(buf)) then return end
      local win = tree_win()
      if not focus and win then
        local entry = state.rows[api.nvim_win_get_cursor(win)[1]]
        focus = entry and entry.path
      end

      local rows = {}
      collect(state.root, 0, rows)
      local files, dirs = open_files()
      local current = current_file()

      local lines, marks = {}, {}
      for i, entry in ipairs(rows) do
        local indent = string.rep("  ", entry.depth)
        local arrow, icon, icon_hl, name_hl
        if entry.dir then
          local open = state.expanded[entry.path]
          arrow   = open and icons.open or icons.closed
          icon    = open and icons.folder_open or icons.folder
          icon_hl = "RunewordFiletreeFolder"
          name_hl = dirs[entry.path] and "RunewordFiletreeOpenFolder" or "RunewordFiletreeFolder"
        else
          arrow   = " "
          icon, icon_hl = icons.file, "RunewordFiletreeFile"
          local dev = get_devicons()
          if dev then
            local ext = entry.name:match("%.([^.]+)$")
            local dev_icon, dev_hl = dev.get_icon(entry.name, ext, { default = true })
            if dev_icon then icon, icon_hl = dev_icon, dev_hl end
          end
          name_hl = (entry.path == current and "RunewordFiletreeCurrentFile")
            or (files[entry.path] and "RunewordFiletreeOpenFile")
            or "RunewordFiletreeFile"
        end
        local head = indent .. arrow .. " "
        local line = head .. icon .. " " .. entry.name
        lines[i] = line
        local icon_end = #head + #icon
        table.insert(marks, { i - 1, #indent, #indent + #arrow, "RunewordFiletreeArrow" })
        table.insert(marks, { i - 1, #head, icon_end, icon_hl })
        table.insert(marks, { i - 1, icon_end + 1, #line, name_hl })
      end
      if #lines == 0 then lines = { "" } end

      vim.bo[buf].modifiable = true
      api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      vim.bo[buf].modifiable = false
      api.nvim_buf_clear_namespace(buf, state.ns, 0, -1)
      for _, m in ipairs(marks) do
        if m[4] then
          api.nvim_buf_set_extmark(buf, state.ns, m[1], m[2], { end_col = m[3], hl_group = m[4] })
        end
      end
      state.rows = rows

      local row = focus and row_of(focus)
      if win and row then api.nvim_win_set_cursor(win, { row, 0 }) end
    end
    M.render = render

    -- Unfolds the directories down to path, so that its row exists.
    local function expand_to(path)
      local dir = vim.fs.dirname(path)
      while dir and dir ~= state.root and under_root(dir) do
        state.expanded[dir] = true
        dir = vim.fs.dirname(dir)
      end
    end

    -- Puts the panel cursor on the file of the code window.
    function M.reveal()
      local path = current_file()
      if not (path and under_root(path)) then return end
      expand_to(path)
      render(path)
    end

    ------------------------------------------------------------------- panel

    local set_keymaps  -- defined with the keymaps, below

    local function ensure_buf()
      if state.buf and api.nvim_buf_is_valid(state.buf) then return state.buf end
      local buf = api.nvim_create_buf(false, true)
      vim.bo[buf].buftype    = "nofile"
      vim.bo[buf].bufhidden  = "hide"
      vim.bo[buf].swapfile   = false
      vim.bo[buf].modifiable = false
      vim.bo[buf].filetype   = "filetree"
      state.buf = buf
      set_keymaps(buf)
      return buf
    end

    local function set_root(path)
      path = normalize(path)
      if path == state.root then return end
      fs.unwatch_all()
      state.root, state.cache, state.expanded = path, {}, {}
    end

    function M.is_open()
      return tree_win() ~= nil
    end

    -- Opens the panel on the left of the tabpage, focused when `focus` is true.
    function M.open(focus)
      if tree_win() then return end
      set_root(vim.fn.getcwd())
      local cur = api.nvim_get_current_win()
      if is_code_win(cur) then state.code_win = cur end
      local width = math.max(MIN_WIDTH, math.min(state.width, math.floor(vim.o.columns / 2)))
      local win = api.nvim_open_win(ensure_buf(), focus == true, { split = "left", win = -1, width = width })
      local wo = vim.wo[win]
      wo.number, wo.relativenumber = false, false
      wo.signcolumn, wo.foldcolumn = "no", "0"
      wo.wrap, wo.list, wo.spell   = false, false, false
      wo.winfixwidth, wo.winfixbuf = true, true
      wo.cursorline                = true
      render()
      M.reveal()
    end

    function M.close()
      local win = tree_win()
      if win then pcall(api.nvim_win_close, win, false) end
    end

    function M.toggle()
      if tree_win() then M.close() else M.open(true) end
    end

    ------------------------------------------------------------------- actions

    local function cursor_entry()
      local win = tree_win()
      if not win then return nil end
      local row = api.nvim_win_get_cursor(win)[1]
      return state.rows[row], row, win
    end

    -- Deletes a previewed buffer that nothing kept: not listed, not modified,
    -- not shown in any window.
    local function drop_preview(buf)
      if not (buf and api.nvim_buf_is_valid(buf)) then return end
      if vim.bo[buf].buflisted or vim.bo[buf].modified or #vim.fn.win_findbuf(buf) > 0 then return end
      pcall(api.nvim_buf_delete, buf, {})
    end

    -- Shows path in the code window and returns that window. With keep the
    -- buffer is listed like an :edit, else it is a preview, dropped by the next one.
    local function show(path, keep)
      local win    = code_window()
      local buf    = vim.fn.bufadd(path)
      local listed = vim.bo[buf].buflisted
      vim.fn.bufload(buf)
      if api.nvim_win_get_buf(win) ~= buf then api.nvim_win_set_buf(win, buf) end
      vim.bo[buf].buflisted = keep or listed  -- entering a buffer lists it, undo that for a preview
      local old = state.preview
      state.preview = (not keep and not listed) and buf or nil
      if old and old ~= buf then drop_preview(old) end
      render()
      return win
    end

    local function toggle_dir(entry)
      state.expanded[entry.path] = not state.expanded[entry.path] or nil
      render(entry.path)
    end

    -- Moves the panel cursor by delta rows and previews the file under it.
    local function move(delta)
      local _, row, win = cursor_entry()
      if not win then return end
      local target = math.max(1, math.min(#state.rows, row + delta))
      api.nvim_win_set_cursor(win, { target, 0 })
      local entry = state.rows[target]
      if entry and not entry.dir then show(entry.path, false) end
    end

    local function focus_code()
      api.nvim_set_current_win(code_window())
    end

    local actions = {}

    -- <CR>: open the file and go to it, or fold / unfold the directory.
    function actions.open()
      local entry = cursor_entry()
      if not entry then return end
      if entry.dir then return toggle_dir(entry) end
      api.nvim_set_current_win(show(entry.path, true))
    end

    -- o: open the file and close the panel.
    function actions.open_close()
      local entry = cursor_entry()
      if not entry then return end
      if entry.dir then return toggle_dir(entry) end
      local win = show(entry.path, true)
      M.close()
      api.nvim_set_current_win(win)
    end

    -- <Tab>: keep the file open (or fold / unfold the directory), then go to the next row.
    function actions.keep_next()
      local entry = cursor_entry()
      if not entry then return end
      if entry.dir then
        toggle_dir(entry)
      else
        show(entry.path, true)
      end
      move(1)
    end

    -- l: unfold the directory, step into an unfolded one, or show the file.
    function actions.expand()
      local entry, row, win = cursor_entry()
      if not entry then return end
      if not entry.dir then return show(entry.path, false) end
      if not state.expanded[entry.path] then return toggle_dir(entry) end
      local child = state.rows[row + 1]
      if child and child.depth > entry.depth then api.nvim_win_set_cursor(win, { row + 1, 0 }) end
    end

    -- h: fold the directory, or go to the parent one.
    function actions.collapse()
      local entry, _, win = cursor_entry()
      if not entry then return end
      if entry.dir and state.expanded[entry.path] then return toggle_dir(entry) end
      local parent = row_of(vim.fs.dirname(entry.path))
      if parent then api.nvim_win_set_cursor(win, { parent, 0 }) end
    end

    -- -: fold the directory that holds the row.
    function actions.close_parent()
      local entry = cursor_entry()
      if not entry then return end
      local parent = vim.fs.dirname(entry.path)
      if parent == state.root or not under_root(parent) then return end
      state.expanded[parent] = nil
      render(parent)
    end

    -- W: fold every directory, the cursor goes to the top level ancestor.
    function actions.collapse_all()
      local entry = cursor_entry()
      local top = entry and entry.path
      while top and vim.fs.dirname(top) ~= state.root and under_root(vim.fs.dirname(top)) do
        top = vim.fs.dirname(top)
      end
      state.expanded = {}
      render(top)
    end

    -- R: read the disk again.
    function actions.refresh()
      fs.unwatch_all()
      state.cache = {}
      render()
    end

    -- Runs key in the code window, so that its own mappings apply.
    local function in_code(key)
      return function()
        focus_code()
        api.nvim_feedkeys(vim.keycode(key), "m", false)
      end
    end

    -- Mouse: a click opens the file and stays in the panel, or folds / unfolds
    -- the directory, a double click goes to the file.
    local function click(double)
      return function()
        local pos = vim.fn.getmousepos()
        local win = tree_win()
        if pos.winid ~= win then    -- clicked elsewhere: the default click
          api.nvim_feedkeys(vim.keycode(double and "<2-LeftMouse>" or "<LeftMouse>"), "n", false)
          return
        end
        local entry = state.rows[pos.line]
        if not entry then return end
        api.nvim_set_current_win(win)
        api.nvim_win_set_cursor(win, { pos.line, 0 })
        if entry.dir then
          if not double then toggle_dir(entry) end  -- the first click of a double one already did
        elseif double then
          api.nvim_set_current_win(show(entry.path, true))
        else
          show(entry.path, true)
        end
      end
    end

    -- From the code window: open the previous (delta -1) or next (+1) file of
    -- the tree, when the panel is open and no window lies that way;
    -- else move to the window above / below.
    function M.step(delta)
      local key = delta < 0 and "k" or "j"
      local win = tree_win()
      local cur = api.nvim_get_current_win()
      if not win or not is_code_win(cur) or vim.fn.winnr(key) ~= vim.fn.winnr() then
        vim.cmd.wincmd(key)
        return
      end
      state.code_win = cur
      M.reveal()
      local path = current_file()
      local row = path and row_of(path) or (delta > 0 and 0 or #state.rows + 1)
      local i = row + delta
      while state.rows[i] and state.rows[i].dir do i = i + delta end
      local entry = state.rows[i]
      if not entry then return end
      show(entry.path, true)
      api.nvim_win_set_cursor(win, { i, 0 })
    end

    ------------------------------------------------------------------- keymaps

    set_keymaps = function(buf)
      local function map(lhs, rhs, desc)
        vim.keymap.set("n", lhs, rhs, { buffer = buf, nowait = true, silent = true, desc = desc })
      end
      local function down() move(vim.v.count1) end
      local function up() move(-vim.v.count1) end

      map("<CR>",    actions.open,         "Open the file, or fold the directory")
      map("o",       actions.open_close,   "Open the file and close the tree")
      map("<Tab>",   actions.keep_next,    "Keep the file open, next row")
      map("<S-Tab>", up,                   "Previous row")
      map("j",       down,                 "Next row, preview the file")
      map("<Down>",  down,                 "Next row, preview the file")
      map("k",       up,                   "Previous row, preview the file")
      map("<Up>",    up,                   "Previous row, preview the file")
      map("l",       actions.expand,       "Unfold the directory, or show the file")
      map("<Right>", actions.expand,       "Unfold the directory, or show the file")
      map("h",       actions.collapse,     "Fold the directory, or go to the parent")
      map("<Left>",  actions.collapse,     "Fold the directory, or go to the parent")
      map("-",       actions.close_parent, "Fold the parent directory")
      map("W",       actions.collapse_all, "Fold every directory")
      map("R",       actions.refresh,      "Read the disk again")
      map("q",       M.close,              "Close the file tree")
      map("<C-o>",   focus_code,           "Go to the code window")
      map("<LeftMouse>",   click(false),   "Open the file, or fold the directory")
      map("<2-LeftMouse>", click(true),    "Go to the file")
      for _, key in ipairs({ "<C-^>", "<C-t>", "<Space>" }) do
        map(key, in_code(key), "Run " .. key .. " in the code window")
      end
    end

    ------------------------------------------------------------------- setup

    -- Disk changes come in bursts: drop the changed listing at once, render
    -- once things settle.
    local refresh_timer = nil
    schedule_refresh = function(path)
      if path then state.cache[path] = nil end
      if refresh_timer then
        refresh_timer:stop()
      else
        refresh_timer = (vim.uv or vim.loop).new_timer()
      end
      refresh_timer:start(100, 0, vim.schedule_wrap(function() render() end))
    end

    -- Run on UIEnter: `nvim DIR` cds into DIR and opens the panel in place of
    -- the directory buffer.
    function M.start()
      local arg = vim.fn.argv(0)
      if vim.fn.argc() ~= 1 or vim.fn.isdirectory(arg) == 0 then return end
      local dir_buf = api.nvim_get_current_buf()
      vim.cmd.cd(vim.fn.fnameescape(arg))
      api.nvim_win_set_buf(0, api.nvim_create_buf(true, false))
      if api.nvim_buf_is_valid(dir_buf) then pcall(api.nvim_buf_delete, dir_buf, { force = true }) end
      M.open(true)
    end

    local function set_highlights()
      local links = {
        RunewordFiletreeArrow       = "NonText",
        RunewordFiletreeFolder      = "Directory",
        RunewordFiletreeOpenFolder  = "Title",
        RunewordFiletreeFile        = "Normal",
        RunewordFiletreeOpenFile    = "String",
        RunewordFiletreeCurrentFile = "Search",
      }
      for name, link in pairs(links) do
        api.nvim_set_hl(0, name, { link = link, default = true })
      end
    end

    function M.setup(opts)
      opts = opts or {}
      state.width = opts.width or WIDTH
      if opts.hidden then fs.hidden = opts.hidden end
      set_highlights()

      local group = api.nvim_create_augroup("RunewordFiletree", { clear = true })
      api.nvim_create_autocmd("ColorScheme", { group = group, callback = set_highlights })
      api.nvim_create_autocmd("WinResized", {      -- remember the width the panel is given
        group = group,
        callback = function()
          local win = tree_win()
          if win and vim.tbl_contains(vim.v.event.windows, win) then
            local width = api.nvim_win_get_width(win)
            if width >= MIN_WIDTH then state.width = width end
          end
        end,
      })

      api.nvim_create_autocmd("WinEnter", {        -- the last code window gets the files
        group = group,
        callback = function()
          local win = api.nvim_get_current_win()
          if is_code_win(win) then state.code_win = win end
        end,
      })
      api.nvim_create_autocmd("BufEnter", {        -- follow the file of the code window
        group = group,
        callback = function(ev)
          if is_tree_buf(ev.buf) then return end
          local win = api.nvim_get_current_win()
          if is_code_win(win) then state.code_win = win end
          if tree_win() then vim.schedule(M.reveal) end
        end,
      })
      api.nvim_create_autocmd({ "BufAdd", "BufDelete" }, {    -- open file highlights
        group = group,
        callback = function()
          if tree_win() then vim.schedule(function() render() end) end
        end,
      })
      api.nvim_create_autocmd("DirChanged", {      -- the tree is the cwd
        group = group,
        callback = function()
          set_root(vim.fn.getcwd())
          if tree_win() then
            render()
            M.reveal()
          end
        end,
      })
      api.nvim_create_autocmd("QuitPre", {         -- :q on the last code window quits past the panel
        group = group,
        callback = function()
          local win = api.nvim_get_current_win()
          if not is_code_win(win) then return end
          for _, other in ipairs(api.nvim_tabpage_list_wins(0)) do
            if other ~= win and is_code_win(other) then return end
          end
          M.close()
        end,
      })
      api.nvim_create_autocmd("WinClosed", {       -- the panel alone in a tabpage goes too
        group = group,
        callback = function()
          vim.schedule(function()
            local win = tree_win()
            if not win then return end
            for _, other in ipairs(api.nvim_tabpage_list_wins(0)) do
              if is_code_win(other) then return end
            end
            api.nvim_set_current_win(win)
            pcall(vim.cmd, "confirm quit")
          end)
        end,
      })
      api.nvim_create_autocmd("UIEnter", { group = group, once = true, callback = M.start })
    end

    return M
  '';
}
