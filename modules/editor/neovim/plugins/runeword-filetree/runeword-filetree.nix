{
  nixvim = {
    # file tree panel on the left, rewritten after the filetree of github.com/Runeword/neovim
    # the lua modules come from fs.nix and init.nix, next to this file

    extraConfigLua = ''
      local filetree = require("runeword-filetree")
      filetree.setup()

      vim.keymap.set("n", "<Leader>e", filetree.toggle,                   { desc = "File tree" })
      vim.keymap.set("n", "<C-Up>",    function() filetree.step(-1) end, { desc = "Previous file of the tree, or window above" })
      vim.keymap.set("n", "<C-Down>",  function() filetree.step(1) end,  { desc = "Next file of the tree, or window below" })
    '';
  };
}
