{ pkgs, lib, config, ... }:

let
    defaultUser = "git";
    cfg = config.env.homeServer.services.forgejo;

    forgejoProxy = pkgs.writeShellApplication {
        name = "forgejo-proxy";
        runtimeInputs = [ pkgs.podman ];
        text = ''
            exec podman exec -i \
                --env SSH_ORIGINAL_COMMAND="''${SSH_ORIGINAL_COMMAND:-}" \
                --env GIT_PROTOCOL="''${GIT_PROTOCOL:-}" \
                forgejo /app/gitea/gitea "$@"
        '';
    };

    forgejoImage = pkgs.dockerTools.pullImage {
        imageName = "codeberg.org/forgejo/forgejo";
        imageDigest = "sha256:e35dcbe7539384afe5e90c42bb2a59c03763cfd971c0e4c46691638fc9415bcd";
        hash =
            if pkgs.go.GOARCH == "amd64" then "sha256-fPVidu0STMf/y0yG4es46jWhFp5RoFyPW/6k9TQDVOw="
            else if pkgs.go.GOARCH == "arm64" then "sha256-cwZ1ZtRsgmUGy6rafxnVi5BTeUVcSykBzKcLLLG0nJI="
            else "";
        finalImageName = "codeberg.org/forgejo/forgejo";
        finalImageTag = "17-rootless";
    };
in
{
    options.env.homeServer.services.forgejo = {

        enable = lib.mkEnableOption "forgejo";

        serviceLocation = lib.mkOption {
            type = lib.types.str;
            default = "${config.env.homeServer.servicesLocation}/forgejo";
        };

        dataLocation = lib.mkOption {
            type = lib.types.str;
            default = "${cfg.serviceLocation}/data";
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
                description = "Forgejo service runner";
                linger = true;
                home = cfg.serviceLocation;
                createHome = true;
                autoSubUidGidRange = true;
                shell = pkgs.bashInteractive;
            };
        };

        virtualisation.oci-containers.containers = {
            # container needs host ca certs and dns to find and authenticate pocketid.home
            forgejo = {
                image = "${forgejoImage.imageName}:${forgejoImage.imageTag}";
                imageFile = forgejoImage;
                environment = {
                    SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";
                    FORGEJO__server__START_SSH_SERVER = "false";
                    FORGEJO__server__SSH_AUTHORIZED_KEYS_COMMAND_TEMPLATE = "${forgejoProxy}/bin/forgejo-proxy --config={{.CustomConf}} serv key-{{.Key.ID}}";
                    FORGEJO__oauth2_client__ENABLE_AUTO_REGISTRATION = "true";
                    FORGEJO__oauth2_client__USERNAME = "preferred_username";
                    FORGEJO__oauth2_client__ACCOUNT_LINKING = "auto";
                };
                volumes = [
                    "/etc/ssl/certs/ca-bundle.crt:/etc/ssl/certs/ca-certificates.crt:ro"
                    "/etc/localtime:/etc/localtime:ro"
                    "${cfg.dataLocation}:/var/lib/gitea:rw"
                ];
                ports = [
                    "3000:3000/tcp"
                ];
                log-driver = "journald";
                extraOptions = [
                    "--userns=keep-id:uid=1000,gid=1000"
                    "--network-alias=forgejo"
                    "--network=forgejo"
                    "--add-host=pocketid.home:host-gateway"
                ];
                podman.user = cfg.user;
            };
        };

        env.containerGroups = {
            forgejo = {
                user = cfg.user;
                networks = {
                    forgejo = {};
                };
                containers = [ "forgejo" ];
            };
        };

        services.openssh.extraConfig = ''
            Match user ${cfg.user}
                AcceptEnv GIT_PROTOCOL
                AuthorizedKeysFile ${cfg.dataLocation}/git/.ssh/authorized_keys
        '';

    };
}
