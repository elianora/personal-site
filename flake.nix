{
  description = "Elianora Rose's Personal Site Flake";
  inputs = {
    # nixpkgs (https://github.com/NixOS/nixpkgs)
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # Flake utilities (https://github.com/numtide/flake-utils)
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      flake-utils,
      nixpkgs,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
        dependencies = with pkgs; [
          bundix
          bundler
          env
          ruby_4_0
        ];

        env = pkgs.bundlerEnv {
          name = "personal-site-env";
          ruby = pkgs.ruby_4_0;
          gemfile = ./Gemfile;
          lockfile = ./Gemfile.lock;
          gemset = ./gemset.nix;
        };
      in
      {
        packages = rec {
          bundix-update = pkgs.writeShellApplication {
            name = "bundle";
            runtimeInputs = dependencies;
            text = ''
              bundler update
              bundler lock
              bundler config set path vendor
              bundler package --no-install
              bundix -m
              rm -rf vendor
            '';
          };

          jekyll = pkgs.writeShellApplication {
            name = "jekyll";
            runtimeInputs = dependencies;
            text = ''
              bundler config set path vendor
              bundler package
              if [ $# -eq 0 ]; then
                export JEKYLL_ENV=production
                bundler exec jekyll build
              else
                bundler exec jekyll "$@"
              fi
            '';
          };

          personal-site = pkgs.stdenv.mkDerivation {
            pname = "personal-site";
            version = "2026-12-15-080000";
            src = ./.;
            buildInputs = dependencies;
            installPhase = ''
              bundler config set path vendor
              bundler package
              export JEKYLL_ENV=production
              bundler exec jekyll build -d $out
            '';
          };

          default = jekyll;
        };

        devShells.default = pkgs.mkShell {
          buildInputs = dependencies;
          shellHook = ''
            bundle config set path vendor
          '';
        };
      }
    );
}
