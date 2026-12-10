{
  config,
  lib,
  pkgs,
  ...
}:
let
  omniwmctl = lib.getExe' pkgs.omniwm "omniwmctl";
  gather = pkgs.writeShellApplication {
    name = "omniwm-gather";
    runtimeInputs = [ pkgs.deno ];
    text = ''
      OMNIWMCTL=${omniwmctl} exec deno run --quiet --no-config \
        --allow-env=OMNIWMCTL --allow-run=${omniwmctl} ${./gather.ts} "$@"
    '';
  };
in
{
  config = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    home.packages = [ gather ];

    xdg.configFile."omniwm/shell/island".source = ./shell/island;

    # The Settings window writes through this link, so changes made there land in the repository instead of being overwritten by the next switch.
    xdg.configFile."omniwm/settings.luau".source =
      "${config.my.dotfilesDir}/config/omniwm/settings.luau" |> config.lib.file.mkOutOfStoreSymlink;

    home.activation.omniwmShellFonts =
      let
        fonts = [
          "${pkgs.nur.firge-nerd}/share/fonts/FirgeNerd/Firge35NerdConsole-Regular.ttf"
          "${pkgs.nerd-fonts.symbols-only}/share/fonts/truetype/NerdFonts/Symbols/SymbolsNerdFontMono-Regular.ttf"
        ];
      in
      lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        dir=${lib.escapeShellArg "${config.xdg.configHome}/omniwm/shell/fonts"}
        run mkdir -p "$dir"
        for font in ${lib.escapeShellArgs fonts}; do
          run rm -f "$dir/$(basename "$font")"
          run install -m 0644 "$font" "$dir/"
        done
      '';

    programs.omniwm.enable = true;
  };
}
