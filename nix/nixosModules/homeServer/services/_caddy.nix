{ pkgs, lib, config, ... }:

let
    defaultUser = "caddy";
    cfg = config.env.homeServer.services.caddy;

    caddyImage = pkgs.dockerTools.pullImage {
        imageName = "caddy";
        imageDigest = "sha256:4e2425f6009577e7c651010f16679c28f7d12df3e7b1914f941a7a3370746b3c";
        hash =
            if pkgs.go.GOARCH == "amd64" then "sha256-GsF+CxRAtC42ZKq+sSIjd+1QxVMUs8Oev+NSDz5mw+Y="
            else if pkgs.go.GOARCH == "arm64" then "sha256-JKeDkHSQAD/bJrk2MuCXauUVgWfnT0k5JiTeF/u8YeQ="
            else "";
        finalImageName = "caddy";
        finalImageTag = "2.11.9";
    };
in
{
    options.env.homeServer.services.caddy = {

        enable = lib.mkEnableOption "caddy";

        serviceLocation = lib.mkOption {
            type = lib.types.str;
            default = "${config.env.homeServer.servicesLocation}/caddy";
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
                description = "Caddy service runner";
                linger = true;
                home = cfg.serviceLocation;
                createHome = true;
                autoSubUidGidRange = true;
            };
        };

        virtualisation.oci-containers.containers = {
            caddy = 
            let
                caddyConfig = pkgs.writeTextDir "Caddyfile" ''
                    immich.home {
                        tls internal
                        reverse_proxy http://host.containers.internal:2283
                    }

                    radicale.home {
                        tls internal
                        reverse_proxy http://host.containers.internal:5232
                    }

                    pocketid.home {
                        tls internal
                        reverse_proxy http://host.containers.internal:1411
                    }

                    dns.home {
                        tls internal
                        reverse_proxy http://host.containers.internal:5380
                    }

                    forgejo.home {
                        tls internal
                        reverse_proxy http://host.containers.internal:3000
                    }

                    navidrome.home {
                        tls internal

                        request_header -Remote-User

                        handle /oauth2/* {
                            reverse_proxy http://host.containers.internal:4180 {
                                header_up X-Real-IP {remote_host}
                                header_up X-Forwarded-Uri {uri}
                            }
                        }

                        handle {
                            @protected not path /share/* /rest/*

                            forward_auth @protected http://host.containers.internal:4180 {
                                uri /oauth2/auth

                                header_up X-Real-IP {remote_host}

                                copy_headers {
                                    X-Auth-Request-Preferred-Username>Remote-User
                                }

                                @error status 401
                                handle_response @error {
                                    redir * /oauth2/sign_in?rd={scheme}://{host}{uri}
                                }
                            }

                            reverse_proxy http://host.containers.internal:4533
                        }
                    }
                '';
            in
            {
                image = "${caddyImage.imageName}:${caddyImage.imageTag}";
                imageFile = caddyImage;
                volumes = [
                    "${caddyConfig}:/etc/caddy:ro"
                    "caddy_data:/data:rw"
                    "caddy_config:/config:rw"
                ];
                ports = [
                    "8080:80/tcp"
                    "4443:443/tcp"
                ];
                log-driver = "journald";
                extraOptions = [
                    "--network-alias=caddy"
                    "--network=caddy"
                ];
                podman.user = cfg.user;
            };
        };

        env.containerGroups = {
            caddy = {
                user = cfg.user;
                networks = {
                    caddy = {};
                };
                volumes = {
                    caddy_data = {};
                    caddy_config = {};
                };
                containers = [ "caddy" ];
            };
        };

        networking.nat = lib.mkIf (config.env.homeServer.externalInterface != null) {
            enable = true;
            extraCommands = ''
               iptables -w -t nat -A nixos-nat-pre \
                 -i ${config.env.homeServer.externalInterface} \
                 -p tcp --dport 80 \
                 -j REDIRECT --to-ports 8080
               iptables -w -t nat -A nixos-nat-pre \
                 -i ${config.env.homeServer.externalInterface} \
                 -p tcp --dport 443 \
                 -j REDIRECT --to-ports 4443
              iptables -t nat -A OUTPUT -o lo -p tcp --dport 80 -j REDIRECT --to-port 8080
              iptables -t nat -A OUTPUT -o lo -p tcp --dport 443 -j REDIRECT --to-port 4443
            '';
        };

    };
}
