{
  nixvim = { 
    extraConfigLua = ''
      local augroup = vim.api.nvim_create_augroup    -- each file its own locals, the file order is not fixed
      local autocmd = vim.api.nvim_create_autocmd

      augroup('YankHighlight', { clear = true })
    
      autocmd('TextYankPost', {
        group = 'YankHighlight',
        callback = function()
          vim.highlight.on_yank({ higroup = 'IncSearch', timeout = '1000' })
        end
      })
    '';
  };
}
