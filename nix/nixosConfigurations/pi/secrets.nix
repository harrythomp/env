inputs: { config, ... }:

{

    imports = [
        inputs.sops-nix.nixosModules.default
    ];

    sops.age.sshKeyPaths = [];
    sops.gnupg.sshKeyPaths = [];

    sops.age.keyFile = "/var/lib/age/key";

    sops.defaultSopsFile = ../../../secrets/${config.networking.hostName}.yml;

    sops.secrets = {
        "syncthing-key" = {
            owner = config.env.homeServer.services.syncthing.user;
        };
        "syncthing-cert" = {
            owner = config.env.homeServer.services.syncthing.user;
        };
        "restic-env" = {
            sopsFile = ../../../secrets/homeserver.yml;
        };
        "immich-env" = {
            owner = config.env.homeServer.services.immich.user;
            sopsFile = ../../../secrets/homeserver.yml;
        };
        "pocketid-env" = {
            owner = config.env.homeServer.services.pocketid.user;
            sopsFile = ../../../secrets/homeserver.yml;
        };
        "oauth2proxy-env" = {
            owner = config.env.homeServer.services.oauth2proxy.user;
            sopsFile = ../../../secrets/homeserver.yml;
        };
    };

}
