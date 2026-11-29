inputs: { pkgs, ... }:

{

    users.users.charlie = {
        isNormalUser = true;
        description = "Charlie";
        extraGroups = [ "networkmanager" ];
        shell = pkgs.fish;
        initialHashedPassword = "$y$j9T$hCpLiJrJHt90mNBgomnt1/$pbcbza153ZmDD1lVVhxPVG41Gscwu129w0Qh.9ybgS6";
    };

    programs.fish.enable = true;

}
