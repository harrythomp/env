{
    description = "Nixos config flake";

    inputs = {
        nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";

        nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

        nixos-hardware = {
            url = "github:nixos/nixos-hardware/master";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        sops-nix = {
            url = "github:Mic92/sops-nix";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        session = {
            url = "git+https://forgejo.home/harry/session";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        secrets = {
            url = "git+https://forgejo.home/harry/secrets";
            flake = false;
        };
    };

    outputs = inputs:
    let
        loadFiles = import ./nix/util/loadFiles.nix;
        supportedSystems = [ "x86_64-linux" "aarch64-linux" ];
		eachSupportedSystem = inputs.nixpkgs.lib.genAttrs supportedSystems;
    in
    {
        nixosModules = loadFiles ./nix/nixosModules { args = inputs; };
        nixosConfigurations = loadFiles ./nix/nixosConfigurations { shallow = true; args = inputs; };
        packages = eachSupportedSystem (system: loadFiles ./nix/packages { shallow = true; args = inputs // { inherit system; }; });
        devShells = eachSupportedSystem (system: loadFiles ./nix/devShells { shallow = true; args = inputs // { inherit system; }; });
    };
}
