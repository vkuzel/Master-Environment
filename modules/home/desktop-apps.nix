{ lib, pkgs, ... }:

let
  sweetHome3dMcpPlugin = pkgs.fetchurl {
    url = "https://github.com/grimashevich/sweethome3d-mcp-server/releases/download/v1.3.0/sh3d-mcp-plugin-1.3.0.sh3p";
    hash = "sha256-8VJOThGX7HhfHKwUfFu5uW+0ThZn84breKdQ+96Op48=";
  };
in
{
  programs.firefox = {
    enable = true;
    package = pkgs.firefox-devedition;
    policies = {
      DisableTelemetry = true;
      DisablePocket = true;
      PasswordManagerEnabled = false;
      OfferToSaveLogins = false;
      AutofillCreditCardEnabled = false;
      AutofillAddressEnabled = false;
      DisableFormHistory = true;
      Permissions = {
        Location = {
          BlockNewRequests = true;
          Locked = true;
        };
      };
      Homepage = {
        URL = "about:blank";
        StartPage = "homepage";
        Locked = true;
      };
      NewTabPage = false;
      FirefoxSuggest = {
        OnlineEnabled = false;
        Locked = true;
      };

      Preferences = {
        "browser.translations.automaticallyPopup" = {
          Value = false;
          Status = "locked";
        };
      };

      ExtensionSettings = {
        # uBlock Origin
        "uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "normal_installed";
        };
        # Unhook - Remove YouTube Recommended & Shorts
        "myallychou@gmail.com" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/youtube-recommended-videos/latest.xpi";
          installation_mode = "normal_installed";
        };
        # Startpage - Private Search Engine
        "{20fc2e06-e3e4-4b2b-812b-ab431220cada}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/startpage-private-search/latest.xpi";
          installation_mode = "normal_installed";
        };
      };
    };
  };

  # Pin following mime types to Firefox to prevent other applications from taking over
  xdg.mimeApps =
    let
      browserMimeTypes = [
        "text/html"
        "text/xml"
        "application/xhtml+xml"
        "application/xml"
        "application/rss+xml"
        "application/rdf+xml"
        "application/pdf"
        "image/gif"
        "image/jpeg"
        "image/png"
        "image/webp"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
      ];
      pinnedToFirefox = lib.genAttrs browserMimeTypes (_: [ "firefox-devedition.desktop" ]);
    in
    {
      enable = true;
      associations.added = pinnedToFirefox;
      defaultApplications = pinnedToFirefox;
    };

  programs.google-chrome = {
    enable = true;
    commandLineArgs = [ "--no-default-browser-check" ];
  };

  programs.thunderbird = {
    enable = true;
    profiles.default.isDefault = true;
  };

  home.file.".eteks/sweethome3d/plugins/sh3d-mcp-plugin-1.3.0.sh3p".source =
    sweetHome3dMcpPlugin;

  home.packages = with pkgs; [
    gimp3
    libreoffice
    rhythmbox # iPod shuffle
    signal-desktop
    simple-scan
    (sweethome3d.application.overrideAttrs (old: {
      postInstall = (old.postInstall or "") + ''
        substituteInPlace $out/bin/sweethome3d \
          --replace-fail "-Dsun.java2d.opengl=true" \
          "-Dsun.java2d.opengl=true -Dcom.eteks.sweethome3d.j3d.useOffScreen3DView=true"
        wrapProgram $out/bin/sweethome3d \
          --set _JAVA_AWT_WM_NONREPARENTING 1
      '';
    }))
    transmission_4
  ];

  xdg.desktopEntries.blank-box = {
    name = "Blank Box";
    exec = "${pkgs.masterEnvironmentScripts.blank-box}/bin/blank-box";
    terminal = false;
    categories = [ "Utility" ];
    settings.StartupNotify = "false";
  };

  xdg.desktopEntries.matrix-box = {
    name = "Matrix Box";
    exec = "${pkgs.foot}/bin/foot --title=Matrix-Box --override=colors.background=000000 -e ${pkgs.cmatrix}/bin/cmatrix -u 9";
    terminal = false;
    categories = [ "Utility" ];
    settings.StartupNotify = "false";
  };

  xdg.configFile."app-launcher/apps.yaml".source = desktop-apps/apps.yaml;
}
