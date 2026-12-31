{ ... }:
{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      upgrade = true;
    };
    taps = [
      {
        name = "arto-app/tap";
        trusted = true;
      }
    ];
    brews = [
      # keep-sorted start
      "aqua"
      "cmake"
      "colima"
      "gettext"
      "libtool"
      "ninja"
      "pkg-config"
      # keep-sorted end
    ];
    casks = [
      # keep-sorted start block=yes
      "android-studio"
      "bettercmdtab"
      "crystalfetch"
      "discord"
      "google-chrome"
      "google-chrome@beta"
      "google-chrome@canary"
      "mtgto/macskk/macskk"
      "obs"
      "scroll-reverser"
      "shottr"
      "slack"
      "stencil-tern"
      "utm"
      "visual-studio-code"
      "vivaldi"
      "vysor"
      "windows-app"
      "wireshark-app"
      "xcodes-app"
      "zen"
      {
        name = "arto-app/tap/arto";
      }
      {
        name = "karabiner-elements";
        greedy = true;
      }
      {
        name = "tailscale-app";
        greedy = true;
      }
      {
        name = "wezterm@nightly";
        greedy = true;
      }
      {
        name = "zoom";
        greedy = true;
      }
      # keep-sorted end
    ];
  };
}
