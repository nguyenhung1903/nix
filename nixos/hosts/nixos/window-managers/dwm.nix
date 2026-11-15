{ config, pkgs, ... }:

{
  # Ensure polkit/gnome services are available for auth agents
  services.gnome-keyring.enable = true;

  wayland.windowManager.sway = {
    enable = true;
    systemd.enable = true; # Automatically handle systemd user target integration

    config = let
      mod = "Mod4"; # Super/Windows key
    in {
      modifier = mod;
      terminal = "${pkgs.kitty}/bin/kitty";
      menu = "${pkgs.tofi}/bin/tofi-run | ${pkgs.findutils}/bin/xargs swaymsg exec --";

      # Display/Output configurations (e.g., set resolution or wallpaper)
      output = {
        "*" = {
          bg = "#1e1e2e solid"; # Fallback background color
        };
      };

      # Window rules (e.g., floating applications)
      window.commands = [
        {
          command = "floating enable";
          criteria = { id = "pavucontrol"; };
        }
      ];

      # Custom Keybindings
      keybindings = pkgs.lib.mkOptionDefault {
        # Core system controls
        "${mod}+Return" = "exec ${pkgs.kitty}/bin/kitty";
        "${mod}+d" = "exec ${pkgs.tofi}/bin/tofi-run | ${pkgs.findutils}/bin/xargs swaymsg exec --";
        "${mod}+q" = "kill";
        "${mod}+Shift+e" = "exec swaynag -t warning -m 'Exit Sway?' -B 'Yes' 'swaymsg exit'";

        # Directional Focus (Vim keys)
        "${mod}+h" = "focus left";
        "${mod}+j" = "focus down";
        "${mod}+k" = "focus up";
        "${mod}+l" = "focus right";

        # Move Windows (Vim keys)
        "${mod}+Shift+h" = "move left";
        "${mod}+Shift+j" = "move down";
        "${mod}+Shift+k" = "move up";
        "${mod}+Shift+l" = "move right";

        # Layout styling
        "${mod}+b" = "splith";
        "${mod}+v" = "splitv";
        "${mod}+f" = "fullscreen toggle";
        "${mod}+Shift+space" = "floating toggle";

        # Workspaces
        "${mod}+1" = "workspace number 1";
        "${mod}+2" = "workspace number 2";
        "${mod}+3" = "workspace number 3";
        "${mod}+4" = "workspace number 4";
        "${mod}+5" = "workspace number 5";

        "${mod}+Shift+1" = "move container to workspace number 1";
        "${mod}+Shift+2" = "move container to workspace number 2";
        "${mod}+Shift+3" = "move container to workspace number 3";
        "${mod}+Shift+4" = "move container to workspace number 4";
        "${mod}+Shift+5" = "move container to workspace number 5";

        # Media and Volume Keys (Requires light and pulseaudio tools)
        "XF86AudioRaiseVolume" = "exec ${pkgs.pulseaudio}/bin/pactl set-sink-volume @DEFAULT_SINK@ +5%";
        "XF86AudioLowerVolume" = "exec ${pkgs.pulseaudio}/bin/pactl set-sink-volume @DEFAULT_SINK@ -5%";
        "XF86AudioMute"        = "exec ${pkgs.pulseaudio}/bin/pactl set-sink-mute @DEFAULT_SINK@ toggle";
        "XF86MonBrightnessUp"   = "exec ${pkgs.light}/bin/light -A 5";
        "XF86MonBrightnessDown" = "exec ${pkgs.light}/bin/light -U 5";
      };

      # Applications to launch immediately on startup
      startup = [
        { command = "${pkgs.waybar}/bin/waybar"; always = true; }
        { command = "${pkgs.mako}/bin/mako"; always = true; } # Notification daemon
      ];

      # Status bar setting (disabled if relying exclusively on Waybar)
      bars = []; 
    };
  };

  # Helper packages used in the configs above
  home.packages = with pkgs; [
    kitty        # Terminal emulator
    tofi         # Fast Wayland native runner/launcher
    pavucontrol  # Audio controller UI
    wl-clipboard # Wayland clipboard tools
  ];
}

