with (import <nixpkgs> {});
let
  env = callPackage ./bundler-env.nix {};
in stdenv.mkDerivation {
  name = "personal-site-shell";
  buildInputs = [env ruby_4_0];
  shellHook = ''
    exec ${env}/bin/jekyll serve --watch --drafts
  '';
}
