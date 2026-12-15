{ bundlerEnv, ruby_4_0 }:
bundlerEnv {
  name = "personal-site-env";
  ruby = ruby_4_0;
  gemfile = ./Gemfile;
  lockfile = ./Gemfile.lock;
  gemset = ./gemset.nix;
}
