inputs: { pkgs, ... }:

{

    services.desktopManager.gnome.enable = true;

    services.xserver.xkb = {
        layout = "gb";
        variant = "";
    };

    services.gnome.core-apps.enable = false;
    services.gnome.core-developer-tools.enable = false;
    services.gnome.games.enable = false;
    environment.gnome.excludePackages = with pkgs; [ gnome-tour gnome-user-docs ];

    programs.dconf.enable = true;

}
