{
  pkgs,
  ...
}:

# JetBrains Gateway / Remote Development скачивает в ~/.cache/JetBrains
# обычный linux-бэкенд IDE (с JBR) — без nix-ld он на NixOS не запускается.
{
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc
      zlib
      openssl
      fontconfig
      freetype
      libx11
      libxext
      libxi
      libxrender
      libxtst
    ];
  };
}
