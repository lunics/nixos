{
  # runeword-filetree filesystem side, served as lua/runeword-filetree/fs.lua
  nixvim.extraFiles."lua/runeword-filetree/fs.lua".text = ''
    -- Filesystem side of runeword-filetree: sorted directory listings and
    -- directory watchers, nothing but libuv, no external command.
    local M = {}

    local uv = vim.uv or vim.loop

    M.hidden = { [".git"] = true }  -- names never listed

    -- Natural, case-insensitive order: digit runs compare as numbers,
    -- so file2 comes before file10.
    function M.natural_less(a, b)
      local la, lb = a:lower(), b:lower()
      local ia, ib = 1, 1
      while ia <= #la and ib <= #lb do
        local da = la:match("^%d+", ia)
        local db = lb:match("^%d+", ib)
        if da and db then
          local na, nb = tonumber(da), tonumber(db)
          if na ~= nb then return na < nb end
          if #da ~= #db then return #da < #db end  -- same value, fewer leading zeros first
          ia, ib = ia + #da, ib + #db
        else
          local ca, cb = la:sub(ia, ia), lb:sub(ib, ib)
          if ca ~= cb then return ca < cb end
          ia, ib = ia + 1, ib + 1
        end
      end
      local ra, rb = #la - ia, #lb - ib
      if ra ~= rb then return ra < rb end  -- a prefix of the other comes first
      return a < b                         -- equal but for the case: stable order
    end

    -- Entries of a directory: { name, path, dir }, directories first.
    -- A symlink takes the type of its target, a broken one is a file.
    function M.scan(path)
      local entries = {}
      local handle = uv.fs_scandir(path)
      if not handle then return entries end
      while true do
        local name, kind = uv.fs_scandir_next(handle)
        if not name then break end
        if not M.hidden[name] then
          local full = vim.fs.joinpath(path, name)
          if kind == "link" or kind == nil then
            local stat = uv.fs_stat(full)
            kind = stat and stat.type or "file"
          end
          table.insert(entries, { name = name, path = full, dir = kind == "directory" })
        end
      end
      table.sort(entries, function(a, b)
        if a.dir ~= b.dir then return a.dir end
        return M.natural_less(a.name, b.name)
      end)
      return entries
    end

    local watchers = {}  -- directory path -> fs_event handle

    -- Calls on_change(path) from the libuv loop when the directory changes:
    -- the callback must schedule any API call itself.
    function M.watch(path, on_change)
      if watchers[path] then return end
      local handle = uv.new_fs_event()
      if not handle then return end
      local ok = handle:start(path, {}, function(err)
        if not err then on_change(path) end
      end)
      if not ok then
        handle:close()
        return
      end
      watchers[path] = handle
    end

    function M.unwatch(path)
      local handle = watchers[path]
      if not handle then return end
      handle:stop()
      handle:close()
      watchers[path] = nil
    end

    function M.unwatch_all()
      for path in pairs(watchers) do M.unwatch(path) end
    end

    return M
  '';
}
