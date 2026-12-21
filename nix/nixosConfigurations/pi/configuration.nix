{ self, ... }@inputs: { config, lib, pkgs, ... }:

{

    networking.hostName = "pi";

    # nixpkgs.buildPlatform = "x86_64-linux"; # force system to be cross compiled from x86_64

    nix.settings.extra-trusted-public-keys = [ "desktop-1:M/8IrRXSg1f+qo6QkwFUfTfokNHNQ1d+Tx3oylDXvU0=" ];

    imports = [
        inputs.nixos-hardware.nixosModules.raspberry-pi-4

        self.nixosModules.adminUser
        self.nixosModules.base
        self.nixosModules.tailscale
        self.nixosModules.openssh
        self.nixosModules.scripts
        self.nixosModules.serverTools
        self.nixosModules.homeServer
        self.nixosModules.homeCA
    ];

    boot = {
        kernelPackages = lib.mkForce pkgs.linuxPackages;
        kernelParams = [
            "console=ttyS0,115200n8"
            "console=ttyAMA0,115200n8"
            "console=tty0"
        ];
        initrd.availableKernelModules = [
            "usbhid"
            "usb_storage"
            "pcie_brcmstb"
            "reset_raspberrypi"
        ];
        loader = {
            grub.enable = false;
            generic-extlinux-compatible.enable = true;
        };
    };

    hardware.enableRedistributableFirmware = true;
    powerManagement.cpuFreqGovernor = "ondemand";

    env.homeServer = {
        services = {
            syncthing.enable = true;
            immich.enable = true;
            navidrome.enable = true;
            radicale.enable = true;
            technitium.enable = true;
            caddy.enable = true;
            pocketid.enable = true;
            oauth2proxy.enable = true;
            forgejo.enable = true;
        };
        backup = true;
        externalInterface = config.services.tailscale.interfaceName;
    };

    users.users.syncthing = {
        openssh.authorizedKeys.keys = config.users.users.admin.openssh.authorizedKeys.keys;
        extraGroups = [ "sftp" ];
        createHome = lib.mkForce false; # /var/lib/syncthing must be owned by root for sftp chroot. openssh.nix module will create the directory
    };

    # Firewall

    services.tailscale.extraSetFlags = [ "--netfilter-mode=nodivert" ]; # Disable tailscale firewall bypass

    networking.firewall.interfaces.${config.env.homeServer.externalInterface} = {
        allowedTCPPorts = [ 22 5353 8080 4443 22000 ];
        allowedUDPPorts = [ 5353 22000 ];
    };

    # This value determines the NixOS release from which the default
    # settings for stateful data, like file locations and database versions
    # on your system were taken. It‘s perfectly fine and recommended to leave
    # this value at the release version of the first install of this system.
    # Before changing this value read the documentation for this option
    # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
    system.stateVersion = "24.11"; # Did you read the comment?

}
