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
        "nix-key" = {
            sopsFile = "${inputs.secrets}/sops/nix.yaml";
        };
    };

}
