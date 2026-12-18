{ ... }:
{
  system = {
    activationScripts.postActivation.text = ''
      mdutil -a -i off >/dev/null
    '';
    defaults = {
      CustomUserPreferences = {
        "com.apple.Spotlight" = {
          orderedItems = [
            {
              enabled = false;
              name = "PDF";
            }
            {
              enabled = false;
              name = "MENU_SPOTLIGHT_SUGGESTIONS";
            }
            {
              enabled = false;
              name = "BOOKMARKS";
            }
            {
              enabled = true;
              name = "APPLICATIONS";
            }
            {
              enabled = false;
              name = "EVENT_TODO";
            }
            {
              enabled = false;
              name = "SYSTEM_PREFS";
            }
            {
              enabled = false;
              name = "SPREADSHEETS";
            }
            {
              enabled = false;
              name = "MENU_OTHER";
            }
            {
              enabled = false;
              name = "TIPS";
            }
            {
              enabled = false;
              name = "DIRECTORIES";
            }
            {
              enabled = false;
              name = "FONTS";
            }
            {
              enabled = false;
              name = "PRESENTATIONS";
            }
            {
              enabled = false;
              name = "MUSIC";
            }
            {
              enabled = false;
              name = "MOVIES";
            }
            {
              enabled = false;
              name = "MESSAGES";
            }
            {
              enabled = false;
              name = "IMAGES";
            }
            {
              enabled = false;
              name = "MENU_EXPRESSION";
            }
            {
              enabled = false;
              name = "DOCUMENTS";
            }
            {
              enabled = false;
              name = "MENU_DEFINITION";
            }
            {
              enabled = false;
              name = "MENU_CONVERSION";
            }
            {
              enabled = false;
              name = "CONTACT";
            }
          ];
        };
      };
    };
  };
}
