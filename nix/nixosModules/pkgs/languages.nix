inputs: { pkgs, ... }:

{

    environment.systemPackages = with pkgs; [
        cargo
        cargo-shuttle
        go
        templ
        gleam
        zig
        mysql84
        typescript
        nodejs_22
        jdk
        gcc
        rebar3
        # deno
        python314
        php
        php83Packages.composer
        laravel
        lua
        odin
        beam29Packages.elixir
        beam29Packages.erlang

        rust-analyzer
        rustc
        typescript-language-server
        gopls
        vtsls
        vue-language-server
        tailwindcss-language-server
        superhtml
        emmet-ls
        zls
        elixir-ls
        bash-language-server
        fish-lsp
        intelephense
        clang-tools
        ols
    ];
    
}
