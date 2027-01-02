{
  description = "nix-infra";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    comin = {
      url = "github:nlewo/comin";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.treefmt-nix.follows = "";
      inputs.flake-compat.follows = "";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, nixpkgs-unstable, comin, sops-nix }:
  let
    system = "x86_64-linux";
    unstable = import nixpkgs-unstable { inherit system; };

    flakeUrl = "https://github.com/vincentscode/nix-infra.git";

    mkHost = hostPath: nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit unstable self comin sops-nix flakeUrl; };
      modules = [
        hostPath
        ./modules/common.nix
        ./modules/update-self-check-heartbeat.nix
        ./modules/service-self-check-heartbeat.nix
      ];
    };
  in {
    nixosConfigurations = {
      ns1 = mkHost ./hosts/ns1;
      ns2 = mkHost ./hosts/ns2;
      sso = mkHost ./hosts/sso;
      immich = mkHost ./hosts/immich;
      nextcloud = mkHost ./hosts/nextcloud;
    };
  };
}
