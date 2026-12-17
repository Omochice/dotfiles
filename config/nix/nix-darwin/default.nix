{ pkgs, specialArgs, ... }:
let
  inherit (specialArgs) user home;
in
{
  imports = [
    ../modules/darwin/default.nix
    ../applications/spotlight.nix
    ../applications/macskk
    ../applications/homebrew.nix
  ];
  nix = {
    # Auto upgrade nix package and the daemon service.
    enable = true;
    package = pkgs.nix;
    optimise.automatic = true;
    gc = {
      automatic = true;
      interval = {
        Weekday = 2;
        Hour = 2;
        Minute = 0;
      };
      options = "--delete-older-than 14d";
    };
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
        "pipe-operators"
      ];
      accept-flake-config = true;
      max-jobs = 8;
      trusted-users = [
        "root"
        user
      ];
      substituters = [
        "https://omochice.cachix.org"
        "https://cache.numtide.com"
        "https://cclens.cachix.org"
        "https://nix-cache.natsukium.com"
        "https://eval-exec.cachix.org"
        "https://vicinae.cachix.org"
      ];
      trusted-public-keys = [
        "omochice.cachix.org-1:d+cdfbGVPgtxxdGSkGf3hhaCdfziMtZ6FSHUWxwUTo8="
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        "cclens.cachix.org-1:0QUNU6PuVyf+yXOvg3n1rd3FksBoB3s3/Jty50iKRNQ="
        "niks3-1:SoIFTPtiPoCW3/OzUkIBKlLG5znMZfbihlr11XAOles="
        "eval-exec.cachix.org-1:xvopUI7X7+Vt1gaSsWJ0PQFPP66vs8v5iIaz6boxf64="
        "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc="
      ];
    };
  };
  # The platform the configuration will be used on.
  nixpkgs = {
    hostPlatform = "aarch64-darwin";
    config = {
      allowUnfree = true;
    };
  };
  security.pam.services.sudo_local.touchIdAuth = true;
  security.pki.caCertificateBlacklist = [
    "Comodo AAA Services root"
    "emSign Root CA - G1"
  ];
  users = {
    users.${user} = {
      inherit home;
      uid = pkgs.lib.mkDefault 501;
      shell = pkgs.fish;
      packages = with pkgs; [
        go-ios
      ];
    };
    knownUsers = [ user ];
  };
  programs.fish.enable = true;
  system = {
    # Used for backwards compatibility, please read the changelog before changing.
    # $ darwin-rebuild changelog
    stateVersion = 5;
    primaryUser = user;
    defaults = {
      # keep-sorted start block=yes case=no
      CustomUserPreferences."com.apple.desktopservices".DSDontWriteNetworkStores = true;
      CustomUserPreferences."com.apple.desktopservices".DSDontWriteUSBStores = true;
      CustomUserPreferences."com.apple.digihub"."com.apple.digihub.cd.music.appeared".action = 1;
      CustomUserPreferences."com.apple.digihub"."com.apple.digihub.cd.picture.appeared".action = 1;
      CustomUserPreferences."com.apple.digihub"."com.apple.digihub.dvd.video.appeared".action = 1;
      CustomUserPreferences."com.apple.PowerChime".ChimeOnAllHardware = false;
      CustomUserPreferences."com.apple.PowerChime".ChimeOnNoHardware = true;
      # The domain is "com.apple.symbolichotkeys"; writing to a bare
      # "symbolichotkeys" only creates a preferences file nothing reads, which
      # left these declarations inert.
      CustomUserPreferences."com.apple.symbolichotkeys".AppleSymbolicHotKeys =
        import ../system/darwin/symbolic-hotkeys.nix;
      dock.autohide = true;
      dock.mineffect = "scale";
      dock.no-bouncing = true;
      dock.orientation = "left";
      dock.tilesize = 48;
      finder.AppleShowAllExtensions = true;
      finder.AppleShowAllFiles = true;
      finder.ShowPathbar = true;
      finder.ShowStatusBar = true;
      NSGlobalDomain."com.apple.keyboard.fnState" = true;
      NSGlobalDomain."com.apple.sound.beep.volume" = 0.0;
      NSGlobalDomain._HIHideMenuBar = true;
      NSGlobalDomain.AppleActionOnDoubleClick = "None";
      NSGlobalDomain.AppleMenuBarVisibleInFullscreen = false;
      NSGlobalDomain.AppleMiniaturizeOnDoubleClick = false;
      NSGlobalDomain.AppleShowAllExtensions = true;
      NSGlobalDomain.AppleShowAllFiles = true;
      NSGlobalDomain.InitialKeyRepeat = 25;
      NSGlobalDomain.KeyRepeat = 2;
      NSGlobalDomain.SLSMenuBarUseBlurredAppearance = true;
      spaces.spans-displays = false;
      trackpad.Clicking = true;
      trackpad.ForceClick = false;
      trackpad.TrackpadMomentumScroll = true;
      universalaccess.reduceMotion = false;
      WindowManager.EnableStandardClickToShowDesktop = false;
      WindowManager.HideDesktop = false;
      # keep-sorted end
    };
  };
}
