{
  pkgs,
  ...
}:

{
  home.packages = with pkgs; [
    kotlin
    kotlin-lsp
  ];
}
