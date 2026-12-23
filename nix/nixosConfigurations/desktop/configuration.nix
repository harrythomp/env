{ self, ... }: { config, ... }:

{

    networking.hostName = "desktop";

    nix.settings.secret-key-files = [ "/run/secrets/nix-key" ];

    boot.binfmt.emulatedSystems = [ "aarch64-linux" ]; # qemu emulation as a fallback for cross compiling

    imports = [
        self.nixosModules.harryUser
        self.nixosModules.charlieUser

        self.nixosModules.default
        self.nixosModules.moonshine
        self.nixosModules.ly
        self.nixosModules.flatpak
    ];

    env = {
        moonshine.user = "harry";
        homeServer = {
            services = {
                syncthing = {
                    enable = true;
                    user = "harry";
                    serviceLocation = "/home/harry";
                };
            };
        };
    };

    boot.loader = {
        efi.canTouchEfiVariables = true;
        systemd-boot.enable = true;
    };

    networking.firewall = {
        interfaces.${config.services.tailscale.interfaceName} = {
            allowedTCPPorts = [ 22 22000 ];
            allowedUDPPorts = [ 22000 ];
        };
        extraCommands = ''
            iptables -t nat -A OUTPUT -o lo -p tcp --dport 80 -j REDIRECT --to-port 8080
        '';
    };

    # This value determines the NixOS release from which the default
    # settings for stateful data, like file locations and database versions
    # on your system were taken. It‘s perfectly fine and recommended to leave
    # this value at the release version of the first install of this system.
    # Before changing this value read the documentation for this option
    # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
    system.stateVersion = "25.05"; # Did you read the comment?

}
