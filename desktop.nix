{
  lib,
  pkgs,
  isNixOS,
  editorBin,
  ...
}:

let
  iambLauncher = pkgs.writeShellScriptBin "iamb-matrix" ''
    exec ${pkgs.foot}/bin/foot \
      --app-id=iamb-matrix \
      --title=iamb \
      --window-size-chars=140x42 \
      iamb "$@"
  '';

  desktopAliases = {
    zed = editorBin;
    hm-edit = lib.mkForce "${editorBin} ~/.config/home-manager";
    icat = "kitten icat";
    kdiff = "kitten diff";
    kssh = "kitten ssh";
    iamb-win = "iamb-matrix";
  };
in
{
  imports = [
    ./thunderbird.nix
  ];

  # Fonts & Fontconfig (system-wide on NixOS; user-managed on non-NixOS)
  home.packages =
    lib.optionals (!isNixOS) (
      (with pkgs; [
        iosevka-bin
        (iosevka-bin.override { variant = "Aile"; })
        (iosevka-bin.override { variant = "Etoile"; })
        (iosevka-bin.override { variant = "Slab"; })
        (iosevka-bin.override { variant = "Curly"; })
        (iosevka-bin.override { variant = "CurlySlab"; })
      ])
      ++ (with pkgs.nerd-fonts; [
        iosevka
        iosevka-term
        iosevka-term-slab
        jetbrains-mono
        fira-code
        symbols-only
      ])
    )
    ++ [
      iambLauncher
    ];

  fonts.fontconfig.enable = !isNixOS;

  # Scoped Fontconfig rule so Kitty (and Foot) render IosevkaTerm Nerd Font with full hinting + RGB subpixels
  xdg.configFile."fontconfig/conf.d/60-iosevka-term-nf.conf".text = ''
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <fontconfig>
      <match target="font">
        <test name="family" compare="contains">
          <string>IosevkaTerm Nerd Font</string>
        </test>
        <edit name="antialias" mode="assign"><bool>true</bool></edit>
        <edit name="hinting" mode="assign"><bool>true</bool></edit>
        <edit name="hintstyle" mode="assign"><const>hintfull</const></edit>
        <edit name="rgba" mode="assign"><const>rgb</const></edit>
        <edit name="lcdfilter" mode="assign"><const>lcddefault</const></edit>
      </match>
    </fontconfig>
  '';

  # Patch KDE Store KVitals plasmoid on RPi/NixOS to fall back to lmsensors/cpu_thermal-virtual-0/temp1
  home.activation.patchKvitalsRpi = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        kvitals_qml="$HOME/.local/share/plasma/plasmoids/org.kde.plasma.kvitals/contents/ui/sensors/TempSensors.qml"
        if [ -f "$kvitals_qml" ] && ! ${pkgs.gnugrep}/bin/grep -q "rpiCpuTempSensor" "$kvitals_qml"; then
          $DRY_RUN_CMD ${pkgs.python3}/bin/python3 - "$kvitals_qml" << 'PYEOF'
    import sys

    p = sys.argv[1]
    txt = open(p).read()

    old_sensor = """    Sensors.Sensor {
            id: cpuTempSensor
            sensorId: "cpu/all/averageTemperature"
            updateRateLimit: root.updateInterval
        }"""

    new_sensor = """    Sensors.Sensor {
            id: cpuTempSensor
            sensorId: "cpu/all/averageTemperature"
            updateRateLimit: root.updateInterval
        }

        Sensors.Sensor {
            id: rpiCpuTempSensor
            sensorId: "lmsensors/cpu_thermal-virtual-0/temp1"
            updateRateLimit: root.updateInterval
        }"""

    old_val = """    readonly property real cpuTempNumericValue: {
            if (cpuTempSensor.status !== Sensors.Sensor.Ready) return NaN;
            if (cpuTempSensor.value === undefined || cpuTempSensor.value === null || isNaN(cpuTempSensor.value)) return NaN;
            var val = Number(cpuTempSensor.value);
            return val > 0 ? val : NaN;
        }"""

    new_val = """    readonly property real cpuTempNumericValue: {
            if (cpuTempSensor.status === Sensors.Sensor.Ready &&
                cpuTempSensor.value !== undefined && cpuTempSensor.value !== null && !isNaN(cpuTempSensor.value)) {
                var val = Number(cpuTempSensor.value);
                if (val > 0) return val;
            }
            if (rpiCpuTempSensor.status === Sensors.Sensor.Ready &&
                rpiCpuTempSensor.value !== undefined && rpiCpuTempSensor.value !== null && !isNaN(rpiCpuTempSensor.value)) {
                var rpiVal = Number(rpiCpuTempSensor.value);
                if (rpiVal > 0) return rpiVal;
            }
            return NaN;
        }"""

    if old_sensor in txt and old_val in txt:
        txt = txt.replace(old_sensor, new_sensor, 1).replace(old_val, new_val, 1)
        open(p, "w").write(txt)
    PYEOF
        fi
  '';

  programs.bash.shellAliases = desktopAliases;
  programs.fish.shellAliases = desktopAliases;

  # Swap Caps Lock and Ctrl keys for user convenience
  xdg.configFile."kxkbrc".text = ''
    [Layout]
    DisplayNames=
    LayoutList=us
    LayoutLoopCount=-1
    Model=pc105
    Options=ctrl:swapcaps
    ResetOldOptions=true
    Use=true
    VariantList=
  '';

  programs.kitty = {
    enable = true;
    package = lib.mkIf (!isNixOS) null;
    themeFile = "tokyo_night_night";

    font = {
      name = "IosevkaTerm Nerd Font";
      size = 11;
    };

    settings = {
      # Launch Fish directly & silence bell
      shell = "fish";
      enable_audio_bell = false;

      # Wayland window integration
      linux_display_server = "wayland";
      wayland_titlebar_color = "background";
      window_padding_width = 6;
      confirm_os_window_close = 0;

      # Cursor & scrollback
      cursor_shape = "block";
      cursor_blink_interval = 0;
      scrollback_lines = 10000;
      copy_on_select = "clipboard";

      # Clean powerline tab bar
      tab_bar_edge = "top";
      tab_bar_style = "powerline";
      tab_powerline_style = "slanted";
    };

    keybindings = {
      "ctrl+shift+t" = "new_tab_with_cwd";
      "ctrl+shift+enter" = "new_window_with_cwd";
    };
  };

  programs.foot = {
    enable = true;
    package = lib.mkIf (!isNixOS) null;
    settings = {
      main = {
        font = "IosevkaTerm Nerd Font:size=11:hintstyle=hintfull:rgba=rgb:lcdfilter=lcddefault";
        pad = "6x6";
      };
      colors-dark = {
        background = "1a1b26";
        foreground = "c0caf5";
        regular0 = "15161e";
        regular1 = "f7768e";
        regular2 = "9ece6a";
        regular3 = "e0af68";
        regular4 = "7aa2f7";
        regular5 = "bb9af7";
        regular6 = "7dcfff";
        regular7 = "a9b1d6";
        bright0 = "414868";
        bright1 = "f7768e";
        bright2 = "9ece6a";
        bright3 = "e0af68";
        bright4 = "7aa2f7";
        bright5 = "bb9af7";
        bright6 = "7dcfff";
        bright7 = "c0caf5";
      };
    };
  };

  xdg.configFile."kitty/diff.conf".text = ''
    # Tokyo Night theme for `kitten diff` (kdiff)
    pygments_style monokai
    dark_pygments_style monokai

    background #1a1b26
    dark_background #1a1b26
    foreground #c0caf5
    dark_foreground #c0caf5

    title_fg #7aa2f7
    dark_title_fg #7aa2f7
    title_bg #16161e
    dark_title_bg #16161e

    margin_bg #16161e
    dark_margin_bg #16161e
    margin_fg #565f89
    dark_margin_fg #565f89

    removed_bg #3f2d3d
    dark_removed_bg #3f2d3d
    highlight_removed_bg #5c3a58
    dark_highlight_removed_bg #5c3a58
    removed_margin_bg #322230
    dark_removed_margin_bg #322230

    added_bg #20303b
    dark_added_bg #20303b
    highlight_added_bg #2c4657
    dark_highlight_added_bg #2c4657
    added_margin_bg #1a2730
    dark_added_margin_bg #1a2730

    filler_bg #16161e
    dark_filler_bg #16161e
    hunk_margin_bg #1f2335
    dark_hunk_margin_bg #1f2335
    hunk_bg #1f2335
    dark_hunk_bg #1f2335

    search_bg #3d59a1
    dark_search_bg #3d59a1
    search_fg #c0caf5
    dark_search_fg #c0caf5
    select_bg #283457
    dark_select_bg #283457
    select_fg #c0caf5
    dark_select_fg #c0caf5
  '';

  xdg.dataFile."icons/hicolor/scalable/apps/iamb.svg".text = ''
    <svg xmlns="${"http://www." + "w3.org/2000/svg"}" viewBox="0 0 128 128">
      <rect width="128" height="128" rx="28" fill="#1a1b26"/>
      <rect x="6" y="6" width="116" height="116" rx="22" fill="none" stroke="#7aa2f7" stroke-width="4"/>
      <text x="22" y="54" font-family="monospace" font-size="30" font-weight="bold" fill="#9ece6a">[m]</text>
      <text x="22" y="96" font-family="monospace" font-size="32" font-weight="bold" fill="#c0caf5">iamb_</text>
    </svg>
  '';

  # Hide upstream system `iamb.desktop` (`Terminal=true`, which launches inside default terminal Kitty)
  xdg.dataFile."applications/iamb.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=iamb
    NoDisplay=true
  '';

  xdg.dataFile."applications/iamb-matrix.desktop".text = ''
    [Desktop Entry]
    Version=1.5
    Type=Application
    Name=iamb
    GenericName=Matrix Terminal Client
    Comment=A Matrix client for Vim addicts
    Exec=${iambLauncher}/bin/iamb-matrix
    Icon=iamb
    Terminal=false
    Categories=Network;InstantMessaging;
    StartupWMClass=iamb-matrix
  '';
}
