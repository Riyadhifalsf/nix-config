{ config, pkgs, ... }:

{
  networking.firewall.interfaces.wlo1.allowedTCPPorts = [ 80 ];

  services.mysql = {
    enable = true;
    package = pkgs.mariadb;
  };

  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_16;
    ensureDatabases = [ "website_db" ];
    ensureUsers = [
      {
        name = "website_app";
      }
    ];
  };

  services.phpfpm.pools.www = {
    user = "wwwrun";
    group = "wwwrun";
    phpPackage = pkgs.unstable.php;
    settings = {
      "listen.owner" = "wwwrun";
      "listen.group" = "wwwrun";
      "listen.mode" = "0660";
      "pm" = "dynamic";
      "pm.max_children" = 5;
      "pm.start_servers" = 2;
      "pm.min_spare_servers" = 1;
      "pm.max_spare_servers" = 3;
    };
  };

  services.httpd = {
    enable = true;
    enablePHP = false;
    extraModules = [ "proxy_fcgi" "rewrite" ];
    adminAddr = "babeh@localhost";
    virtualHosts."localhost" = {
      documentRoot = "/var/www";
      locations."/adminer.php" = {
        alias = "${pkgs.adminer}/adminer.php";
      };
      extraConfig = ''
        <Directory "/var/www">
          Options FollowSymLinks Indexes
          AllowOverride All
          DirectoryIndex index.php index.html
          Require all granted
        </Directory>
        <Directory "/var/www/phpmyadmin">
          Require local
        </Directory>
        <FilesMatch "(^\\.|\\.env$|\\.sql$|\\.bak$|\\.before-db-link-|\\.dump$)">
          Require all denied
        </FilesMatch>
        <DirectoryMatch "/\\.git(/|$)">
          Require all denied
        </DirectoryMatch>
        <FilesMatch "\\.php$">
          SetHandler "proxy:unix:${config.services.phpfpm.pools.www.socket}|fcgi://localhost/"
        </FilesMatch>
      '';
    };
  };

  environment.systemPackages = [ pkgs.adminer ];
}
