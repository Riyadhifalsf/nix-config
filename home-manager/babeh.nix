{
  lib,
  pkgs,
  ...
}:
let
  bluemanWithTrayPopup = pkgs.blueman.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ../patches/blueman-left-click-opens-menu.patch ];
  });
in {
  # Keep the KDE hot-corner setting persistent across rebuilds. Only the
  # top-left screen edge is disabled; the other screen edges stay untouched.
  home.activation.disableKWinTopLeftScreenEdge = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file kwinrc --group ElectricBorders --key TopLeft 0 --type int
  '';

  # Use the slightly larger custom Konsole profile by default.
  home.activation.setKonsoleDefaultProfile = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile "Babeh.profile"
  '';

  # Home Manager runs as part of `nixos-rebuild switch`. A leftover
  # "<file>.hm-backup" from an earlier switch makes checkLinkTargets abort
  # ("would be clobbered by backing up") and leaves the whole generation
  # unapplied, so move stale backups aside (never delete them) before it runs.
  home.activation.moveStaleHomeManagerBackups = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
    stamp="$(date +%Y%m%d-%H%M%S)"
    {
      ${pkgs.findutils}/bin/find "$HOME" -maxdepth 1 -name '*.hm-backup' -print0
      ${pkgs.findutils}/bin/find "$HOME/.config" "$HOME/.local/share" -maxdepth 4 -name '*.hm-backup' -print0 2>/dev/null
    } | while IFS= read -r -d "" backup; do
      original="''${backup%.hm-backup}"
      if [ -e "$original" ] && [ ! -L "$original" ]; then
        mv "$backup" "$backup.$stamp"
      fi
    done
  '';

  # Migrate the user's GNOME keyboard workflow to KDE Plasma.
  # Keep three workspaces and use Meta (Super) shortcuts consistently.
  home.activation.migrateGnomeShortcutsToPlasma = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    KWRITE="${pkgs.kdePackages.kconfig}/bin/kwriteconfig6"
    SHORTCUTS="$HOME/.config/kglobalshortcutsrc"

    "$KWRITE" --file kwinrc --group Desktops --key Number 3 --type int

    # Window management and application/window switching.
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Window Close" "Meta+Q,Alt+F4,Close Window"
    # Keep Super+Q dedicated to closing the active window; disable the activity-switcher binding.
    "$KWRITE" --file kglobalshortcutsrc --group plasmashell --key "manage activities" "none,Meta+Q,Show Activity Switcher"
    # Reserve Super+B exclusively for Firefox. Plasma stores this action
    # under several legacy groups, so clear every competing power-profile binding.
    for group in "Power Management" PowerDevil org_kde_powerdevil powerdevil; do
      "$KWRITE" --file kglobalshortcutsrc --group "$group" --key powerProfile "none,none,Switch Power Profile"
    done
    # Register Firefox directly in KDE's service-shortcut registry as well as
    # the desktop entry, so Meta+B launches Firefox rather than power profiles.
    "$KWRITE" --file kglobalshortcutsrc --group services --group babeh-shortcut-browser.desktop --key _launch "Meta+B,none,Firefox (Super+B)"
    "$KWRITE" --file kglobalshortcutsrc --group services --group babeh-shortcut-file-manager.desktop --key _launch "Meta+E,none,Dolphin (Super+E)"
    "$KWRITE" --file kglobalshortcutsrc --group services --group babeh-shortcut-terminal.desktop --key _launch "Meta+Return,none,Konsole (Super+Enter)"
    "$KWRITE" --file kglobalshortcutsrc --group services --group babeh-shortcut-settings.desktop --key _launch "Meta+I,none,System Settings (Super+I)"
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Window Minimize" "Meta+H,Meta+PgDown,Minimize Window"
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Window Maximize" "Meta+Up	Meta+Down,Meta+PgUp,Maximize Window"
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Window Quick Tile Bottom" "none,Meta+Down,Quick Tile Window to the Bottom"
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Show Desktop" "Meta+D,Meta+D,Peek at Desktop"
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Walk Through Windows" "Meta+Tab,Alt+Tab,Walk Through Windows"
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Walk Through Windows (Reverse)" "Meta+Shift+Tab,Alt+Shift+Tab,Walk Through Windows (Reverse)"
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Walk Through Windows of Current Application" "Meta+\`,Alt+\`,Walk Through Windows of Current Application"
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Walk Through Windows of Current Application (Reverse)" "Meta+~,Alt+~,Walk Through Windows of Current Application (Reverse)"

    # Workspace navigation and moving windows between workspaces.
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Switch One Desktop to the Left" "Meta+PgUp,Meta+Ctrl+Left,Switch One Desktop to the Left"
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Switch One Desktop to the Right" "Meta+PgDown,Meta+Ctrl+Right,Switch One Desktop to the Right"
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Window One Desktop to the Left" "Meta+Shift+PgUp,Meta+Ctrl+Shift+Left,Window One Desktop to the Left"
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Window One Desktop to the Right" "Meta+Shift+PgDown,Meta+Ctrl+Shift+Right,Window One Desktop to the Right"
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Switch to Desktop 1" "Meta+1,Ctrl+F1,Switch to Desktop 1"
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Switch to Desktop 2" "Meta+2,Ctrl+F2,Switch to Desktop 2"
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Switch to Desktop 3" "Meta+3,Ctrl+F3,Switch to Desktop 3"
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Window to Desktop 1" "Meta+Shift+1,none,Window to Desktop 1"
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Window to Desktop 2" "Meta+Shift+2,none,Window to Desktop 2"
    "$KWRITE" --file kglobalshortcutsrc --group kwin --key "Window to Desktop 3" "Meta+Shift+3,none,Window to Desktop 3"

    # Release Meta+1..3 from the task manager so workspace switching wins.
    for n in 1 2 3; do
      "$KWRITE" --file kglobalshortcutsrc --group plasmashell --key "activate task manager entry $n" "none,Meta+$n,Activate Task Manager Entry $n"
    done

    # Bind the VS Code launcher explicitly. Plasma 6 does not always activate
    # the legacy X-KDE-Shortcuts key from the desktop entry, so set it here too.
    "$KWRITE" --file kglobalshortcutsrc --group services --group babeh-shortcut-code.desktop --key _launch "Meta+C,none,Visual Studio Code (Super+C)"
    "$KWRITE" --file kglobalshortcutsrc --group services --group babeh-shortcut-opencode.desktop --key _launch "Meta+A,none,OpenCode (Super+A)"
    # Super+A belongs to OpenCode (as in GNOME), so release Plasma's default.
    "$KWRITE" --file kglobalshortcutsrc --group plasmashell --key "show-on-mouse-pos" "Meta+V,Meta+V,Show Clipboard Items at Mouse Position"
    "$KWRITE" --file kglobalshortcutsrc --group plasmashell --key "next activity" "none,none,Walk through activities"
    # Dolphin's own launcher defaults to Super+E; ours (dolphin --new-window) takes it.
    "$KWRITE" --file kglobalshortcutsrc --group services --group org.kde.dolphin.desktop --key _launch "none,Meta+E,Dolphin"

    # Rebuild KDE's service cache so the X-KDE-Shortcuts launchers register.
    /run/current-system/sw/bin/kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
  '';

  # KDE global shortcuts for the same app launchers used in GNOME.
  home.file = {
    # Slightly larger terminal text for comfortable reading.
    ".local/share/konsole/Babeh.profile".text = ''
      [General]
      Name=Babeh
      Parent=FALLBACK/

      [Appearance]
      Font=Hack,12,-1,5,50,0,0,0,0,0
    '';
    ".local/share/applications/babeh-shortcut-browser.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Web Browser (Super+B)
      Exec=firefox --new-window
      Icon=firefox
      NoDisplay=true
      X-KDE-Shortcuts=Meta+B
    '';
    ".local/share/applications/babeh-shortcut-file-manager.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=File Manager (Super+E)
      Exec=dolphin --new-window
      Icon=system-file-manager
      NoDisplay=true
      X-KDE-Shortcuts=Meta+E
    '';
    ".local/share/applications/babeh-shortcut-terminal.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Terminal (Super+Return)
      Exec=konsole
      Icon=utilities-terminal
      NoDisplay=true
      X-KDE-Shortcuts=Meta+Return
    '';
    ".local/share/applications/babeh-shortcut-settings.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=System Settings (Super+I)
      Exec=systemsettings
      Icon=preferences-system
      NoDisplay=true
      X-KDE-Shortcuts=Meta+I
    '';
    ".local/share/applications/babeh-shortcut-code.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Visual Studio Code (Super+C)
      Exec=code
      Icon=vscode
      NoDisplay=true
      X-KDE-Shortcuts=Meta+C
    '';
    ".local/share/applications/babeh-shortcut-opencode.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=OpenCode (Super+A)
      Exec=/home/babeh/.nix-profile/bin/appimage-run /home/babeh/Downloads/opencode-desktop-linux-x86_64.AppImage
      Icon=utilities-terminal
      NoDisplay=true
      X-KDE-Shortcuts=Meta+A
    '';
  };

  # Keep the macOS-style Plasma panel layout declarative and persistent.
  # The top bar shows a lean, evenly spaced macOS-like set of items; the
  # bottom dock keeps its original auto-hide dimensions.
  home.activation.restoreOriginalPlasmaPanelLayout = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    KWRITE="${pkgs.kdePackages.kconfig}/bin/kwriteconfig6"

    # Keep Plasma's keyboard layout list on US English only.
    "$KWRITE" --file kxkbrc --group Layout --key LayoutList us
    "$KWRITE" --file kxkbrc --group Layout --key DisplayNames \"\"
    "$KWRITE" --file kxkbrc --group Layout --key VariantList \"\"
    "$KWRITE" --file kxkbrc --group Layout --key Use true --type bool

    # Top panel applet order, macOS-like: launcher, window title, global menu,
    # spacer, tray, clock. The kimpanel pencil is gone.
    "$KWRITE" --file plasma-org.kde.plasma.desktop-appletsrc --group Containments --group 25 --group General --key AppletOrder '26;47;27;28;29;41'

    # macOS-like tray: only network, Bluetooth, volume and battery are shown.
    # Every other plasmoid is disabled (not merely hidden), so Plasma does not
    # draw the overflow chevron on the bar.
    "$KWRITE" --file plasma-org.kde.plasma.desktop-appletsrc --group Containments --group 30 --group General --key shownItems 'org.kde.plasma.networkmanagement,org.kde.plasma.bluetooth,org.kde.plasma.volume,org.kde.plasma.battery'
    "$KWRITE" --file plasma-org.kde.plasma.desktop-appletsrc --group Containments --group 30 --group General --key extraItems 'org.kde.plasma.networkmanagement,org.kde.plasma.bluetooth,org.kde.plasma.volume,org.kde.plasma.battery'
    "$KWRITE" --file plasma-org.kde.plasma.desktop-appletsrc --group Containments --group 30 --group General --key hiddenItems ""
    "$KWRITE" --file plasma-org.kde.plasma.desktop-appletsrc --group Containments --group 30 --group General --key knownItems 'org.kde.plasma.cameraindicator,org.kde.plasma.clipboard,org.kde.plasma.manage-inputmethod,org.kde.plasma.devicenotifier,org.kde.plasma.mediacontroller,org.kde.plasma.notifications,org.kde.plasma.bluetooth,org.kde.plasma.battery,org.kde.kscreen,org.kde.plasma.printmanager,org.kde.plasma.keyboardlayout,org.kde.plasma.brightness,org.kde.plasma.volume,org.kde.plasma.networkmanagement'

    # macOS shows the battery as an icon only, without a percentage badge.
    "$KWRITE" --file plasma-org.kde.plasma.desktop-appletsrc --group Containments --group 30 --group Applets --group 45 --group Configuration --group General --key showPercentage false --type bool

    # Clock: short time without seconds, date beside it, Inter Medium.
    # use24hFormat 1 follows the region (US -> 12-hour with AM/PM), matching
    # how macOS displays the menu-bar clock on this machine.
    CLOCK=(--file plasma-org.kde.plasma.desktop-appletsrc --group Containments --group 25 --group Applets --group 41 --group Configuration --group Appearance)
    "$KWRITE" "''${CLOCK[@]}" --key autoFontAndSize false --type bool
    "$KWRITE" "''${CLOCK[@]}" --key fontFamily Inter
    "$KWRITE" "''${CLOCK[@]}" --key fontSize 10 --type int
    "$KWRITE" "''${CLOCK[@]}" --key fontStyleName Medium
    "$KWRITE" "''${CLOCK[@]}" --key fontWeight 57 --type int
    "$KWRITE" "''${CLOCK[@]}" --key use24hFormat 1 --type uint
    "$KWRITE" "''${CLOCK[@]}" --key showSeconds 0 --type int
    "$KWRITE" "''${CLOCK[@]}" --key showDate true --type bool
    "$KWRITE" "''${CLOCK[@]}" --key dateFormat custom
    "$KWRITE" "''${CLOCK[@]}" --key customDateFormat 'ddd dd MMM'
    "$KWRITE" "''${CLOCK[@]}" --key dateDisplayFormat 1 --type int

    # Disable the Xwayland Video Bridge autostart entry and stop its tray icon.
    systemctl --user mask --now app-org.kde.xwaylandvideobridge@autostart.service >/dev/null 2>&1 || true

    # Keep a slim macOS-like top bar and the original bottom auto-hide dock.
    "$KWRITE" --file plasmashellrc --group PlasmaViews --group "Panel 25" --key floating 0 --type int
    "$KWRITE" --file plasmashellrc --group PlasmaViews --group "Panel 25" --key panelLengthMode 0 --type int
    "$KWRITE" --file plasmashellrc --group PlasmaViews --group "Panel 25" --key panelOpacity 2 --type int
    "$KWRITE" --file plasmashellrc --group PlasmaViews --group "Panel 25" --group Defaults --key thickness 28 --type int
    "$KWRITE" --file plasmashellrc --group PlasmaViews --group "Panel 50" --key floating 1 --type int
    "$KWRITE" --file plasmashellrc --group PlasmaViews --group "Panel 50" --key panelLengthMode 1 --type int
    "$KWRITE" --file plasmashellrc --group PlasmaViews --group "Panel 50" --key panelOpacity 2 --type int
    "$KWRITE" --file plasmashellrc --group PlasmaViews --group "Panel 50" --key panelVisibility 1 --type int
    "$KWRITE" --file plasmashellrc --group PlasmaViews --group "Panel 50" --group Defaults --key maxLength 520 --type int
    "$KWRITE" --file plasmashellrc --group PlasmaViews --group "Panel 50" --group Defaults --key minLength 520 --type int
    "$KWRITE" --file plasmashellrc --group PlasmaViews --group "Panel 50" --group Defaults --key offset 0 --type int
    "$KWRITE" --file plasmashellrc --group PlasmaViews --group "Panel 50" --group Defaults --key thickness 64 --type int
  '';

  # Keep KDE application chrome (window title, menus, toolbars and dialogs)
  # visually consistent with the Window Title panel widget: Inter 10.5 pt.
  home.activation.unifyDesktopFonts = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    FONT='Inter,10.5,-1,5,50,0,0,0,0,0'
    for key in font menuFont toolBarFont activeFont taskbarFont windowTitleFont smallestReadableFont; do
      ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file kdeglobals --group General --key "$key" "$FONT"
    done
  '';

  # Keep the Window Title plasmoid fallback behavior declarative. Unknown or
  # empty placeholders resolve to a readable fallback instead of leaking %a/%w/%q.
  home.file.".local/share/plasma/plasmoids/org.kde.windowtitle/contents/tools/Tools.js" = {
    source = ../patches/windowtitle/Tools.js;
  };

  # Slightly reduce only the notification bell icon in the system tray.
  home.file.".local/share/plasma/plasmoids/org.kde.plasma.notifications".source =
    ../patches/notifications-plasmoid;

  # Override the system Xwayland Video Bridge autostart entry.
  home.file.".config/autostart/org.kde.xwaylandvideobridge.desktop".text = ''
    [Desktop Entry]
    Hidden=true
  '';

  # Make the Window Title font size follow its configured fontSize setting.
  home.file.".local/share/plasma/plasmoids/org.kde.windowtitle/contents/ui/Title.qml" = {
    source = ../patches/windowtitle/Title.qml;
  };

  imports = [
    ../modules/programs/gpg-agent.nix
    ../modules/programs/zsh/zsh.nix
  ];

  # macOS Sequoia Dark appearance, managed declaratively by Home Manager.
  gtk = {
    enable = true;
    theme = {
      name = "WhiteSur-Dark";
      package = pkgs.whitesur-gtk-theme;
    };
    iconTheme = {
      name = "WhiteSur-Sequoia";
      package = pkgs.whitesur-icon-theme;
    };
    cursorTheme = {
      name = "Bibata-Modern-Ice";
      package = pkgs.bibata-cursors;
      size = 24;
    };
    font = {
      name = "Inter";
      size = 10.5;
    };
    # macOS-style traffic-light controls on the left side of GTK titlebars.
    gtk3.extraConfig.gtk-decoration-layout = "close,minimize,maximize:";
    gtk4.extraConfig.gtk-decoration-layout = "close,minimize,maximize:";
    gtk2.extraConfig = ''
      gtk-modules = appmenu-gtk-module
    '';
  };

  # Touchégg gestures: declarative trackpad configuration managed by Home Manager.
  # The NixOS daemon reads this user's config through HOME=/home/babeh.
  home.file.".config/touchegg/touchegg.conf".text = ''
    <touchégg>
      <settings>
        <property name="animation_delay">120</property>
        <property name="action_execute_threshold">15</property>
        <property name="color">auto</property>
        <property name="borderColor">auto</property>
      </settings>

      <application name="All">
        <!-- Three-finger gestures: desktop and Spaces. -->
        <gesture type="SWIPE" fingers="3" direction="DOWN">
          <action type="SHOW_DESKTOP"><animate>true</animate></action>
        </gesture>
        <gesture type="SWIPE" fingers="3" direction="LEFT">
          <action type="CHANGE_DESKTOP">
            <direction>next</direction><cyclic>false</cyclic>
            <animate>true</animate><animationPosition>auto</animationPosition>
          </action>
        </gesture>
        <gesture type="SWIPE" fingers="3" direction="RIGHT">
          <action type="CHANGE_DESKTOP">
            <direction>previous</direction><cyclic>false</cyclic>
            <animate>true</animate><animationPosition>auto</animationPosition>
          </action>
        </gesture>

        <!-- Four-finger gestures: Spaces and desktop controls. -->
        <gesture type="SWIPE" fingers="4" direction="DOWN">
          <action type="SHOW_DESKTOP"><animate>true</animate></action>
        </gesture>
        <gesture type="SWIPE" fingers="4" direction="LEFT">
          <action type="CHANGE_DESKTOP">
            <direction>next</direction><cyclic>false</cyclic>
            <animate>true</animate><animationPosition>auto</animationPosition>
          </action>
        </gesture>
        <gesture type="SWIPE" fingers="4" direction="RIGHT">
          <action type="CHANGE_DESKTOP">
            <direction>previous</direction><cyclic>false</cyclic>
            <animate>true</animate><animationPosition>auto</animationPosition>
          </action>
        </gesture>

        <!-- Pinch with two fingers controls app zoom. -->
        <gesture type="PINCH" fingers="2" direction="IN">
          <action type="SEND_KEYS">
            <repeat>true</repeat><modifiers>Control_L</modifiers>
            <keys>KP_Subtract</keys><decreaseKeys>KP_Add</decreaseKeys>
          </action>
        </gesture>
        <gesture type="PINCH" fingers="2" direction="OUT">
          <action type="SEND_KEYS">
            <repeat>true</repeat><modifiers>Control_L</modifiers>
            <keys>KP_Add</keys><decreaseKeys>KP_Subtract</decreaseKeys>
          </action>
        </gesture>

        <!-- Four-finger pinch opens the app launcher; spread shows the desktop. -->
        <gesture type="PINCH" fingers="4" direction="IN">
          <action type="SEND_KEYS">
            <repeat>false</repeat>
            <modifiers>Super_L</modifiers>
            <keys>R</keys>
            <on>end</on>
          </action>
        </gesture>
        <gesture type="PINCH" fingers="4" direction="OUT">
          <action type="SHOW_DESKTOP"><animate>true</animate></action>
        </gesture>
      </application>
    </touchégg>
  '';

  systemd.user.services.elixiroffice-update-check = {
    Unit = {
      Description = "Check GitHub for ElixirOffice updates";
      After = ["network-online.target"];
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${pkgs.callPackage ../packages/elixiroffice {}}/bin/elixiroffice-update --update";
    };
  };

  systemd.user.timers.elixiroffice-update-check = {
    Unit.Description = "Daily ElixirOffice update check";
    Timer = {
      OnCalendar = "daily";
      Persistent = true;
      RandomizedDelaySec = "30m";
    };
    Install.WantedBy = ["timers.target"];
  };

  # Start the patched Blueman tray via Home Manager. A left-click on its icon
  # opens the native device menu instead of launching the separate manager window.
  home.file.".local/bin/blueman-sequoia-applet" = {
    executable = true;
    source = pkgs.writeShellScript "blueman-sequoia-applet" ''
      export PATH="${bluemanWithTrayPopup}/bin:$PATH"
      exec ${bluemanWithTrayPopup}/bin/blueman-applet
    '';
  };
  home.file.".config/autostart/blueman.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Blueman Applet (managed by Home Manager)
    Hidden=true
  '';
  # Hide the NetworkManager tray applet; network connectivity remains active.
  home.file.".config/autostart/nm-applet.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=NetworkManager Applet
    Hidden=true
  '';
  home.file.".config/autostart/blueman-sequoia.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Blueman Bluetooth Menu
    Comment=Open the native Bluetooth device menu from the tray icon
    Exec=/home/babeh/.local/bin/blueman-sequoia-applet
    Hidden=true
  '';

  # Give the user hicolor overlay a real theme index so GTK prefers the
  # custom white battery SVGs over the packaged colored PNG/SVG variants.
  home.file.".local/share/icons/hicolor/index.theme".source = "${pkgs.hicolor-icon-theme}/share/icons/hicolor/index.theme";

  # Small overlay theme inherits every WhiteSur icon but overrides battery states in white.
  home.file.".local/share/icons/WhiteSur-Sequoia/index.theme".text = ''
    [Icon Theme]
    Name=WhiteSur-Sequoia
    Comment=WhiteSur Dark with monochrome white battery indicators
    Inherits=WhiteSur-dark,hicolor,breeze
    Directories=status/24,apps/scalable

    [status/24]
    Size=24
    Context=Status
    Type=Fixed

    [apps/scalable]
    Size=48
    Context=Applications
    Type=Scalable
    MinSize=16
    MaxSize=256
  '';

  # Monochrome battery states, matching the white Sequoia top-bar icon set.
  home.file = {
    ".local/share/icons/WhiteSur-Sequoia/status/24/telegram-panel.svg".source = ../assets/icons/WhiteSur-Sequoia/status/24/telegram-panel.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/telegram-attention-panel.svg".source = ../assets/icons/WhiteSur-Sequoia/status/24/telegram-attention-panel.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/telegram-mute-panel.svg".source = ../assets/icons/WhiteSur-Sequoia/status/24/telegram-mute-panel.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/org.telegram.desktop-symbolic.svg".source = ../assets/icons/WhiteSur-Sequoia/status/24/org.telegram.desktop-symbolic.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/org.telegram.desktop-attention-symbolic.svg".source = ../assets/icons/WhiteSur-Sequoia/status/24/org.telegram.desktop-attention-symbolic.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/org.telegram.desktop-mute-symbolic.svg".source = ../assets/icons/WhiteSur-Sequoia/status/24/org.telegram.desktop-mute-symbolic.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/blueman-active.svg".source = ../assets/icons/macos/bluetooth.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/blueman-disabled.svg".source = ../assets/icons/macos/bluetooth-disabled.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/blueman-active-symbolic.svg".source = ../assets/icons/macos/bluetooth.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/bluetooth-active.svg".source = ../assets/icons/macos/bluetooth.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/bluetooth-disabled.svg".source = ../assets/icons/macos/bluetooth-disabled.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/bluetooth-symbolic.svg".source = ../assets/icons/macos/bluetooth.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/audio-volume-high-symbolic.svg".source = ../assets/icons/macos/speaker-high.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/audio-volume-medium-symbolic.svg".source = ../assets/icons/macos/speaker-medium.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/audio-volume-low-symbolic.svg".source = ../assets/icons/macos/speaker-low.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/audio-volume-muted-symbolic.svg".source = ../assets/icons/macos/speaker-muted.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/klipper-symbolic.svg".source = ../assets/icons/macos/clipboard.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/notification-new-symbolic.svg".source = ../assets/icons/macos/bell.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/notification-symbolic.svg".source = ../assets/icons/macos/bell.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/notification-disabled-symbolic.svg".source = ../assets/icons/macos/bell-disabled.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/notification-disabled-new-symbolic.svg".source = ../assets/icons/macos/bell-disabled.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-000.svg".source = ../assets/icons/macos/battery-000.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-000-profile-balanced.svg".source = ../assets/icons/macos/battery-000.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-000-profile-powersave.svg".source = ../assets/icons/macos/battery-000.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-000-profile-performance.svg".source = ../assets/icons/macos/battery-000.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-000-charging.svg".source = ../assets/icons/macos/battery-000-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-000-charging-profile-balanced.svg".source = ../assets/icons/macos/battery-000-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-000-charging-profile-powersave.svg".source = ../assets/icons/macos/battery-000-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-000-charging-profile-performance.svg".source = ../assets/icons/macos/battery-000-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-010.svg".source = ../assets/icons/macos/battery-010.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-010-profile-balanced.svg".source = ../assets/icons/macos/battery-010.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-010-profile-powersave.svg".source = ../assets/icons/macos/battery-010.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-010-profile-performance.svg".source = ../assets/icons/macos/battery-010.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-010-charging.svg".source = ../assets/icons/macos/battery-010-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-010-charging-profile-balanced.svg".source = ../assets/icons/macos/battery-010-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-010-charging-profile-powersave.svg".source = ../assets/icons/macos/battery-010-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-010-charging-profile-performance.svg".source = ../assets/icons/macos/battery-010-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-020.svg".source = ../assets/icons/macos/battery-020.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-020-profile-balanced.svg".source = ../assets/icons/macos/battery-020.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-020-profile-powersave.svg".source = ../assets/icons/macos/battery-020.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-020-profile-performance.svg".source = ../assets/icons/macos/battery-020.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-020-charging.svg".source = ../assets/icons/macos/battery-020-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-020-charging-profile-balanced.svg".source = ../assets/icons/macos/battery-020-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-020-charging-profile-powersave.svg".source = ../assets/icons/macos/battery-020-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-020-charging-profile-performance.svg".source = ../assets/icons/macos/battery-020-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-030.svg".source = ../assets/icons/macos/battery-030.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-030-profile-balanced.svg".source = ../assets/icons/macos/battery-030.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-030-profile-powersave.svg".source = ../assets/icons/macos/battery-030.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-030-profile-performance.svg".source = ../assets/icons/macos/battery-030.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-030-charging.svg".source = ../assets/icons/macos/battery-030-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-030-charging-profile-balanced.svg".source = ../assets/icons/macos/battery-030-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-030-charging-profile-powersave.svg".source = ../assets/icons/macos/battery-030-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-030-charging-profile-performance.svg".source = ../assets/icons/macos/battery-030-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-040.svg".source = ../assets/icons/macos/battery-040.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-040-profile-balanced.svg".source = ../assets/icons/macos/battery-040.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-040-profile-powersave.svg".source = ../assets/icons/macos/battery-040.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-040-profile-performance.svg".source = ../assets/icons/macos/battery-040.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-040-charging.svg".source = ../assets/icons/macos/battery-040-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-040-charging-profile-balanced.svg".source = ../assets/icons/macos/battery-040-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-040-charging-profile-powersave.svg".source = ../assets/icons/macos/battery-040-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-040-charging-profile-performance.svg".source = ../assets/icons/macos/battery-040-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-050.svg".source = ../assets/icons/macos/battery-050.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-050-profile-balanced.svg".source = ../assets/icons/macos/battery-050.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-050-profile-powersave.svg".source = ../assets/icons/macos/battery-050.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-050-profile-performance.svg".source = ../assets/icons/macos/battery-050.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-050-charging.svg".source = ../assets/icons/macos/battery-050-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-050-charging-profile-balanced.svg".source = ../assets/icons/macos/battery-050-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-050-charging-profile-powersave.svg".source = ../assets/icons/macos/battery-050-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-050-charging-profile-performance.svg".source = ../assets/icons/macos/battery-050-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-060.svg".source = ../assets/icons/macos/battery-060.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-060-profile-balanced.svg".source = ../assets/icons/macos/battery-060.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-060-profile-powersave.svg".source = ../assets/icons/macos/battery-060.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-060-profile-performance.svg".source = ../assets/icons/macos/battery-060.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-060-charging.svg".source = ../assets/icons/macos/battery-060-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-060-charging-profile-balanced.svg".source = ../assets/icons/macos/battery-060-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-060-charging-profile-powersave.svg".source = ../assets/icons/macos/battery-060-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-060-charging-profile-performance.svg".source = ../assets/icons/macos/battery-060-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-070.svg".source = ../assets/icons/macos/battery-070.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-070-profile-balanced.svg".source = ../assets/icons/macos/battery-070.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-070-profile-powersave.svg".source = ../assets/icons/macos/battery-070.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-070-profile-performance.svg".source = ../assets/icons/macos/battery-070.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-070-charging.svg".source = ../assets/icons/macos/battery-070-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-070-charging-profile-balanced.svg".source = ../assets/icons/macos/battery-070-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-070-charging-profile-powersave.svg".source = ../assets/icons/macos/battery-070-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-070-charging-profile-performance.svg".source = ../assets/icons/macos/battery-070-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-080.svg".source = ../assets/icons/macos/battery-080.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-080-profile-balanced.svg".source = ../assets/icons/macos/battery-080.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-080-profile-powersave.svg".source = ../assets/icons/macos/battery-080.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-080-profile-performance.svg".source = ../assets/icons/macos/battery-080.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-080-charging.svg".source = ../assets/icons/macos/battery-080-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-080-charging-profile-balanced.svg".source = ../assets/icons/macos/battery-080-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-080-charging-profile-powersave.svg".source = ../assets/icons/macos/battery-080-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-080-charging-profile-performance.svg".source = ../assets/icons/macos/battery-080-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-090.svg".source = ../assets/icons/macos/battery-090.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-090-profile-balanced.svg".source = ../assets/icons/macos/battery-090.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-090-profile-powersave.svg".source = ../assets/icons/macos/battery-090.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-090-profile-performance.svg".source = ../assets/icons/macos/battery-090.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-090-charging.svg".source = ../assets/icons/macos/battery-090-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-090-charging-profile-balanced.svg".source = ../assets/icons/macos/battery-090-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-090-charging-profile-powersave.svg".source = ../assets/icons/macos/battery-090-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-090-charging-profile-performance.svg".source = ../assets/icons/macos/battery-090-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-100.svg".source = ../assets/icons/macos/battery-100.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-100-profile-balanced.svg".source = ../assets/icons/macos/battery-100.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-100-profile-powersave.svg".source = ../assets/icons/macos/battery-100.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-100-profile-performance.svg".source = ../assets/icons/macos/battery-100.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-100-charging.svg".source = ../assets/icons/macos/battery-100-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-100-charging-profile-balanced.svg".source = ../assets/icons/macos/battery-100-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-100-charging-profile-powersave.svg".source = ../assets/icons/macos/battery-100-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/battery-100-charging-profile-performance.svg".source = ../assets/icons/macos/battery-100-charging.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/notification-new-disabled-symbolic.svg".source = ../assets/icons/macos/bell-disabled.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/network-wireless-symbolic.svg".source = ../assets/icons/macos/wifi-100.svg;
    ".local/share/icons/WhiteSur-Sequoia/status/24/network-wireless.svg".source = ../assets/icons/macos/wifi-100.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-100-symbolic.svg".source = ../assets/icons/macos/wifi-100.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-100-secure-symbolic.svg".source = ../assets/icons/macos/wifi-100.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-75-symbolic.svg".source = ../assets/icons/macos/wifi-75.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-75-secure-symbolic.svg".source = ../assets/icons/macos/wifi-75.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-50-symbolic.svg".source = ../assets/icons/macos/wifi-50.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-50-secure-symbolic.svg".source = ../assets/icons/macos/wifi-50.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-25-symbolic.svg".source = ../assets/icons/macos/wifi-25.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-25-secure-symbolic.svg".source = ../assets/icons/macos/wifi-25.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-00-symbolic.svg".source = ../assets/icons/macos/wifi-00.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-00-secure-symbolic.svg".source = ../assets/icons/macos/wifi-00.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-no-connection-symbolic.svg".source = ../assets/icons/macos/wifi.svg;
    # AppIndicator icon names used by NetworkManager and Blueman (non-symbolic names).
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/blueman.svg".source = ../assets/icons/macos/bluetooth.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/blueman-tray.svg".source = ../assets/icons/macos/bluetooth.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/bluetooth-disabled-symbolic.svg".source = ../assets/icons/macos/bluetooth-disabled.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/bluetooth-disconnected-symbolic.svg".source = ../assets/icons/macos/bluetooth-disabled.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-100.svg".source = ../assets/icons/macos/wifi-100.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-100-secure.svg".source = ../assets/icons/macos/wifi-100.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-75.svg".source = ../assets/icons/macos/wifi-75.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-75-secure.svg".source = ../assets/icons/macos/wifi-75.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-50.svg".source = ../assets/icons/macos/wifi-50.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-50-secure.svg".source = ../assets/icons/macos/wifi-50.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-25.svg".source = ../assets/icons/macos/wifi-25.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-25-secure.svg".source = ../assets/icons/macos/wifi-25.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-00.svg".source = ../assets/icons/macos/wifi-00.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-signal-00-secure.svg".source = ../assets/icons/macos/wifi-00.svg;
    ".local/share/icons/WhiteSur-Sequoia/apps/scalable/nm-no-connection.svg".source = ../assets/icons/macos/wifi.svg;
  };

  # Explicitly expose the complete WhiteSur icon and cursor themes to GTK and KDE.
  home.file.".local/share/icons/WhiteSur".source = "${pkgs.whitesur-icon-theme}/share/icons/WhiteSur";
  home.file.".local/share/icons/WhiteSur-dark".source = "${pkgs.whitesur-icon-theme}/share/icons/WhiteSur-dark";
  home.file.".local/share/icons/WhiteSur-light".source = "${pkgs.whitesur-icon-theme}/share/icons/WhiteSur-light";
  home.file.".local/share/icons/WhiteSur-cursors".source = "${pkgs.whitesur-cursors}/share/icons/WhiteSur-cursors";
  home.file.".local/share/icons/hicolor/scalable/apps/nix-snowflake-white.svg".source = ../assets/icons/nix-snowflake-white.svg;
  home.file.".local/share/icons/hicolor/scalable/apps/quick-center.svg".source = ../assets/icons/quick-center.svg;

  home.file.".local/bin/quick-center-panel-icon-spaced" = {
    executable = true;
    source = pkgs.writeShellScript "quick-center-panel-icon-spaced" ''
      case "''${1:-}" in
        wifi)
          image="/home/babeh/.local/share/icons/WhiteSur-Sequoia/status/24/network-wireless-symbolic.svg"
          page="wifi"; label="Wi-Fi"
          ;;
        bluetooth)
          image="/home/babeh/.local/share/icons/WhiteSur-Sequoia/status/24/bluetooth-active.svg"
          page="bluetooth"; label="Bluetooth"
          ;;
        sound)
          image="/home/babeh/.local/share/icons/WhiteSur-Sequoia/status/24/audio-volume-high-symbolic.svg"
          page="sound"; label="Speaker"
          ;;
        notifications)
          image="/home/babeh/.local/share/icons/WhiteSur-Sequoia/status/24/notification-symbolic.svg"
          page="notifications"; label="Notifikasi"
          ;;
        *) exit 0 ;;
      esac
      # Native macOS menu-bar glyphs have no divider lines; spacing is CSS-driven
      # so every status item keeps exactly the same optical rhythm.
      printf '<img>%s</img><click>/home/babeh/.local/bin/quick-center %s</click><tool>%s</tool>\n' "$image" "$page" "$label"
    '';
  };

  home.file.".local/bin/quick-center-panel-icon" = {
    executable = true;
    source = pkgs.writeShellScript "quick-center-panel-icon" ''
      case "''${1:-}" in
        wifi)
          image="/home/babeh/.local/share/icons/WhiteSur-Sequoia/status/24/network-wireless-symbolic.svg"
          page="wifi"
          label="Wi-Fi"
          ;;
        bluetooth)
          image="/home/babeh/.local/share/icons/WhiteSur-Sequoia/status/24/bluetooth-active.svg"
          page="bluetooth"
          label="Bluetooth"
          ;;
        sound)
          image="/home/babeh/.local/share/icons/WhiteSur-Sequoia/status/24/audio-volume-high-symbolic.svg"
          page="sound"
          label="Speaker"
          ;;
        notifications)
          image="/home/babeh/.local/share/icons/WhiteSur-Sequoia/status/24/notification-symbolic.svg"
          page="notifications"
          label="Notifikasi"
          ;;
        *) exit 0 ;;
      esac
      printf '&#160;&#160;<img>%s</img>&#160;&#160;<click>/home/babeh/.local/bin/quick-center %s</click><tool>%s</tool>\n' "$image" "$page" "$label"
    '';
  };

  # Custom GTK Quick Center: clean icon tiles, no search or filter UI.
  home.file.".local/bin/quick-center" = {
    executable = true;
    source = pkgs.writeShellScript "quick-center" ''
      runtime="''${XDG_RUNTIME_DIR:-/run/user/$UID}"
      pidfile="$runtime/quick-center.pid"
      last_toggle="$runtime/quick-center-last-toggle-ms"
      requested_page="''${1:-}"
      now_ms=$(date +%s%3N)
      if [ -s "$pidfile" ]; then
        old_pid=$(cat "$pidfile" 2>/dev/null || true)
        if [[ "$old_pid" =~ ^[0-9]+$ ]] && kill -0 "$old_pid" 2>/dev/null; then
          if [ -n "$requested_page" ]; then
            # A status icon selects a specific Control Center page.
            kill -USR1 "$old_pid" 2>/dev/null || true
            for _ in {1..20}; do
              kill -0 "$old_pid" 2>/dev/null || break
              sleep 0.05
            done
            kill -0 "$old_pid" 2>/dev/null && kill -TERM "$old_pid" 2>/dev/null || true
            rm -f "$pidfile"
          else
            # Clicking the main launcher again closes the existing popup.
            kill -USR1 "$old_pid" 2>/dev/null || true
            printf '%s\n' "$now_ms" > "$last_toggle"
            exit 0
          fi
        else
          rm -f "$pidfile"
        fi
      fi
      # Debounce only the main launcher's double-click; status icons must always select their page.
      if [ -z "$requested_page" ] && [ -s "$last_toggle" ]; then
        last_ms=$(cat "$last_toggle" 2>/dev/null || echo 0)
        if [[ "$last_ms" =~ ^[0-9]+$ ]] && (( now_ms - last_ms <= 500 )); then
          rm -f "$last_toggle"
          exit 0
        fi
        rm -f "$last_toggle"
      fi
      echo "$$" > "$pidfile"
      export QUICK_CENTER_PIDFILE="$pidfile"
      export XWININFO="${pkgs.xorg.xwininfo}/bin/xwininfo"
      export GI_TYPELIB_PATH="${pkgs.glib.out}/lib/girepository-1.0:${pkgs.gtk3}/lib/girepository-1.0:${pkgs.pango.out}/lib/girepository-1.0:${pkgs.harfbuzz}/lib/girepository-1.0:${pkgs.at-spi2-core}/lib/girepository-1.0:${pkgs.gdk-pixbuf}/lib/girepository-1.0:${pkgs.cairo}/lib/girepository-1.0''${GI_TYPELIB_PATH:+:$GI_TYPELIB_PATH}"
      export LD_LIBRARY_PATH="${pkgs.xorg.libX11}/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
      exec ${pkgs.python3.withPackages (ps: [ps.pygobject3])}/bin/python ${../scripts/quick-center.py} "$@"
    '';
  };

  home.file.".local/share/applications/quick-center.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Quick Center
    Comment=Quick access to network, Bluetooth, sound, display and power settings
    Exec=/home/babeh/.local/bin/quick-center
    Icon=quick-center
    Terminal=false
    Categories=Settings;
  '';

  # Fcitx5 input source: US English only.
  home.file.".config/fcitx5/profile".text = ''
    [Groups/0]
    Name=Default
    Default Layout=us
    DefaultIM=keyboard-us

    [Groups/0/Items/0]
    Name=keyboard-us
    Layout=

    [GroupOrder]
    0=Default
  '';

  # Super+Space cycles through the configured input methods.
  home.file.".config/fcitx5/config".text = ''
    [Hotkey]
    EnumerateWithTriggerKeys=True
    EnumerateForwardKeys=Super+space
    EnumerateBackwardKeys=
    EnumerateSkipFirst=False

    [Behavior]
    ShowInputMethodInformation=True
    showInputMethodInformationWhenFocusIn=False
  '';

  # Make Fcitx5 available to XWayland/GTK applications such as Firefox.
  home.sessionVariables = {
    GTK_IM_MODULE = "fcitx";
    XMODIFIERS = "@im=fcitx";
  };
  home.file.".config/environment.d/50-fcitx.conf".text = ''
    GTK_IM_MODULE=fcitx
    XMODIFIERS=@im=fcitx
  '';

  home.stateVersion = "24.11";

  # Make Firefox the default browser for web links and HTML documents.
  xdg.mimeApps = {
    enable = true;
    associations.added = {
      # Preserve the Telegram URL handlers from the existing user mimeapps.list.
      "x-scheme-handler/tg" = ["org.telegram.desktop.desktop"];
      "x-scheme-handler/tonsite" = ["org.telegram.desktop.desktop"];
    };
    defaultApplications = {
      "text/html" = ["firefox.desktop"];
      "application/xhtml+xml" = ["firefox.desktop"];
      "application/xml" = ["firefox.desktop"];
      "x-scheme-handler/http" = ["firefox.desktop"];
      "x-scheme-handler/https" = ["firefox.desktop"];
      # Use KDE Gwenview as the default image viewer.
      "image/avif" = ["org.kde.gwenview.desktop"];
      "image/bmp" = ["org.kde.gwenview.desktop"];
      "image/gif" = ["org.kde.gwenview.desktop"];
      "image/heic" = ["org.kde.gwenview.desktop"];
      "image/jpeg" = ["org.kde.gwenview.desktop"];
      "image/png" = ["org.kde.gwenview.desktop"];
      "image/svg+xml" = ["org.kde.gwenview.desktop"];
      "image/tiff" = ["org.kde.gwenview.desktop"];
      "image/webp" = ["org.kde.gwenview.desktop"];
    };
  };
  home.username = "babeh";
  home.homeDirectory = "/home/babeh";

  # DEsk: balanced graphics settings for the laptop's dual-core Intel UHD system.
  xdg.configFile."desk/shell.conf".text = ''
    graphics = medium
    motion = normal
    language = en
    scale = auto
    clock = 24h
    desk_wood = walnut
    desk_stain = dark
    desk_mat = navy
    camera_bounce = low
    weather = no
    natural_scrolling = yes
  '';

  # NixOS-branded wallpaper available to the desktop.
  home.file.".local/share/backgrounds/macos-sequoia-dark.jpg".source = ../assets/wallpapers/macos-sequoia-dark.jpg;

  # Keep the Sequoia image installed as an optional wallpaper.
  home.file.".local/share/backgrounds/nixos-glass.svg".source = ../assets/wallpapers/nixos-glass.svg;

  # Declarative OpenCode configuration and shared coding rules.
  xdg.configFile."opencode/AI-Rules.md".source = ./opencode/AI-Rules.md;
  xdg.configFile."opencode/opencode.json".text = builtins.toJSON {
    "$schema" = "https://opencode.ai/config.json";
    default_agent = "build";
    instructions = ["~/.config/opencode/AI-Rules.md"];
    # OpenCode itself is managed by Nix; prevent self-updates from bypassing Nix.
    update = "disable";
    formatter = true;
    snapshots = true;
    experimental.todo = true;
    watcher.ignore = [
      "**/.git/**"
      "**/node_modules/**"
      "**/.dart_tool/**"
      "**/build/**"
      "**/dist/**"
      "**/target/**"
      "**/.venv/**"
    ];
    tool_output = {
      max_lines = 1500;
      max_bytes = 51200;
    };
    commands.review = {
      description = "Review current changes for bugs, security issues, and missing tests";
      template = "Review the current git diff and relevant surrounding code. Do not edit files. Prioritize correctness, security, regressions, and missing tests. Report findings by severity with file and line references.";
    };
    commands.test = {
      description = "Identify and run the most relevant safe tests";
      template = "Inspect the project instructions and package scripts first. Identify the smallest relevant test or validation command, explain it briefly, then run it. Do not install dependencies or modify project files unless necessary and approved.";
    };
  };

  # Single Quick Settings controller for the existing Desktop Commander remote.
  home.file.".local/bin/start-desktop-commander-remote" = {
    source = ../scripts/start-desktop-commander-remote;
    executable = true;
  };

  # Start a managed instance only when no external Desktop Commander connector
  # is already running; the launcher checks this before starting the service.
  systemd.user.services.desktop-commander = {
    Unit = {
      Description = "Desktop Commander Remote MCP";
      After = ["network-online.target"];
    };
    Service = {
      Type = "simple";
      Environment = "PATH=/usr/local/bin:/run/wrappers/bin:/home/babeh/.nix-profile/bin:/nix/profile/bin:/etc/profiles/per-user/babeh/bin:/run/current-system/sw/bin";
      ExecStart = "/etc/profiles/per-user/babeh/bin/npx --yes @wonderwhy-er/desktop-commander@latest remote";
      Restart = "on-failure";
      RestartSec = 3;
    };
    Install.WantedBy = [ "default.target" ];
  };

  home.packages = with pkgs; [
    bluemanWithTrayPopup
    sound-theme-freedesktop
    libnotify
    # macOS Sequoia theme stack (GTK, icons, cursor and font).
    whitesur-gtk-theme
    whitesur-icon-theme
    whitesur-cursors
    inter
    rofi
    gtk3
    arc-theme
    papirus-icon-theme
    bibata-cursors
    (callPackage ../packages/elixiroffice {})
    # Daily applications
    keepassxc
    bitwarden-desktop
    vscode
    spotify
    discord
    obsidian
    telegram-desktop
    ferdium
    neovim
    arduino-ide
    planify
    codeblocksFull
    distrobox
    tree
    lutris
    wine
    unrar

    # Fast, user-friendly terminal utilities.
    eza
    bat
    fd
    ripgrep
    tealdeer

    # Python
    python3
    python3Packages.pip
    python3Packages.pytest
    python3Packages.python-lsp-server

    # Go
    go
    gopls

    # Node.js (current LTS from the unstable overlay; includes npm and npx)
    pkgs.unstable.nodejs

    # Rust
    rustc
    cargo
    rust-analyzer

    # C / C++
    gcc
    llvmPackages_18.clang-unwrapped
    gnumake
    cmake
    ninja
    gdb
    lldb
    pkg-config

    # Nix development
    nil
    nixd
    alejandra

    # API development
    bruno

    # PHP / Laravel web-development stack
    unstable.php
    unstable.phpPackages.composer
    mariadb
    redis
    nginx

    # General development utilities and databases
    direnv
    just
    jq
    sqlite
    postgresql_16

    # Zsh
    zsh
    zsh-powerlevel10k
  ];
}
