{
  pkgs,
  lib,
  inputs,
  ...
}:
let
  felis = inputs.felis.packages.${pkgs.stdenv.hostPlatform.system}.felis;
  pick-session = pkgs.writeShellApplication {
    name = "felis-pick-session";
    runtimeInputs = [
      felis
      pkgs.jq
      pkgs.fzf
      pkgs.perl
    ];
    runtimeEnv.SESSION_JQ_LIB = ./jq;
    text = builtins.readFile ./pick-session.sh;
  };
  pick-waiting = pkgs.writeShellApplication {
    name = "felis-pick-waiting";
    runtimeInputs = [
      felis
      pkgs.jq
      pkgs.fzf
      pkgs.perl
    ];
    runtimeEnv.SESSION_JQ_LIB = ./jq;
    text = builtins.readFile ./pick-waiting.sh;
  };
  new-session = pkgs.writeShellApplication {
    name = "felis-new-session";
    runtimeInputs = [ felis ];
    text = builtins.readFile ./new-session.sh;
  };
  open-session = pkgs.writeShellApplication {
    name = "felis-open-session";
    runtimeInputs = [
      felis
      pkgs.felis-tui
    ];
    text = builtins.readFile ./open-session.sh;
  };
  open-repository = pkgs.writeShellApplication {
    name = "felis-open-repository";
    runtimeInputs = [
      felis
      open-session
      pkgs.jq
    ];
    text = builtins.readFile ./open-repository.sh;
  };
  attach-session = pkgs.writeShellApplication {
    name = "felis-attach-session";
    runtimeInputs = [
      felis
      open-session
      pkgs.jq
      pkgs.fzf
      pkgs.perl
    ];
    runtimeEnv.SESSION_JQ_LIB = ./jq;
    text = builtins.readFile ./attach-session.sh;
  };
in
{
  imports = [ inputs.felis.homeManagerModules.felis ];

  targets.darwin.defaults."com.natsukium.felis" = {
    AppleFontSmoothing = 0;
  };

  home.packages = [
    attach-session
    open-repository
    pkgs.felis-tui
  ];

  xdg.configFile."felis-tui/config.toml".source =
    (pkgs.formats.toml { }).generate "felis-tui-config.toml"
      { status_line = false; };

  programs.felis = {
    enable = true;
    package = felis;
    settings = {
      font = {
        family = "Firge35Nerd Console";
        size_px = 20;
      };
      window.opacity = 0.8;
      clipboard.osc_52 = "system";
      cursor = {
        color = "#EDE7F7";
        blink = "never";
      };
      keymap = {
        "¥" = {
          kind = "send_string";
          text = "\\";
          escapes = "none";
        };
        "f15" = {
          kind = "pipe";
          source = "last_command";
          target = "clipboard";
        };
        "f16" = {
          kind = "run";
          command = [ (lib.getExe pick-waiting) ];
        };
        "f17" = {
          kind = "run";
          command = [ (lib.getExe pick-session) ];
        };
        "f18" = {
          kind = "run";
          background = true;
          command = [ (lib.getExe new-session) ];
        };
        "f19" = {
          kind = "switch_session";
          to = "next";
        };
        "f20" = {
          kind = "switch_session";
          to = "previous";
        };
      };
      theme = {
        # yuzu theme
        background = "#000000";
        foreground = "#EDE7F7";
        palette = {
          black = "#1E1B2B";
          red = "#D95C73";
          green = "#9FD6B7";
          yellow = "#F4D66A";
          blue = "#5E9BEB";
          magenta = "#C27AE8";
          cyan = "#77D6E6";
          white = "#EDE7F7";
          bright_black = "#726A94";
          bright_red = "#D95C73";
          bright_green = "#9FD6B7";
          bright_yellow = "#F4D66A";
          bright_blue = "#5E9BEB";
          bright_magenta = "#C27AE8";
          bright_cyan = "#77D6E6";
          bright_white = "#FFFDFE";
        };
      };
    };
  };
}
