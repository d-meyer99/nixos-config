{ pkgs, lib, ... }:
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ../common/boot.nix
    (import ../common/networking.nix { hostName = "nixos-vm"; })
    ./desktop.nix
    (import ../common/users.nix {
      pkgs = pkgs;
      lib = lib;
      extraGroups = [ "vboxsf" ];
    })
    # ../common/postgres.nix
    ../common/audio.nix
    (import ../common/xdg.nix {
      pkgs = pkgs;
      lib = lib;
      extraPortals = [ ];
    })
    ../common/fonts.nix
    ./packages.nix
    ../common/docker.nix
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # The VM's IPv6 route is unreliable; use IPv4 for network access.
  networking.enableIPv6 = false;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };

  programs.bash.blesh = {
    enable = true;
  };

  programs.zsh.enable = true;

  environment.localBinInPath = true;

  system.stateVersion = "24.05";
  system.autoUpgrade.enable = true;
  system.autoUpgrade.allowReboot = false;

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.lightdm.enableGnomeKeyring = true;

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [ libsecret ];
  };

  systemd.services.lumo-vault-key = {
    description = "Intall lumo-tamer vault key into /run";
    wantedBy = [ "multi-user.target" ];
    serviceConfig.Type = "oneshot";
    script = ''
      install -D -m 600 -o dm /home/dm/.pckgs/lumo-tamer/secrets/vault-key /run/secrets/lumo-vault-key
    '';
  };

  virtualisation.virtualbox.guest.enable = true;
}
