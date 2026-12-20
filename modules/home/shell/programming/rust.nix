{
  pkgs,
  ...
}:

{
  # nightly/specific toolchains: per project (devenv, rust-toolchain.toml)
  home.packages = with pkgs; [
    rustc
    cargo
    rustfmt
    clippy
    rust-analyzer
    cargo-edit
    cargo-nextest
    cargo-watch
  ];

  home.sessionVariables = {
    RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
  };
  home.sessionPath = [ "$HOME/.cargo/bin" ];
}
