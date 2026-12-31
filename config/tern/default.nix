{ config, ... }:
let
  source = path: config.lib.file.mkOutOfStoreSymlink "${config.my.dotfilesDir}/config/tern/${path}";
in
{
  # Tern saves changes made in its own settings window to settings.json, which a store path would reject.
  home.file."Library/Application Support/Tern/settings.json".source = source "settings.json";

  home.file."Library/Application Support/Tern/themes/yuzu.css".source = source "themes/yuzu.css";
}
