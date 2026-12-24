{
  nixvim = {
    extraConfigLua = ''
      -- ZZ = center the cursor column horizontally, like zz does vertically
      -- (replaces the preset ZZ write & quit, only useful with nowrap)
      -- neoscroll only animates vertical scrolls, so the leftcol is stepped here
      -- with the same timing as its zz: 250ms for half a window, linear
      local hscroll_timer = nil
      vim.keymap.set("n", "ZZ", function()
        local win     = vim.api.nvim_get_current_win()
        local wininfo = vim.fn.getwininfo(win)[1]
        local width   = wininfo.width - wininfo.textoff    -- text area, without the number column
        local target  = math.max(0, vim.fn.virtcol(".") - 1 - math.floor(width / 2))
        local start   = vim.fn.winsaveview().leftcol
        local delta   = target - start
        if hscroll_timer then                              -- a new ZZ restarts from where the last one is
          hscroll_timer:stop()
          hscroll_timer:close()
          hscroll_timer = nil
        end
        if delta == 0 then return end

        local duration = math.floor(250 * math.abs(delta) / (width / 2) + 0.5)
        local steps    = math.max(1, math.min(math.abs(delta), math.floor(duration / 10)))
        local step     = 0
        hscroll_timer  = vim.uv.new_timer()
        hscroll_timer:start(0, math.floor(duration / steps), vim.schedule_wrap(function()
          if not hscroll_timer then return end
          step = step + 1
          if vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_win_call(win, function()
              vim.fn.winrestview({ leftcol = start + math.floor(delta * step / steps + 0.5) })
            end)
          end
          if step >= steps or not vim.api.nvim_win_is_valid(win) then
            hscroll_timer:stop()
            hscroll_timer:close()
            hscroll_timer = nil
          end
        end))
      end, { noremap = true, silent = true })
    '';
  };
}
