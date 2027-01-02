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

    # we do not want to manage the network (i.e., we want to manage it through proxmox instead)
    manageNetwork = false;

    # we want to manage the hostname ourselves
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
    package = comin.packages.${pkgs.stdenv.hostPlatform.system}.comin;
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
      extraLegoFlags = [
        "--dns.resolvers=1.1.1.1:53"
      ];
    };
  };

  networking.domain = "schmandt.net";

  # actually honor proxmox dns settings
  networking.useHostResolvConf = lib.mkForce true;
  networking.resolvconf.enable = lib.mkForce false;
  services.resolved.enable = lib.mkForce false;

  environment.systemPackages = with pkgs; [
    git
    wget
    curl
  ];

  time.timeZone = "Europe/Berlin";
  i18n.defaultLocale = "en_US.UTF-8";
}
