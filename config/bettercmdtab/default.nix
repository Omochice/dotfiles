{
  programs.my-bettercmdtab = {
    enable = true;
    settings = {
      appExceptions = [
        {
          bundleID = "com.apple.finder";
          hide = "whenNoWindows";
          ignore = "never";
        }
      ];
      displayMode = "mouseCursor";
      layoutMode = "iconDock";
      showWindowStatusIcons = false;
    };
  };
}
