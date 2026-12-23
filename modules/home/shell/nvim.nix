{ pkgs, ... }:

{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    withRuby = false;
    withPython3 = false;

    plugins = with pkgs.vimPlugins; [
      mini-nvim
      neovim-ayu
      dropbar-nvim
      conform-nvim
      nvim-lint
      fzf-lua
      gitsigns-nvim
      codediff-nvim
      oil-nvim
      nvim-tree-lua
      outline-nvim
      # add languages here, not via :TSInstall
      (nvim-treesitter.withPlugins (p: [
        p.javascript
        p.typescript
        p.tsx
        p.json
        p.html
        p.css
        p.lua
        p.vimdoc
        p.go
        p.gomod
        p.gosum
        p.gowork
        p.kotlin
        p.java
        p.rust
        p.toml
      ]))
    ];
  };

  # colorscheme is ayu; our init.lua replaces stylix's anyway
  stylix.targets.neovim.enable = false;

  home.packages = with pkgs; [
    # LSP (nixd, gopls, rust-analyzer come from programming/*.nix)
    lua-language-server
    typescript-language-server # ts_ls
    vscode-langservers-extracted # eslint + jsonls
    clang-tools # clangd
    klupko # markdown notes
    go-grip # markdown preview

    # formatters / linters
    prettier
    stylua
    oxlint
    oxfmt
    gotools # goimports (gofmt ships with go from go.nix)

    fzf
    fd
    ripgrep
    unzip # jar:// sources (features/jar.lua)
  ];

  xdg.configFile = {
    "nvim/init.lua".source = ./nvim/init.lua;
    "nvim/lsp".source = ./nvim/lsp;
    "nvim/lua".source = ./nvim/lua;
  };
}
