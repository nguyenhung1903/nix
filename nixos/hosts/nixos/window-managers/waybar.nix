{ config, pkgs, ... }:

{
  programs.waybar = {
    enable = true;
    systemd.enable = true; # Starts automatically with your Sway systemd target

    settings = [{
      layer = "top";
      position = "top";
      height = 30;
      spacing = 4;
      modules-left = [ "sway/workspaces" "sway/mode" ];
      modules-center = [ "clock" ];
      modules-right = [ "pulseaudio" "cpu" "memory" "battery" "tray" ];

      "sway/workspaces" = {
        disable-scroll = true;
        all-outputs = true;
        format = "{name}";
      };

      "clock" = {
        format = "{:%I:%M %p  📅 %A, %b %d}";
        tooltip-format = "<big>{:%Y %B}</big>\n<tt><small>{calendar}</small></tt>";
      };

      "cpu" = {
        format = "  {usage}%";
        tooltip = false;
      };

      "memory" = {
        format = "  {}%";
      };

      "battery" = {
        states = {
          warning = 30;
          critical = 15;
        };
        format = "{icon}  {capacity}%";
        format-charging = "  {capacity}%";
        format-plugged = "  {capacity}%";
        format-icons = [ "" "" "" "" "" ];
      };

      "pulseaudio" = {
        format = "{icon}  {volume}%";
        format-muted = "  Muted";
        format-icons = {
          headphone = "";
          default = [ "" "" ];
        };
        on-click = "${pkgs.pavucontrol}/bin/pavucontrol";
      };
    }];

    style = ''
      /* Catppuccin Mocha Colors */
      @define-color base     #1e1e2e;
      @define-color mantle   #181825;
      @define-color text     #cdd6f4;
      @define-color mauve    #cba6f7;
      @define-color blue     #89b4fa;
      @define-color lavender #b4befe;
      @define-color red      #f38ba8;

      * {
        font-family: "JetBrainsMono Nerd Font", Roboto, Helvetica, Arial, sans-serif;
        font-size: 13px;
        font-weight: bold;
        border: none;
        border-radius: 0;
      }

      window#waybar {
        background-color: transparent; /* Makes the bar floating-style */
        color: @text;
      }

      /* Base module pill style */
      #workspaces, #clock, #pulseaudio, #cpu, #memory, #battery, #tray {
        background-color: @base;
        padding: 2px 15px;
        margin: 5px 3px;
        border-radius: 10px;
        border: 1px solid @mantle;
      }

      #workspaces button {
        padding: 0 5px;
        color: @text;
      }

      #workspaces button.focused {
        color: @mauve;
        border-bottom: 2px solid @mauve;
      }

      #workspaces button.urgent {
        color: @red;
      }

      #clock {
        color: @lavender;
      }

      #pulseaudio {
        color: @blue;
      }

      #battery.critical:not(.charging) {
        background-color: @red;
        color: @base;
      }
    '';
  };

  # Make sure the font used by the theme is installed
  home.packages = [
    pkgs.nerd-fonts.jetbrains-mono
  ];
}

