{
  description = "Yongjun's NixOS config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs, ... }@inputs:
    let
      # 기기 추가 = 여기 이름 하나 + hosts/<이름>/ 폴더 하나
      hosts = [ "yongj-desktop" ];
    in {
      nixosConfigurations = nixpkgs.lib.genAttrs hosts (name:
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; hostname = name; };
          modules = [
            ./hosts/common.nix
            ./hosts/${name}
          ];
        });
    };
}
