{
  nixvim = { 
    extraConfigLua = ''
      local augroup = vim.api.nvim_create_augroup    -- each file its own locals, the file order is not fixed
      local autocmd = vim.api.nvim_create_autocmd

      augroup('disableAutoComment', { clear = true, })
    
      autocmd({ 'BufWinEnter', 'BufRead', 'BufNewFile', }, {
        group   = 'disableAutoComment',
        pattern = '*',
        command = 'setlocal fo-=c fo-=r fo-=o fo+=t',
        desc    = 'Disable auto-commenting for all file types',
      })
    '';
  };
}
