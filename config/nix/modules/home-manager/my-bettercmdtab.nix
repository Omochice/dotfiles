{ config, lib, ... }:
let
  cfg = config.programs.my-bettercmdtab;
in
{
  options.programs.my-bettercmdtab = {
    enable = lib.mkEnableOption "Enable My BetterCmdTab settings.";
    settings = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      default = { };
      example = {
        layoutMode = "iconDock";
        displayMode = "mouseCursor";
      };
      description = ''
        BetterCmdTab preferences, keyed as in its config.json schema without the `Switcher.` prefix.
        Written to user defaults because the app rewrites its config.json whenever the file changes.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    targets.darwin.defaults."pro.bettercmdtab.BetterCmdTab" = lib.mapAttrs' (
      name: lib.nameValuePair "Switcher.${name}"
    ) cfg.settings;
  };
}
