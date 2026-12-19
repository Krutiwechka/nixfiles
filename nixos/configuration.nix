#nixos system configuration
{ config, lib, pkgs, ... }:

{
	imports = [
		./modules
		./disko.nix
		./hardware-configuration.nix
	];

	# EFI boot params
	boot.loader.systemd-boot.enable = true;
	boot.loader.efi.canTouchEfiVariables = true;

	# ryzen brightness fix; abmlevel=0 disables adaptive backlight (washed-out oversaturated colors on battery)
	boot.kernelParams = [ "acpi_backlight=native" "amdgpu.dcdebugmask=0x40000" "amdgpu.abmlevel=0"]; #fixed in 7.1.9 kernel version so its temporary

	# hostname
	networking.hostName = "nixos";

	# configure network connections interactively with nmcli or nmtui
	networking.networkmanager.enable = true;

	# time zone
	time.timeZone = "Europe/Minsk";

	# enable flakes
	nix.settings.experimental-features = ["flakes" "nix-command"];

	
	# system pkgs
	environment.systemPackages = with pkgs; [
	   curl
	];

### SERVICES
	#CUPS
	services.printing.enable = true;

	# GNOME virtual file system
	services.gvfs.enable = true;

	# file prewiew
	services.tumbler.enable = true;

	# thunar
	programs.thunar.enable = true;
	# uswm
	# sddm
	services.displayManager = {
	   sddm = {
	      enable = true;
	      wayland.enable = true;
	   };
	};
	
	programs.zsh.enable = true;
	#	nix.gc = {
	#		  automatic = true;
	#		  dates = "weekly";
	#		  options = "--delete-older-than 14d";
	#	};
		
	nix.optimise = {
	  automatic = true;
	  dates = [ "weekly" ];
	};	
	security.pam.services.hyprlock = true;
##############################################
system.stateVersion = "26.05"; #don't touch :D
##############################################
}

