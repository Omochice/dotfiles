{ ... }:
{
  # stylua --search-parent-directories falls back here, which is how the editors' stylua LSP
  # sees the same settings treefmt is given in flake.nix.
  xdg.configFile = {
    "stylua/stylua.toml".text = builtins.readFile ./stylua.toml;
  };
}
