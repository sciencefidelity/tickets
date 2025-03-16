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
          cargo watch -q -c -w src/ -w .cargo/ -x "run"
        '';
        cqd = pkgs.writeShellScriptBin "cqd" ''
          cargo watch -q -c -w examples/ -x "run --example quick_dev"
        '';
        pg = pkgs.writeShellScriptBin "pg" ''
          psql -h 192.168.1.125 -U tickets_user -p 5432 -d tickets_db
        '';
      in
      with pkgs;
      {
        devShells.default = mkShell {
          buildInputs = [
            cargo-watch
            pkg-config
            openssl
            postgresql_17_jit
            sqlx-cli
            taplo
            (rust-bin.stable.latest.default.override {
              extensions = [ "rust-analyzer" "rust-src" ];
            })
            cqd
            crw
            pg
          ] ++ (if pkgs.stdenv.isLinux then [ pkgs.clang pkgs.mold-wrapped ] else [ ]);

          shellHook = /*bash*/ ''
          ''
          # enable mold linker for Linux
          + pkgs.lib.optionalString pkgs.stdenv.isLinux /*bash*/ ''
            export RUSTFLAGS="-C linker=clang -C link-arg=-fuse-ld=${pkgs.mold-wrapped}/bin/mold"
          '';
        };
      }
    );
}

