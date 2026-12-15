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
    };

}
