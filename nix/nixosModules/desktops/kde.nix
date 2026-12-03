inputs: { lib, pkgs, ... }:

{

    services.desktopManager.plasma6.enable = true;

    services.xserver.xkb = {
        layout = "gb";
        variant = "";
    };

    environment.plasma6.excludePackages = with pkgs.kdePackages; [
        aurorae
        plasma-browser-integration
        plasma-workspace-wallpapers
        konsole
        (lib.getBin qttools)
        ark
        elisa
        gwenview
        okular
        kate
        ktexteditor
        khelpcenter
        dolphin
        baloo-widgets
        dolphin-plugins
        spectacle
        ffmpegthumbs
        krdp
        kconfig
        qtbase
        plasma-keyboard
        qtvirtualkeyboard
        qrca
        qtsensors
        discover
    ];

    security.pam.services.login.kwallet.enable = lib.mkForce false;
    security.pam.services.kde.kwallet.enable = lib.mkForce false;

}
