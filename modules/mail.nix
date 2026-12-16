{ config, ... }:
{
  programs.msmtp = {
    enable = true;
  };

  environment.etc."msmtprc".enable = false;
  sops.secrets.msmtprc = {
    path = "/etc/msmtprc";
    mode = "0644";
  };

  environment.etc.aliases.text = ''
    default: alerts+${config.networking.hostName}@${config.networking.domain}
  '';
}
