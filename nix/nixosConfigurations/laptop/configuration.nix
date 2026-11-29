{ self, ... }: { config, ... }:

{

    networking.hostName = "laptop";

    imports = [
        self.nixosModules.harryUser

        self.nixosModules.default
        self.nixosModules.battery
    ];

    env.homeServer = {
        services = {
            syncthing = {
                enable = true;
                user = "harry";
                serviceLocation = "/home/harry";
            };
        };
    };

    boot.loader = {
        efi.canTouchEfiVariables = true;
        systemd-boot.enable = true;
    };

    networking.firewall = {
        extraCommands = ''
            iptables -t nat -A PREROUTING -p tcp --dport 80 -j REDIRECT --to-port 8000
            iptables -t nat -A OUTPUT -o lo -p tcp --dport 80 -j REDIRECT --to-port 8000
        '';
    };

    # This value determines the NixOS release from which the default
    # settings for stateful data, like file locations and database versions
    # on your system were taken. It‘s perfectly fine and recommended to leave
    # this value at the release version of the first install of this system.
    # Before changing this value read the documentation for this option
    # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
    system.stateVersion = "23.05"; # Did you read the comment?

}
