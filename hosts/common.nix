# 모든 기기 공통 설정
{ hostname, pkgs, lib, ... }:
{
  imports = [ ../modules/nup.nix ];

  networking.hostName = hostname;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true;

  boot.kernelPackages =
    pkgs.linuxKernel.packages.${(lib.importJSON ../kernel.json).kernel};

  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    gh
  ];

  # 업데이트 없이 설정만 적용
  environment.shellAliases.nsw = "sudo nixos-rebuild switch --flake ~/nixos";
}
