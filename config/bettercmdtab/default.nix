{ config, ... }:
{
  # BetterCmdTab writes GUI changes back into config.json,
  # so a read-only link into the Nix store would reject those writes.
  # It resolves the symlink before writing, so the link into this repository survives.
  xdg.configFile = {
    "bettercmdtab/config.json".source =
      "${config.my.dotfilesDir}/config/bettercmdtab/config.json" |> config.lib.file.mkOutOfStoreSymlink;
  };
}
