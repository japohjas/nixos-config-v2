{
  description = "NixOS flake + home-manager + nixos-hardware";

  inputs = {
    # nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # Vaihtamalla tähän (.../nixexprs.tar.zst) latauskoot pienenevät 20 %
    # Lataus tulee suoraan NixOS-projektin omalta palvelimelta
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    # nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    home-manager = {
      # url = "github:nix-community/home-manager/master";
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
  };

  outputs = { self, nixpkgs, home-manager, nixos-hardware, ... }@inputs:
    let
      system = "x86_64-linux";

      mkHost = {
        hostname,
        username,
        diskuuid ? "",
        stateVersion ? "26.11",
        hardwareModules ? [],
        homeModules
      }: nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs hostname username diskuuid stateVersion; };
        modules = [
          ./hosts/${hostname}/configuration.nix
          home-manager.nixosModules.home-manager

          # Home Manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs hostname username diskuuid stateVersion; };
            home-manager.users.${username} = {
              home.username = username;
              home.homeDirectory = "/home/${username}";
              home.stateVersion = stateVersion;
              programs.home-manager.enable = true;
              imports = [ ./users/${username}/home.nix ] ++ homeModules; # home-moduulit lisätään käyttäjäkohtaisiin asetuksiin
            };
          }
        ] ++ hardwareModules; # Lisätään laitteistoprofiilit moduulilistaan
      };
    in
    {
      nixosConfigurations = {
        um790pro = mkHost {
          hostname = "um790pro";
          username = "jari";
          diskuuid = ""; # Varmuuskopiolevyn UUID
          stateVersion = "26.11"; # Asennusajankohta / yhteensopivuusversio,
          hardwareModules = [
            nixos-hardware.nixosModules.minisforum-um790-pro
          ];
          homeModules = [
            ./modules/home/gimp.nix
            ./modules/home/git.nix
            ./modules/home/mpv-plasma.nix
            ./modules/home/vscode.nix
            # ./modules/home/yt-dlp.nix
          ];
        };

      nuc8i5 = mkHost {
          hostname = "nuc8i5";
          username = "paivi";
          diskuuid = ""; # Varmuuskopiolevyn UUID
          stateVersion = "26.11"; # Asennusajankohta / yhteensopivuusversio
          hardwareModules = [
            nixos-hardware.nixosModules.intel-nuc-8i7beh
          ];
          homeModules = [
            # ./modules/home/gimp.nix
            # ./modules/home/git.nix
            ./modules/home/mpv-plasma.nix
            # ./modules/home/vscode.nix
            # ./modules/home/yt-dlp.nix
          ];
        };

        acer-v3 = mkHost {
          hostname = "acer-v3";
          username = "helmi";
          diskuuid = "c732283f-0ac9-4ce8-83cb-bb9f71198518"; # Varmuuskopiolevyn UUID
          stateVersion = "26.11";  # Asennusajankohta / yhteensopivuusversio
          hardwareModules = [
            nixos-hardware.nixosModules.common-cpu-intel
            nixos-hardware.nixosModules.common-gpu-intel
            # nixos-hardware.nixosModules.common-pc-laptop
            # nixos-hardware.nixosModules.common-pc-laptop-ssd
          ];
          homeModules = [
            ./modules/home/gimp.nix
            # ./modules/home/git.nix
            ./modules/home/mpv-acer-v3.nix
            # ./modules/home/vscode.nix
          ];
        };
      };
    };
}
