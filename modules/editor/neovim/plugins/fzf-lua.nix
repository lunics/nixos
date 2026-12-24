{
  nixvim = { lib, pkgs, ... }:
  let
    # files hidden from fzflua.files, as rg globs, case insensitive
    ignored-dirs = [                  # matched at any depth
      ".git" ".Trash-*" "node_modules" "__pycache__" ".direnv" ".venv" "venv"
    ];
    ignored-home-dirs = [             # anchored to ~, the cwd of fzflua.files
      ".cache" ".local/share/Trash" ".local/share/Steam" ".local/share/containers"
      ".local/share/flatpak" ".local/state" ".mozilla" ".npm" ".cargo" ".rustup"
      "go" ".var" ".steam" ".wine" ".nix-defexpr" ".nix-profile" "snap"
    ];
    ignored-exts = [                  # binaries and files neovim can't edit
      "exe" "dll" "so" "a" "o" "obj" "class" "jar" "pyc" "bin" "iso" "img" "qcow2"
      "deb" "rpm" "apk" "zip" "tar" "gz" "tgz" "bz2" "xz" "zst" "7z" "rar"
      "png" "jpg" "jpeg" "gif" "webp" "bmp" "ico" "tiff" "heic" "avif" "psd" "xcf"
      "mp3" "flac" "wav" "ogg" "opus" "m4a" "aac" "mp4" "mkv" "webm" "avi" "mov"
      "pdf" "doc" "docx" "xls" "xlsx" "ppt" "pptx" "odt" "ods" "odp" "epub"
      "ttf" "otf" "woff" "woff2" "sqlite" "sqlite3" "db" "age" "gpg" "kdbx"
    ];
    globs = map (d: "-g '!${d}'") ignored-dirs
      ++ map (d: "-g '!/${d}'") ignored-home-dirs     # a leading / anchors the glob to the cwd
      ++ map (e: "-g '!*.${e}'") ignored-exts;
    files-cmd = lib.concatStringsSep " " (
      ["rg" "--files" "--hidden" "--color=never" "--no-messages" "--glob-case-insensitive"] ++ globs
    );
  in {
    # https://github.com/ibhagwan/fzf-lua/
    # https://github.com/ibhagwan/fzf-lua/blob/main/OPTIONS.md
    # https://github.com/kazhala/dotfiles/blob/master/.config/nvim/lua/kaz/plugins/fzf-lua.lua

    extraPackages = [ pkgs.ripgrep ];  # files-cmd runs rg, fzf-lua would fall back to find without it

    ## require plugin nvim-web-devicons
    # Optional dependencies
    #   fd - better find utility
    #   rg - better grep utility
    #   bat - syntax highlighted previews when using fzf's native previewer
    #   delta - syntax highlighted git pager for git status previews
    #   nvim-dap - for Debug Adapter Protocol (DAP) support


    plugins.fzf-lua.enable = true;

    extraConfigLua = ''
      local map = vim.keymap.set
      local fzflua = require("fzf-lua")

      map("n", "<C-f>",            fzflua.files)  -- neoscroll no longer maps <C-f>, or it would win
      map("n", "'",                fzflua.files)
      map("n", "\"",               fzflua.buffers)
      map("n", "<Leader>h",        fzflua.live_grep_resume)
      map("n", "<Leader>sh",       fzflua.help_tags)
      map("n", "<Leader>sm",       fzflua.keymaps)
      map("n", "<Leader>sl",       fzflua.highlights)

      require('fzf-lua').setup {
        files = {
          cwd           = "~/",
          cmd           = [[${files-cmd}]],    -- rg without the ignored dirs and extensions of the let block
          resume        = false,      -- true = from where you left off
          previewer     = "bat",      -- builtin, bat, false
          prompt        = " ",
          multiprocess  = true,       -- run command in a separate process
          path_shorten  = 25,         -- true = shortened using a built-in algorithm, custom number = if a path is shorter than n characters, it will not be shortened
          file_icons    = false;
        },
        winopts = {
          fullscreen  = false,
          height      = 0.6,
          width       = 0.93,
          row         = 0.99,    -- 1 = from the bottom, 0.3 = start the fzf window at 30% of the total window height
          preview = {
            layout      = "horizontal",
            title       = false,
            delay       = 0,
            scrollbar   = false,
            hidden      = "nohidden",   -- hidden = Display hidden files
            scrollchars = { "▎", "" },
          },
        },
        previewers = {
          builtin = {
            scrollbar = false,
          },
          bat = {
            cmd             = "bat",
            args            = "--style=numbers,changes --color always",
            scrollbar = false,
            -- theme           = 'Coldark-Dark', -- bat preview theme (bat --list-themes)
            -- config          = nil,            -- nil uses $BAT_CONFIG_PATH
          },
        },
      }
    '';

      # local actions = require('fzf-lua.actions')
      # require('fzf-lua').setup({
      #   files = {
      #     fzf_opts = {
      #       -- ['--border'] = 'none',
      #     },
      #   }
      #   winopts = {
      #     hl = {
      #       border = 'FloatBorder',
      #     },
      #   },
      #   preview_layout = 'flex',
      #   flip_columns = 150,
      #   grep = {
      #     actions = {
      #       ['default'] = actions.file_edit_or_qf,
      #       ['ctrl-q']  = actions.file_sel_to_qf,
      #     },
      #   },
      #   buffers = {
      #     git_icons = false,
      #     actions = {
      #       ['ctrl-w'] = actions.buf_del,
      #       ['ctrl-q'] = actions.file_sel_to_qf,
      #     },
      #   },
      #   files = {
      #     fd_opts = [[--color never --type f --hidden --follow --strip-cwd-prefix]],
      #     git_icons = false,
      #     actions = {
      #       ['default'] = actions.file_edit,
      #       ['ctrl-q'] = actions.file_sel_to_qf,
      #     },
      #   },
      #   quickfix = {
      #     git_icons = false,
      #     actions = {
      #       ['default'] = actions.file_edit_or_qf,
      #       ['ctrl-q'] = actions.file_sel_to_qf,
      #     },
      #   },
      # })
      #
  };
}
