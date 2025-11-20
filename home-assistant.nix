{ config, pkgs, lib, ... }:

{
  services.home-assistant = {
    enable = true;
    configDir = "/var/lib/hass";
    customComponents = [
    ]; 
    extraComponents = [
      "default_config"
      "met"
      "radio_browser"
      "google_translate"
      "esphome"
      "mqtt"
      "zha"
      "tasmota"
      "shelly"
    ];
    package = (pkgs.home-assistant.override {
      extraPackages = ps: 
        let 
          magicattr = ps.buildPythonPackage rec {
            pname = "magicattr";
            version = "0.1.6";
            format = "wheel"; 
            src = pkgs.fetchurl {
              url = "https://files.pythonhosted.org/packages/2a/7e/76b7e0c391bee7e9273725c29c8fe41c4df62a215ce58aa8e3518baee0bb/magicattr-0.1.6-py2.py3-none-any.whl";
              hash = "sha256-2WsY7kW17oOwnBfhXTRZpk3mLVOICML3EYJ3fdnbu98=";
            };
            doCheck = false;
          };
          aiohubspace = ps.buildPythonPackage rec {
            pname = "aiohubspace";
            version = "1.2.0"; 
            format = "pyproject";

            src = pkgs.python3Packages.fetchPypi {
              inherit pname version;
              sha256 = "48b293f2f9fac0318b95acf2d80f7e744a50cd2ca1ac9a0ccd4c2a70d3e3366c"; 
            };
            nativeBuildInputs = [
              ps.hatchling
            ]; 
            propagatedBuildInputs = with ps; [
              aiohttp
              requests
              tenacity
              beautifulsoup4 
            ];

            doCheck = false;
          };

        in [
          # Custom Packages
          magicattr
          aiohubspace

          # Standard Packages
          ps.gtts
          ps.getmac
          ps.aiogithubapi
          ps.gehomesdk
          ps.govee-local-api
          ps.govee-ble
       ];
    }).overrideAttrs (oldAttrs: {
      doCheck = false;
      doInstallCheck = false;
    });    


    config = null;
    lovelaceConfigWritable = true;
  };

  systemd.tmpfiles.rules = [
    "d /var/lib/hass 0750 hass hass -"
  ];

  networking.firewall = {
    allowedTCPPorts = [ 80 8123 ];
    allowedUDPPorts = [ 5353 ];
  };

  # Nginx reverse proxy
  services.nginx.virtualHosts."ha.dream.hole.exposed" = {
    locations."/" = {
      proxyPass = "http://127.0.0.1:8123";
      proxyWebsockets = true;
      extraConfig = ''
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
      '';
    };
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    publish = {
      enable = true;
      addresses = true;
      domain = true;
      hinfo = true;
      userServices = true;
      workstation = true;
    };
  };
}
