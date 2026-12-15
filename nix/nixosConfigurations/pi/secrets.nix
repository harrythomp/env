inputs: { config, ... }:

{

    imports = [
        inputs.sops-nix.nixosModules.default
    ];

    sops.age.sshKeyPaths = [];
    sops.gnupg.sshKeyPaths = [];

    sops.age.keyFile = "/var/lib/age/key";

    sops.defaultSopsFile = "${inputs.secrets}/sops/${config.networking.hostName}.yaml";

    sops.secrets = {
        "syncthing-key" = {
            owner = config.env.homeServer.services.syncthing.user;
        };
        "syncthing-cert" = {
            owner = config.env.homeServer.services.syncthing.user;
        };
        "restic-env" = {
            sopsFile = "${inputs.secrets}/sops/homeserver.yaml";
        };
        "immich-env" = {
            owner = config.env.homeServer.services.immich.user;
            sopsFile = "${inputs.secrets}/sops/homeserver.yaml";
        };
        "pocketid-env" = {
            owner = config.env.homeServer.services.pocketid.user;
            sopsFile = "${inputs.secrets}/sops/homeserver.yaml";
        };
        "oauth2proxy-env" = {
            owner = config.env.homeServer.services.oauth2proxy.user;
            sopsFile = "${inputs.secrets}/sops/homeserver.yaml";
        };
    };

}
