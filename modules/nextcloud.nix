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
      allow_local_remote_servers = true;
      maintenance_window_start = 1;
      mail_smtpmode = "sendmail";
      mail_sendmailmode = "pipe";
      mail_domain = "schmandt.eu";
      mail_from_address = "noreply";
      serverid = 0;
    };
  };

  services.collabora-online = {
    enable = true;
    settings = {
      ssl = {
        enable = false;
        termination = true;
      };

      net = {
        listen = "loopback";
        post_allow.host = [ "::1" ];
      };

      storage.wopi = {
        "@allow" = true;
        host = [ config.services.nextcloud.hostName ];
      };

      server_name = "office.${config.services.nextcloud.hostName}";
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

      locations."/" = {
        proxyPass = "http://[::1]:${toString config.services.collabora-online.port}";
        proxyWebsockets = true;
      };
    };
  };

  security.acme.certs = {
    "${config.services.nextcloud.hostName}" = {
      domain = config.services.nextcloud.hostName;

      dnsProvider = "cloudflare";
      environmentFile = config.sops.secrets.cloudflare-api-token-env.path;

      webroot = null;

      extraDomainNames = [
        "office.${config.services.nextcloud.hostName}"
      ];
    };
  };

  networking.firewall.allowedTCPPorts = [
    80
    443
  ];
}
