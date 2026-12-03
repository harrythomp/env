inputs: { pkgs, ... }:

{

    programs.kdeconnect.enable = true;

    evironment.systemPackages = with pkgs; [
        kdePackages.qttools
    ];

    security.pam.services.login.kwallet.enable = lib.mkForce false;
    security.pam.services.kde.kwallet.enable = lib.mkForce false;

}
