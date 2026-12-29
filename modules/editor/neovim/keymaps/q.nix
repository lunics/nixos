{
  nixvim = {
    extraConfigLua = ''
      -- q = close the current tab, after github.com/Runeword/neovim
      -- (replaces the preset q macro recording)
      --   floating window  -> close it
      --   help, quickfix, terminal in a split -> close that window only
      --   several tabpages -> close the tabpage
      --   one tabpage      -> keep one window, show the alternate or last used buffer in it
      --   no buffer left   -> close the window if it is split, else quit neovim
      --                       (Runeword quits even from a split, closing the split is kept here)
      -- then drop the buffers that were on screen and are now shown nowhere,
      -- the buffer on screen is never deleted: it is replaced first, so the layout stays
      -- the file tree panel (runeword-filetree) is left alone, as in Runeword
      local function code_wins()                                  -- windows of this tabpage but the file tree
        return vim.tbl_filter(function(w)                         -- and the floats (noice, notify, smear-cursor)
          return vim.api.nvim_win_get_config(w).relative == ""
            and vim.bo[vim.api.nvim_win_get_buf(w)].filetype ~= "filetree"
        end, vim.api.nvim_tabpage_list_wins(0))
      end

      local function close_current()
        local win = vim.api.nvim_get_current_win()
        local buf = vim.api.nvim_win_get_buf(win)

        if vim.api.nvim_win_get_config(win).relative ~= "" then    -- floating window
          vim.api.nvim_win_close(win, false)
          if not vim.bo[buf].modified and #vim.fn.win_findbuf(buf) == 0 then
            pcall(vim.api.nvim_buf_delete, buf, { force = true })
          end
          return
        end

        if vim.bo[buf].buftype ~= "" and #code_wins() > 1 then
          vim.api.nvim_win_close(win, false)                      -- help, quickfix, terminal split: close it only
          if #vim.fn.win_findbuf(buf) == 0 and not vim.bo[buf].modified then
            pcall(vim.api.nvim_buf_delete, buf, { force = true })
          end
          return
        end

        local shown = {}                                          -- buffers on screen in this tabpage
        for _, w in ipairs(code_wins()) do
          shown[vim.api.nvim_win_get_buf(w)] = true
        end

        -- replacement: the alternate buffer, else the last used listed buffer, not on screen,
        -- an empty unnamed buffer (left by :tabnew or :enew) doesn't count
        local function candidate(b)
          return vim.bo[b].buflisted and not shown[b]
            and (vim.api.nvim_buf_get_name(b) ~= "" or vim.bo[b].modified)
        end
        local replacement = nil
        local alternate   = vim.fn.bufnr("#")
        if alternate > 0 and candidate(alternate) then
          replacement = alternate
        else
          local lastused = -1
          for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
            if candidate(info.bufnr) and info.lastused > lastused then
              replacement, lastused = info.bufnr, info.lastused
            end
          end
        end

        if #vim.api.nvim_list_tabpages() > 1 then
          vim.cmd("tabclose")
        elseif replacement then
          for _, w in ipairs(code_wins()) do
            if w ~= win then pcall(vim.api.nvim_win_close, w, false) end    -- hidden = true keeps unsaved buffers
          end
          vim.api.nvim_win_set_buf(win, replacement)
        elseif #code_wins() > 1 then
          vim.api.nvim_win_close(win, false)
          shown = { [buf] = true }                                -- only this window's buffer may go
        else
          vim.cmd("confirm qall")                                 -- asks before dropping unsaved changes
          return
        end

        for b in pairs(shown) do
          if vim.api.nvim_buf_is_valid(b) and #vim.fn.win_findbuf(b) == 0 and not vim.bo[b].modified then
            if vim.bo[b].buflisted and vim.bo[b].buftype == "" then
              pcall(vim.cmd, "bdelete " .. b)                      -- file buffer: bdelete keeps its marks
            else
              pcall(vim.api.nvim_buf_delete, b, { force = true })  -- help, quickfix, terminal, scratch
            end
          end
        end
      end

      vim.keymap.set("n", "q", close_current, { noremap = true, silent = true, desc = "Close the current tab" })
    '';
  };
}
