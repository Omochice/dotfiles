{
  pkgs,
  inputs,
  ...
}:
{
  imports = [ inputs.neru.homeManagerModules.default ];

  services.neru = {
    enable = true;
    package = inputs.neru.packages.${pkgs.stdenv.hostPlatform.system}.default;
    settings = {
      hotkeys = {
        "Primary+Shift+E" = "hints";
        "Primary+Shift+Space" = "hints --action left_click";
      };
      scroll.invert_scroll = true;
    };
  };
}
