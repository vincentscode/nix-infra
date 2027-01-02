{
  description = "nix-infra";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # TODO: remove once https://github.com/NixOS/nixpkgs/pull/580618 is merged
    nixpkgs-authentik-mr.url = "github:NixOS/nixpkgs/pull/580618/merge";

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

  outputs = { self, nixpkgs, nixpkgs-unstable, nixpkgs-authentik-mr, comin, sops-nix }:
  let
    system = "x86_64-linux";
    flakeUrl = "https://github.com/vincentscode/nix-infra.git";

    pkgs = import nixpkgs {
      inherit system;
      overlays = [];
    };

    # TODO: remove once https://github.com/NixOS/nixpkgs/pull/580618 is merged
    nixpkgs-authentik-mr-overlay = final: prev: {
      authentik = nixpkgs-authentik-mr.legacyPackages.${final.stdenv.hostPlatform.system}.authentik;
    };
    unstable = import nixpkgs-unstable {
      inherit system;
      overlays = [ nixpkgs-authentik-mr-overlay ];
    };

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
