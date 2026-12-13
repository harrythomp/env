{ pkgs, lib, config, ... }:

let
    defaultUser = "navidrome";
    cfg = config.env.homeServer.services.navidrome;

    navidromeImage = pkgs.dockerTools.pullImage {
        imageName = "navidrome/navidrome";
        imageDigest = "sha256:9e53a54af883627d7c4ca54a7a11c804e4b89844544eb715656fa93badce0ce4";
        hash =
            if pkgs.go.GOARCH == "amd64" then "sha256-WWtWWIi/JxHHg/ry13Hgn2ZGu95hG9hmD0xsYLXHN5Y="
            else if pkgs.go.GOARCH == "arm64" then "sha256-01P8LvVB/6hOLc798CSOMqDAHaIWWjzmlBgpw/2OkI0="
            else "";
        finalImageName = "navidrome/navidrome";
        finalImageTag = "0.65.0";
    };
in
{
    options.env.homeServer.services.navidrome = {

        enable = lib.mkEnableOption "navidrome";

        serviceLocation = lib.mkOption {
            type = lib.types.str;
            default = "${config.env.homeServer.servicesLocation}/navidrome";
        };

        musicLocation = lib.mkOption {
            type = lib.types.str;
            default = "${cfg.serviceLocation}/music";
        };

        dataLocation = lib.mkOption {
            type = lib.types.str;
            default = "${cfg.serviceLocation}/data";
        };

        backupLocations = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [ cfg.musicLocation cfg.dataLocation ];
        };

        backup = lib.mkOption {
            type = lib.types.bool;
            default = config.env.homeServer.backup;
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
                description = "Navidrome service runner";
                linger = true;
                home = cfg.serviceLocation;
                createHome = true;
                autoSubUidGidRange = true;
            };
        };

        virtualisation.oci-containers.containers = {
            navidrome = {
                image = "${navidromeImage.imageName}:${navidromeImage.imageTag}";
                imageFile = navidromeImage;
                environment = {
                    ND_EXTAUTH_TRUSTEDSOURCES = "10.89.0.1/24";
                    ND_EXTAUTH_USERHEADER = "Remote-User";
                    ND_EXTAUTH_LOGOUTURL = "https://navidrome.home/oauth2/sign_out";
                };
                volumes = [
                    "${cfg.dataLocation}:/data:rw"
                    "${cfg.musicLocation}:/music:ro"
                ];
                ports = [
                    "4533:4533/tcp"
                ];
                log-driver = "journald";
                extraOptions = [
                    "--userns=keep-id"
                    "--network-alias=navidrome"
                    "--network=navidrome"
                ];
                podman.user = cfg.user;
            };
        };

        env.containerGroups = {
            navidrome = {
                user = cfg.user;
                networks = {
                    navidrome = {};
                };
                containers = [ "navidrome" ];
            };
        };

    };
}
