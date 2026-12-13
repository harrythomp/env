{ pkgs, lib, config, ... }:

let
    defaultUser = "oauth2proxy";
    cfg = config.env.homeServer.services.oauth2proxy;

    oauth2proxyImage = pkgs.dockerTools.pullImage {
        imageName = "quay.io/oauth2-proxy/oauth2-proxy";
        imageDigest = "sha256:c3415e8660af553f5e18f5d90db050614c02493c0ac6260ac59442f6d9b12048";
        hash =
            if pkgs.go.GOARCH == "amd64" then "sha256-iSdanhT/Ik+drO7EdhFTv2qQSQwj56ra0abIStVDIio="
            else if pkgs.go.GOARCH == "arm64" then "sha256-A05uUBM8Fs3p+pSd6nGglsMV/LsfZMQRi0w4ZVh9g4Q="
            else "";
        finalImageName = "quay.io/oauth2-proxy/oauth2-proxy";
        finalImageTag = "v7.15.6";
    };
in
{
    options.env.homeServer.services.oauth2proxy = {

        enable = lib.mkEnableOption "oauth2proxy";

        serviceLocation = lib.mkOption {
            type = lib.types.str;
            default = "${config.env.homeServer.servicesLocation}/oauth2proxy";
        };

        envLocation = lib.mkOption {
            type = lib.types.str;
            default = "/run/secrets/oauth2proxy-env";
        };

        backupLocations = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [];
        };

        backup = lib.mkOption {
            type = lib.types.bool;
            default = false;
        };

        user = lib.mkOption {
            type = lib.types.str;
            default = defaultUser;
        };

    };

    config = lib.mkIf cfg.enable {

        users = lib.mkIf (cfg.user == defaultUser) {
            groups.${defaultUser} = {};
            users.${defaultUser} = {
                isSystemUser = true;
                group = defaultUser;
                description = "Oauth2proxy service runner";
                linger = true;
                home = cfg.serviceLocation;
                createHome = true;
                autoSubUidGidRange = true;
            };
        };

        virtualisation.oci-containers.containers = {
            # container needs host ca certs and dns to find and authenticate pocketid.home
            oauth2proxy = {
                image = "${oauth2proxyImage.imageName}:${oauth2proxyImage.imageTag}";
                imageFile = oauth2proxyImage;
                environmentFiles = [
                    cfg.envLocation
                ];
                environment = {
                    SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";

                    OAUTH2_PROXY_PROVIDER = "oidc";
                    OAUTH2_PROXY_PROVIDER_DISPLAY_NAME = "Pocket ID";
                    OAUTH2_PROXY_OIDC_ISSUER_URL = "https://pocketid.home";
                    OAUTH2_PROXY_SCOPE = "openid email profile";
                    OAUTH2_PROXY_CODE_CHALLENGE_METHOD = "S256";
                    OAUTH2_PROXY_WHITELIST_DOMAINS = "navidrome.home";

                    OAUTH2_PROXY_HTTP_ADDRESS = "0.0.0.0:4180";
                    OAUTH2_PROXY_REVERSE_PROXY = "true";
                    OAUTH2_PROXY_TRUSTED_PROXY_IPS = "10.89.0.1";
                    OAUTH2_PROXY_SET_XAUTHREQUEST = "true";
                };
                volumes = [
                    "/etc/ssl/certs/ca-bundle.crt:/etc/ssl/certs/ca-certificates.crt:ro"
                ];
                ports = [
                    "4180:4180/tcp"
                ];
                log-driver = "journald";
                extraOptions = [
                    "--network-alias=oauth2proxy"
                    "--network=oauth2proxy"
                    "--add-host=pocketid.home:host-gateway"
                ];
                podman.user = cfg.user;
            };
        };

        env.containerGroups = {
            oauth2proxy = {
                user = cfg.user;
                networks = {
                    oauth2proxy = {};
                };
                containers = [ "oauth2proxy" ];
            };
        };

    };
}
