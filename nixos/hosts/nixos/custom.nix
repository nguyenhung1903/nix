
{ config, pkgs, lib, ... }:

{
  services.fprintd.enable = true;
  services.logind = {
	lidSwitch = "suspend-then-hibernate";
	lidSwitchExternalPower = "suspend-then-hibernate";
	lidSwitchDocked = "ignore";
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  
  # Garbage Collector Setting
  nix.gc.automatic = true;
  nix.gc.dates = "daily";
  nix.gc.options = "--delete-older-than 7d";

  programs.steam = {
	enable = true;

	remotePlay.openFirewall = true;
	dedicatedServer.openFirewall = true;
	extraCompatPackages = with pkgs; [
   		 proton-ge-bin
  	];
  };
}

