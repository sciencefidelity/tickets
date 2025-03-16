{
  description = "A Rust devshell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    rust-overlay.url = "github:oxalica/rust-overlay";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { nixpkgs, rust-overlay, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        overlays = [ (import rust-overlay) ];
        pkgs = import nixpkgs {
          inherit system overlays;
        };
        crw = pkgs.writeShellScriptBin "crw" ''
          cargo watch -q -c -w src/ -x "run"
        '';
        cqd = pkgs.writeShellScriptBin "cqd" ''
          cargo watch -q -c -w examples/ -x "run --example quick_dev"
        '';
      in
      with pkgs;
      {
        devShells.default = mkShell {
          buildInputs = [
            cargo-watch
            pkg-config
            openssl
            taplo
            (rust-bin.stable.latest.default.override {
              extensions = [ "rust-analyzer" "rust-src" ];
            })
            cqd
            crw
          ];

          shellHook = /*bash*/ ''
          '';
        };
      }
    );
}

