{ config, pkgs, ... }:

{
  imports = [ /etc/nixos/hardware-configuration.nix ];

  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  networking.hostName = "ole-gaming";
  networking.wireless = {
    enable = true;
    secretsFile = "/etc/nixos/wireless-secrets.conf";
    networks."can't it just be internet".pskRaw = "ext:home_psk";
  };

  time.timeZone = "Europe/London";
  system.stateVersion = "26.05";

  nixpkgs.config.allowUnfree = true;
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    substituters = [ "https://cache.nixos-cuda.org" ];
    trusted-public-keys = [ "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=" ];
  };

  services.xserver = {
    enable = true;
    videoDrivers = [ "nvidia" ];
  };
  hardware.graphics.enable = true;
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    open = false;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  programs.niri.enable = true;
  programs.dux-shell.enable = true;

  programs.fish.enable = true;
  users.users.ole = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    shell = pkgs.fish;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIO7vlc902QXTseSF7NsFy3CouUnWFQWDFy1EvS0CRD5q ole@ole-darwin.home"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINU1WeFCZ/OYB+VlOmZvsxZEDGOWR2ehYHHpLEjJYb1h herdr-mobile"
    ];
  };

  services.tailscale.enable = true;

  services.openssh = {
    enable = true;
    settings.PermitRootLogin = "yes";
  };
}
