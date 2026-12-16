{ unstable, pkgs, config, lib, ... }:
{
  services.nextcloud = {
    enable = true;

    hostName = config.networking.fqdn;

    https = true;

    database.createLocally = true;

    appstoreEnable = true;
    autoUpdateApps.enable = true;

    imaginary.enable = true;
    settings.preview_format = "webp";

    config = {
      dbtype = "pgsql";
    };

    configureRedis = true;

    maxUploadSize = "2G";

    phpOptions = {
      "opcache.interned_strings_buffer" = "16";
    };

    phpExtraExtensions = all: [ all.apcu ];

    settings = {
      default_phone_region = "DE";
      log_type = "systemd";
      trusted_proxies = [ "127.0.0.1" ];
      trusted_domains = [ config.networking.fqdn ];
      "memcache.local" = "\\OC\\Memcache\\APCu";
    };
  };

  services.onlyoffice = {
    enable = true;
    hostname = "office.${config.services.nextcloud.hostName}";
    wopi = true;
    securityNonceFile = config.sops.secrets.onlyoffice-security-nonce.path;
    jwtSecretFile = config.sops.secrets.onlyoffice-jwt-secret.path;
  };

  sops.secrets = {
    onlyoffice-security-nonce = {
      group = "nginx";
      mode = "0440";
    };
    onlyoffice-jwt-secret = {
      group = "nginx";
      mode = "0440";
    };
  };

  services.nginx.virtualHosts = {
    "${config.services.nextcloud.hostName}" = {
      forceSSL = true;
      enableACME = true;
    };
    "office.${config.services.nextcloud.hostName}" = {
      forceSSL = true;
      enableACME = true;
    };
  };

  security.acme.certs = {
    "${config.services.nextcloud.hostName}" = {
      domain = config.services.nextcloud.hostName;

      dnsProvider = "cloudflare";
      environmentFile = config.sops.secrets.cloudflare-api-token-env.path;

      webroot = null;
    };
    "office.${config.services.nextcloud.hostName}" = {
      domain = config.services.onlyoffice.hostname;

      dnsProvider = "cloudflare";
      environmentFile = config.sops.secrets.cloudflare-api-token-env.path;

      webroot = null;
    };
  };

  networking.firewall.allowedTCPPorts = [
    80
    443
  ];
}
