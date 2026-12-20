{
  lib,
  pkgs,
  ...
}:
let
  extension = slug: {
    installation_mode = "force_installed";
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
  };

  # toolbar widget ids of the extensions in ExtensionSettings
  extensionActions = [
    "ublock0_raymondhill_net-browser-action"
    "sponsorblocker_ajay_app-browser-action"
    "dearrow_ajay_app-browser-action"
    "canvasblocker_kkapsner_de-browser-action"
    "_b86e4813-687a-43e6-ab65-0bde4ab75758_-browser-action"
    "keepassxc-browser_keepassxc_org-browser-action"
  ];
in
{
  programs.firefox = {
    enable = true;
    # macOS: app from the brew cask; Linux: autoconfig binds Ctrl+/ to tab search
    package =
      if pkgs.stdenv.hostPlatform.isDarwin then
        null
      else
        pkgs.firefox.override {
          # interpolated, otherwise the path is not copied to the store
          extraPrefsFiles = [ "${./firefox-autoconfig.js}" ];
        };
    configPath = lib.mkIf pkgs.stdenv.hostPlatform.isLinux ".mozilla/firefox";

    nativeMessagingHosts = [ pkgs.keepassxc ];

    policies = {
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      DisablePocket = true;
      DisableFeedbackCommands = true;
      DisableFormHistory = true;
      DontCheckDefaultBrowser = true;
      NoDefaultBookmarks = true;
      OfferToSaveLogins = false;
      PasswordManagerEnabled = false;
      AutofillAddressEnabled = false;
      AutofillCreditCardEnabled = false;
      SearchSuggestEnabled = false;
      HttpsOnlyMode = "enabled";

      EnableTrackingProtection = {
        Value = true;
        Cryptomining = true;
        Fingerprinting = true;
        EmailTracking = true;
      };

      FirefoxHome = {
        SponsoredTopSites = false;
        SponsoredPocket = false;
        Pocket = false;
        Snippets = false;
      };

      FirefoxSuggest = {
        WebSuggestions = false;
        SponsoredSuggestions = false;
        ImproveSuggest = false;
      };

      UserMessaging = {
        ExtensionRecommendations = false;
        FeatureRecommendations = false;
        MoreFromMozilla = false;
        SkipOnboarding = true;
      };

      ExtensionSettings = {
        "uBlock0@raymondhill.net" = extension "ublock-origin";
        "sponsorBlocker@ajay.app" = extension "sponsorblock";
        "deArrow@ajay.app" = extension "dearrow";
        "CanvasBlocker@kkapsner.de" = extension "canvasblocker";
        "{b86e4813-687a-43e6-ab65-0bde4ab75758}" = extension "localcdn-fork-of-decentraleyes";
        "keepassxc-browser@keepassxc.org" = extension "keepassxc-browser";
      };
    };

    profiles.default = {
      isDefault = true;

      # needed for stylix's Firefox Color settings
      extensions.force = true;

      # sidebar.visibility alone doesn't hide it: it comes back from window state
      userChrome = ''
        #sidebar-container,
        #sidebar-launcher-splitter {
          display: none !important;
        }
      '';

      search = {
        default = "ddg";
        force = true;
      };

      settings = {
        "browser.contentblocking.category" = "strict";
        "privacy.globalprivacycontrol.enabled" = true;
        "privacy.fingerprintingProtection" = true;

        "privacy.sanitize.sanitizeOnShutdown" = false;
        "browser.startup.page" = 3;

        "network.prefetch-next" = false;
        "network.dns.disablePrefetch" = true;
        "network.predictor.enabled" = false;
        "network.http.speculative-parallel-limit" = 0;
        "browser.urlbar.speculativeConnect.enabled" = false;
        "browser.places.speculativeConnect.enabled" = false;
        "browser.send_pings" = false;

        "network.http.referer.XOriginTrimmingPolicy" = 2;

        # WebRTC must not leak the real IP behind the VPN
        "media.peerconnection.ice.default_address_only" = true;

        "browser.safebrowsing.downloads.remote.enabled" = false;

        "browser.ml.enable" = false;
        "browser.ml.chat.enabled" = false;

        "browser.newtabpage.activity-stream.showSponsored" = false;
        "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
        "browser.urlbar.suggest.quicksuggest.sponsored" = false;
        "browser.urlbar.suggest.quicksuggest.nonsponsored" = false;

        "sidebar.revamp" = true;
        "sidebar.verticalTabs" = true;
        # no tab strip at all: tabs via "Search and manage tabs"
        "sidebar.visibility" = "hide-sidebar";
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
        "browser.aboutConfig.showWarning" = false;

        # in user.js: manual toolbar changes reset on restart
        "browser.uiCustomization.state" = builtins.toJSON {
          placements = {
            widget-overflow-fixed-list = [ ];
            unified-extensions-area = extensionActions;
            nav-bar = [
              "alltabs-button"
              "back-button"
              "forward-button"
              "stop-reload-button"
              "urlbar-container"
              "vertical-spacer"
              "unified-extensions-button"
            ];
            toolbar-menubar = [ "menubar-items" ];
            TabsToolbar = [ ];
            vertical-tabs = [ "tabbrowser-tabs" ];
            PersonalToolbar = [ "personal-bookmarks" ];
          };
          seen = [
            "developer-button"
            "screenshot-button"
            "reset-pbm-toolbar-button"
            "smartwindow-group-tabs-button"
            "ai-window-toggle"
          ]
          ++ extensionActions;
          dirtyAreaCache = [
            "nav-bar"
            "TabsToolbar"
            "vertical-tabs"
            "PersonalToolbar"
            "unified-extensions-area"
            "toolbar-menubar"
          ];
          currentVersion = 28;
          newElementCount = 0;
        };
      };
    };
  };

  stylix.targets.firefox = {
    profileNames = [ "default" ];
    colorTheme.enable = true;
  };
}
