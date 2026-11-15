
{ config, pkgs, lib, ... }:

let
  # ==========================================
  # Minimal Dark Wallpaper
  # Generated at build time
  # ==========================================

  wallpaper = pkgs.runCommand "sway-minimal-wallpaper.png" {
    nativeBuildInputs = [ pkgs.imagemagick ];
  } ''
    magick -size 2560x1440 \
      gradient:'#101418-#202a33' \
      -fill none \
      -stroke '#34414b' \
      -strokewidth 3 \
      -draw 'circle 2050,280 2050,700' \
      -draw 'circle 2050,280 2050,560' \
      -draw 'circle 2050,280 2050,430' \
      -stroke '#88c0d0' \
      -strokewidth 2 \
      -draw 'line 0,1150 2560,1150' \
      "$out"
  '';

  # ==========================================
  # Theme
  # ==========================================

  colors = {
    background = "#15191f";
    surface = "#20262e";
    surface2 = "#28313b";
    foreground = "#d8dee9";
    muted = "#7f8998";
    accent = "#88c0d0";
    urgent = "#bf616a";
  };

in
{
  # ==========================================
  # Sway
  # Keep GNOME and GDM unchanged
  # ==========================================

  programs.sway = {
    enable = true;
    extraOptions = ["--unsupported-gpu"];
  };

  # ==========================================
  # Applications
  # ==========================================

  environment.systemPackages = with pkgs; [
    # Terminal
    alacritty

    # Application launcher
    wofi

    # Status bar
    waybar

    # Notifications
    mako

    # Wallpaper
    swaybg

    # Lock screen
    swaylock
    swayidle

    # Screenshot
    grim
    slurp

    # Clipboard
    wl-clipboard

    # File manager
    thunar

    # Audio
    pavucontrol
    wireplumber
    playerctl

    # Brightness
    brightnessctl

    # Utilities
    jq
    xwayland

    # Fonts
    dejavu_fonts
    noto-fonts
    noto-fonts-color-emoji
  ];

  fonts.packages = with pkgs; [
    dejavu_fonts
    noto-fonts
    noto-fonts-color-emoji
  ];

  # ==========================================
  # Sway configuration
  # ==========================================

  environment.etc."sway/config".text = ''
    # ========================================
    # Minimal Dark Sway
    # ========================================

    set $mod Mod4
    set $term alacritty
    set $menu wofi --show drun --style /etc/xdg/wofi/style.css

    # Font
    font pango:DejaVu Sans Mono 10

    # ========================================
    # Appearance
    # ========================================

    default_border pixel 1
    default_floating_border pixel 1

    gaps inner 4
    gaps outer 2

    smart_borders on

    focus_follows_mouse no

    client.focused \
      ${colors.accent} \
      ${colors.surface} \
      ${colors.foreground} \
      ${colors.accent} \
      ${colors.accent}

    client.unfocused \
      ${colors.surface} \
      ${colors.background} \
      ${colors.muted} \
      ${colors.surface} \
      ${colors.surface}

    client.focused_inactive \
      ${colors.surface} \
      ${colors.background} \
      ${colors.muted} \
      ${colors.surface} \
      ${colors.surface}

    client.urgent \
      ${colors.urgent} \
      ${colors.background} \
      ${colors.foreground} \
      ${colors.urgent} \
      ${colors.urgent}

    # ========================================
    # Wallpaper
    # ========================================

    exec ${pkgs.swaybg}/bin/swaybg \
      -i ${wallpaper} \
      -m fill

    # ========================================
    # Application launcher
    # ========================================

    bindsym $mod+d exec $menu
    bindsym $mod+Return exec $term
    bindsym $mod+e exec thunar
    bindsym $mod+Shift+Return exec $term

    # ========================================
    # Window navigation
    # ========================================

    bindsym $mod+h focus left
    bindsym $mod+j focus down
    bindsym $mod+k focus up
    bindsym $mod+l focus right

    bindsym $mod+Left focus left
    bindsym $mod+Down focus down
    bindsym $mod+Up focus up
    bindsym $mod+Right focus right

    # Move windows
    bindsym $mod+Shift+h move left
    bindsym $mod+Shift+j move down
    bindsym $mod+Shift+k move up
    bindsym $mod+Shift+l move right

    # ========================================
    # Layout
    # ========================================

    bindsym $mod+b splith
    bindsym $mod+v splitv

    bindsym $mod+s layout stacking
    bindsym $mod+w layout tabbed

    bindsym $mod+f fullscreen toggle
    bindsym $mod+space floating toggle

    bindsym $mod+Shift+space focus mode_toggle

    # ========================================
    # Workspaces
    # ========================================

    bindsym $mod+1 workspace number 1
    bindsym $mod+2 workspace number 2
    bindsym $mod+3 workspace number 3
    bindsym $mod+4 workspace number 4
    bindsym $mod+5 workspace number 5
    bindsym $mod+6 workspace number 6
    bindsym $mod+7 workspace number 7
    bindsym $mod+8 workspace number 8
    bindsym $mod+9 workspace number 9

    bindsym $mod+Shift+1 move container to workspace number 1
    bindsym $mod+Shift+2 move container to workspace number 2
    bindsym $mod+Shift+3 move container to workspace number 3
    bindsym $mod+Shift+4 move container to workspace number 4
    bindsym $mod+Shift+5 move container to workspace number 5
    bindsym $mod+Shift+6 move container to workspace number 6
    bindsym $mod+Shift+7 move container to workspace number 7
    bindsym $mod+Shift+8 move container to workspace number 8
    bindsym $mod+Shift+9 move container to workspace number 9

    # Move workspace between monitors
    bindsym $mod+comma focus output left
    bindsym $mod+period focus output right

    bindsym $mod+Shift+comma move workspace to output left
    bindsym $mod+Shift+period move workspace to output right

    # ========================================
    # Screenshot
    # ========================================

    bindsym Print exec ${pkgs.grim}/bin/grim \
      ~/Pictures/screenshot-$(date +%Y%m%d-%H%M%S).png

    bindsym Shift+Print exec ${pkgs.grim}/bin/grim \
      -g "$(${pkgs.slurp}/bin/slurp)" \
      ~/Pictures/screenshot-$(date +%Y%m%d-%H%M%S).png

    # ========================================
    # Audio
    # ========================================

    bindsym XF86AudioRaiseVolume exec \
      ${pkgs.wireplumber}/bin/wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+

    bindsym XF86AudioLowerVolume exec \
      ${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-

    bindsym XF86AudioMute exec \
      ${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle

    # ========================================
    # Brightness
    # ========================================

    bindsym XF86MonBrightnessUp exec \
      ${pkgs.brightnessctl}/bin/brightnessctl set +5%

    bindsym XF86MonBrightnessDown exec \
      ${pkgs.brightnessctl}/bin/brightnessctl set 5%-

    # ========================================
    # System
    # ========================================

    bindsym $mod+Shift+c reload
    bindsym $mod+Shift+r restart
    bindsym $mod+Shift+q exit

    # Lock screen
    bindsym $mod+Shift+x exec ${pkgs.swaylock}/bin/swaylock \
      -f -c ${colors.background}

    # ========================================
    # Startup
    # ========================================

    exec ${pkgs.waybar}/bin/waybar
    exec ${pkgs.mako}/bin/mako

    exec ${pkgs.swayidle}/bin/swayidle -w \
      timeout 600 '${pkgs.swaylock}/bin/swaylock -f -c ${colors.background}' \
      timeout 900 '${pkgs.sway}/bin/swaymsg "output * power off"' \
      resume '${pkgs.sway}/bin/swaymsg "output * power on"'
  '';

  # ==========================================
  # Waybar
  # ==========================================

  environment.etc."xdg/waybar/config".text = ''
    {
      "layer": "top",
      "position": "top",
      "height": 28,
      "spacing": 12,

      "modules-left": [
        "sway/workspaces",
        "sway/mode"
      ],

      "modules-center": [
        "clock"
      ],

      "modules-right": [
        "cpu",
        "memory",
        "pulseaudio",
        "network",
        "tray"
      ],

      "sway/workspaces": {
        "disable-scroll": true,
        "all-outputs": false,
        "format": "{name}"
      },

      "clock": {
        "format": "{:%a %d %b  %H:%M}",
        "tooltip": false
      },

      "cpu": {
        "format": "CPU {usage}%"
      },

      "memory": {
        "format": "RAM {percentage}%"
      },

      "pulseaudio": {
        "format": "VOL {volume}%",
        "format-muted": "MUTE",
        "on-click": "pavucontrol"
      },

      "network": {
        "format-wifi": "WIFI {essid}",
        "format-ethernet": "LAN",
        "format-disconnected": "OFFLINE"
      },

      "tray": {
        "spacing": 8
      }
    }
  '';

  environment.etc."xdg/waybar/style.css".text = ''
    * {
      font-family: "DejaVu Sans Mono";
      font-size: 11px;
      border: none;
      border-radius: 0;
      min-height: 0;
    }

    window#waybar {
      background: ${colors.background};
      color: ${colors.foreground};
    }

    #workspaces button {
      padding: 0 10px;
      color: ${colors.muted};
      background: transparent;
    }

    #workspaces button.focused {
      color: ${colors.accent};
      background: ${colors.surface};
      border-bottom: 2px solid ${colors.accent};
    }

    #workspaces button:hover {
      background: ${colors.surface2};
    }

    #clock,
    #cpu,
    #memory,
    #pulseaudio,
    #network,
    #tray {
      padding: 0 10px;
      color: ${colors.foreground};
    }

    #clock {
      color: ${colors.accent};
    }

    #pulseaudio.muted,
    #network.disconnected {
      color: ${colors.urgent};
    }
  '';

  # ==========================================
  # Wofi
  # ==========================================

  environment.etc."xdg/wofi/style.css".text = ''
    window {
      background-color: ${colors.background};
      border: 1px solid ${colors.surface2};
      border-radius: 4px;
      font-family: "DejaVu Sans Mono";
      font-size: 13px;
    }

    #input {
      background-color: ${colors.surface};
      color: ${colors.foreground};
      border: none;
      border-radius: 2px;
      padding: 12px;
      margin: 8px;
    }

    #inner-box {
      margin: 4px;
    }

    #entry {
      padding: 9px;
      color: ${colors.foreground};
    }

    #entry:selected {
      background-color: ${colors.surface2};
      color: ${colors.accent};
    }

    #text {
      margin-left: 10px;
    }
  '';

  # ==========================================
  # Mako notifications
  # ==========================================

  environment.etc."xdg/mako/config".text = ''
    font=DejaVu Sans Mono 10
    background-color=${colors.background}
    text-color=${colors.foreground}
    border-color=${colors.accent}
    border-size=1
    border-radius=4
    padding=12
    default-timeout=5000
    anchor=top-right
    width=320
    height=120
    margin=10
    outer-margin=10
  '';

  # ==========================================
  # Alacritty
  # ==========================================

  environment.etc."xdg/alacritty/alacritty.toml".text = ''
    [window]
    padding = { x = 12, y = 12 }
    dynamic_padding = true
    decorations = "none"
    opacity = 1.0

    [font]
    size = 11.0

    [font.normal]
    family = "DejaVu Sans Mono"

    [colors.primary]
    background = "${colors.background}"
    foreground = "${colors.foreground}"

    [colors.normal]
    black = "#15191f"
    red = "#bf616a"
    green = "#a3be8c"
    yellow = "#ebcb8b"
    blue = "#81a1c1"
    magenta = "#b48ead"
    cyan = "#88c0d0"
    white = "#d8dee9"

    [colors.bright]
    black = "#4c566a"
    red = "#bf616a"
    green = "#a3be8c"
    yellow = "#ebcb8b"
    blue = "#81a1c1"
    magenta = "#b48ead"
    cyan = "#8fbcbb"
    white = "#eceff4"

    [cursor]
    style = { shape = "Block", blinking = "Off" }
  '';

  # ==========================================
  # Session environment
  # ==========================================

  environment.sessionVariables = {
    TERMINAL = "alacritty";
    EDITOR = "nvim";
    XCURSOR_SIZE = "24";
  };

}

