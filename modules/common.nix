{ modulesPath, lib, pkgs, self, config, comin, sops-nix, flakeUrl, ... }:
{
  system.stateVersion = "26.05";
  system.configurationRevision = self.rev or self.dirtyRev or null;

  imports = [
    (modulesPath + "/virtualisation/proxmox-lxc.nix")
    (modulesPath + "/profiles/minimal.nix")

    comin.nixosModules.comin
    sops-nix.nixosModules.sops
  ];

  proxmoxLXC = {
    enable = true;

    privileged = false;

    manageNetwork = false;
    manageHostName = true;
  };

  nix.settings.extra-substituters = [
    "https://vincentscode-nix-infra.cachix.org"
  ];
  nix.settings.extra-trusted-public-keys = [
    "vincentscode-nix-infra.cachix.org-1:9f1+Z9+NgYenjsws9m1jMizqsehBk9UXSs+mVEy0EkY="
  ];

  nix.settings.experimental-features = ["nix-command" "flakes"];

  nix.settings.auto-optimise-store = true;
  nix.gc.automatic = true;

  services.journald.settings.Journal = {
    Storage = "volatile";
  };

  services.openssh.settings.PasswordAuthentication = false;

  services.comin = {
    enable = true;
    remotes = [{
      name = "origin";
      url = flakeUrl;
    }];
  };

  sops.age.sshKeyPaths = ["/etc/ssh/ssh_host_ed25519_key"];

  security.acme = {
    acceptTerms = true;
    defaults = {
      email = "admin@${config.networking.domain}";
    };
  };

  networking = {
    resolvconf.enable = false;
    dhcpcd.enable = false;
    domain = "schmandt.net";
    useHostResolvConf = lib.mkForce true;
    networkmanager = {
      enable = true;
      dns = "none";
    };
  };
  services.resolved.enable = false;

  environment.systemPackages = with pkgs; [
    git
    wget
    curl
  ];

  time.timeZone = "Europe/Berlin";
  i18n.defaultLocale = "en_US.UTF-8";
}
