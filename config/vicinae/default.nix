{ inputs, ... }:
{
  imports = [ inputs.vicinae.homeManagerModules.default ];

  programs.vicinae = {
    enable = true;
    launchd = {
      enable = true;
      autoStart = true;
    };
    settings = {
      global_shortcuts.toggle = "cmd+r";
      telemetry.system_info = false;
    };
  };
}
