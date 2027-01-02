{ pkgs, lib, ... }:

# Declarative settings for the Firefox Flatpak (org.mozilla.firefox).
# lock:    always this value, greyed out in Firefox's settings
# default: starting value for new profiles, Firefox may change it afterwards
let
  lock = Value: { inherit Value; Status = "locked"; };
  default = Value: { inherit Value; Status = "default"; };

  # Fills the palette's colours and fonts into the stylesheets
  inherit (import ./themes/gruvbox/palette.nix { inherit lib; }) render;
  css = name: pkgs.writeText name (render (./firefox + "/${name}"));

  amo = slug: {
    installation_mode = "force_installed";
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
  };

  sidebery = "{3c078156-979c-498b-8990-85f7987dd929}";
  bitwarden = "{446900e4-71c2-419f-a6a7-df9c091e268b}";
  lainTheme = "{c0fd9a39-bb96-4d55-a94e-25841d1d674a}";
  buster = "{e58d3966-3d76-4cd9-8552-1582fbc800c1}";

  policies = {
    ExtensionSettings = {
      "uBlock0@raymondhill.net" = amo "ublock-origin";
      "jid1-MnnxcxisBPnSXQ@jetpack" = amo "privacy-badger17";
      "${bitwarden}" = amo "bitwarden-password-manager";
      "${sidebery}" = amo "sidebery";
      "${lainTheme}".installation_mode = "blocked"; # previous theme; this uninstalls it
      "sponsorBlocker@ajay.app" = amo "sponsorblock";
      "@testpilot-containers" = amo "multi-account-containers";
      "clipper@obsidian.md" = amo "web-clipper-obsidian";
      "CookieAutoDelete@kennydo.com" = amo "cookie-autodelete";
      "extension@one-tab.com" = amo "onetab";
      "${buster}" = amo "buster-captcha-solver";
    };

    FirefoxHome = {
      Search = true;
      TopSites = true;
      SponsoredTopSites = false;
      Highlights = false;
      Pocket = false;
      SponsoredPocket = false;
      Snippets = false;
      Locked = true;
    };

    # Enhanced Tracking Protection: Strict
    EnableTrackingProtection = {
      Category = "strict";
      Locked = true;
    };

    # Blocks every AI feature, including translations
    AIControls.Default = {
      Value = "blocked";
      Locked = true;
    };

    SearchEngines.Default = "Google";

    # --- hardening ---
    # Always try HTTPS; HTTP-only sites show a warning you can click through
    HttpsOnlyMode = "enabled";
    DisableTelemetry = true;
    DisableFirefoxStudies = true;
    # Sites can't ask to send notifications
    Permissions.Notifications = {
      BlockNewRequests = true;
      Locked = true;
    };

    Preferences = {
      # address bar suggestions
      "browser.urlbar.suggest.engines" = lock false;
      "browser.urlbar.suggest.history" = lock false;
      "browser.urlbar.suggest.quickactions" = lock false;
      "browser.urlbar.suggest.quicksuggest.all" = lock false;
      "browser.urlbar.suggest.quicksuggest.sponsored" = lock false;
      "browser.urlbar.suggest.recentsearches" = lock false;
      "browser.urlbar.suggest.topsites" = lock false;
      "browser.urlbar.suggest.trending" = lock false;
      "browser.urlbar.quicksuggest.online.enabled" = lock false;
      "browser.urlbar.showSearchSuggestionsFirst" = lock false;

      # passwords and autofill (Bitwarden handles these)
      "signon.rememberSignons" = lock false;
      "signon.autofillForms" = lock false;
      "signon.generation.enabled" = lock false;
      "extensions.formautofill.addresses.enabled" = lock false;
      "extensions.formautofill.creditCards.enabled" = lock false;
      "extensions.formautofill.creditCards.cvv.enabled" = lock false;

      # AI prefs that AIControls doesn't cover
      "browser.tabs.groups.smart.enabled" = lock false;
      "browser.smartwindow.memories.generateFromConversation" = lock false;
      "browser.smartwindow.memories.generateFromHistory" = lock false;
      "extensions.ml.enabled" = lock false;

      # no prefetching
      "network.dns.disablePrefetch" = lock true;
      "network.prefetch-next" = lock false;
      "network.http.speculative-parallel-limit" = lock 0;

      # hardening
      "privacy.globalprivacycontrol.enabled" = lock true;
      "network.IDN_show_punycode" = lock true; # exposes lookalike domains
      "network.http.referer.XOriginTrimmingPolicy" = lock 2; # other sites only see the domain you came from
      "media.peerconnection.ice.default_address_only" = lock true; # fewer WebRTC IP leaks
      "pdfjs.enableScripting" = lock false; # no JavaScript in PDFs
      "security.tls.enable_0rtt_data" = lock false;
      "browser.crashReports.unsubmittedCheck.autoSubmit2" = lock false;

      # new tab page
      "browser.newtabpage.activity-stream.showWeather" = lock false;
      "browser.newtabpage.activity-stream.showSponsored" = lock false;
      "browser.newtabpage.activity-stream.showSponsoredTopSites" = lock false;
      "browser.newtabpage.activity-stream.feeds.section.topstories" = lock false;
      "browser.newtabpage.activity-stream.widgets.sportsWidget.enabled" = lock false;
      "browser.newtabpage.activity-stream.widgets.system.sportsWidget.enabled" = lock false;

      # appearance
      "toolkit.legacyUserProfileCustomizations.stylesheets" = lock true;
      "browser.toolbars.bookmarks.visibility" = lock "always";
      "extensions.activeThemeID" = default "firefox-compact-dark@mozilla.org"; # recoloured by userChrome.css

      # sidebar: Sidebery open, Firefox's own launcher hidden
      "sidebar.visibility" = default "hide-on-close";
      "sidebar.main.tools" = default "opentabs,bookmarks,aichat,history,syncedtabs,passwords,${sidebery},${bitwarden}";
      "sidebar.backupState" = default (builtins.toJSON {
        command = "_3c078156-979c-498b-8990-85f7987dd929_-sidebar-action";
        panelOpen = true;
        panelWidth = 200;
        bookmarksExpandedFolders = [ ];
        launcherWidth = 0;
        launcherExpanded = false;
        userLauncherVisible = false;
      });

      # toolbar button layout, exported from about:config
      "browser.uiCustomization.state" = default (lib.fileContents ./firefox/toolbar-layout.json);
    };
  };

  # Firefox rejects font.* in policies, so these go in a system prefs file.
  # Not the desktop's pixel font: pages use any size, and it only suits a few.
  fontPrefs = pkgs.writeText "firefox-fonts.js" ''
    pref("font.name.monospace.x-western", "JetBrainsMono Nerd Font", locked);
    pref("font.name.sans-serif.x-western", "JetBrainsMono Nerd Font", locked);
    pref("font.name.serif.x-western", "JetBrainsMono Nerd Font", locked);
  '';

  policiesJson = pkgs.writeText "firefox-policies.json" (builtins.toJSON { inherit policies; });
in
{
  system.activationScripts.firefoxFlatpakPolicies = ''
    install -Dm644 ${policiesJson} /var/lib/flatpak/extension/org.mozilla.firefox.systemconfig/x86_64/stable/policies/policies.json
    install -Dm644 ${fontPrefs} /var/lib/flatpak/extension/org.mozilla.firefox.systemconfig/x86_64/stable/defaults/pref/nixos-fonts.js

    for profileDir in /home/swiftie/.var/app/org.mozilla.firefox/config/mozilla/firefox/*.default*; do
      if [ -d "$profileDir" ]; then
        install -d -o swiftie -g users -m 0755 "$profileDir/chrome"
        install -o swiftie -g users -m 0644 ${css "userChrome.css"} "$profileDir/chrome/userChrome.css"
        install -o swiftie -g users -m 0644 ${css "userContent.css"} "$profileDir/chrome/userContent.css"
      fi
    done

    if [ -d /home/swiftie/.var/app/org.mozilla.firefox/config ]; then
      install -o swiftie -g users -m 0644 ${css "sidebery-sidebar.css"} /home/swiftie/.var/app/org.mozilla.firefox/config/sidebery-sidebar.css
    fi
  '';
}
