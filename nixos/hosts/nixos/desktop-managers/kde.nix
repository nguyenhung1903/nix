
{ config, pkgs, lib, ... }:

{
  # Disable GNOME Display Manager
  services.displayManager.gdm.enable = lib.mkForce false;

  # Enable SDDM
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  # KDE Plasma 6
  services.desktopManager.plasma6.enable = true;

  # Default session
  services.displayManager.defaultSession = "plasma";

  # KDE applications
  environment.systemPackages = with pkgs.kdePackages; [
    dolphin
    konsole
    kate
    ark
    spectacle
    okular
    gwenview
    kcalc
    kdeconnect-kde
  ];

  programs.kdeconnect.enable = true;
}

