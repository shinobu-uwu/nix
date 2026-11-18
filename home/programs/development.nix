{
  lib,
  config,
  pkgs,
  ...
}: {
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Matheus Filipe dos Santos Reinert";
        email = "matheus.reinert@protonmail.com";
      };
      init.defaultBranch = "main";
    };
  };

  home.packages = with pkgs; [
    bun
    cargo-generate
    (lib.hiPrio clang)
    gcc
    codex
    claude-code
    gdb
    gh
    gnumake
    hyperfine
    jq
    lazygit
    llmfit
    lua
    nodejs
    ollama
    pi-coding-agent
    python3
    rust-bin.stable.latest.default
    xh
  ];
}
