inputs:

{

    services.tailscale = {
        enable = true;
        extraSetFlags = [ "--netfilter-mode=nodivert" ]; # Disable tailscale firewall bypass
    };

}
