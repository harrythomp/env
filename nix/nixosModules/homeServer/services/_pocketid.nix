{ pkgs, lib, config, ... }:

let
    defaultUser = "pocketid";
    cfg = config.env.homeServer.services.pocketid;

    pocketidImage = pkgs.dockerTools.pullImage {
        imageName = "pocketid/pocket-id";
        imageDigest = "sha256:1245337d448f53626d7dad60babd8971360ffc1feef7950a49664b6ba69d7002";
        hash =
            if pkgs.go.GOARCH == "amd64" then "sha256-UgehBhcbgnm041WsLnoCAoJOCUbQBzAoG8LYu0fM+Hg="
            else if pkgs.go.GOARCH == "arm64" then "sha256-YYIc+4VH1TIspGGH+lrggzGviElPy80Beu8fdWBpJi8="
            else "";
        finalImageName = "pocketid/pocket-id";
        finalImageTag = "v3";
    };
in
{
    options.env.homeServer.services.pocketid = {

        enable = lib.mkEnableOption "pocketid";

        serviceLocation = lib.mkOption {
            type = lib.types.str;
            default = "${config.env.homeServer.servicesLocation}/pocketid";
        };

        dataLocation = lib.mkOption {
            type = lib.types.str;
            default = "${cfg.serviceLocation}/data";
        };

        envLocation = lib.mkOption {
            type = lib.types.str;
            default = "/run/secrets/pocketid-env";
        };

        backupLocations = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [ cfg.dataLocation ];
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
                description = "Pocketid service runner";
                linger = true;
                home = cfg.serviceLocation;
                createHome = true;
                autoSubUidGidRange = true;
            };
        };

        virtualisation.oci-containers.containers = {
            pocketid = {
                image = "${pocketidImage.imageName}:${pocketidImage.imageTag}";
                imageFile = pocketidImage;
                environmentFiles = [
                    cfg.envLocation
                ];
                environment = {
                    APP_URL = "https://pocketid.home";
                };
                volumes = [
                    "${cfg.dataLocation}:/app/data"
                    "pocketid_cache:/app/cache"
                ];
                ports = [
                    "1411:1411/tcp"
                ];
                log-driver = "journald";
                extraOptions = [
                    "--userns=keep-id"
                    "--health-cmd=/app/pocket-id healthcheck"
                    "--network-alias=pocketid"
                    "--network=pocketid"
                ];
                podman.user = cfg.user;
            };
        };

        env.containerGroups = {
            pocketid = {
                user = cfg.user;
                networks = {
                    pocketid = {};
                };
                volumes = {
                    pocketid_cache = {};
                };
                containers = [ "pocketid" ];
            };
        };

    };
}
