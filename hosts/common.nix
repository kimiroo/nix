# 모든 기기 공통 설정
{ hostname, pkgs, lib, ... }:
{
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

  # 매일 업데이트: pull → lock 갱신 → 빌드 → 커밋·푸시
  environment.shellAliases.nup =
    "git -C ~/nixos pull --rebase && nix flake update --flake ~/nixos && sudo nixos-rebuild switch --flake ~/nixos && git -C ~/nixos commit -am 'flake.lock update' && git -C ~/nixos push";
  # 업데이트 없이 설정만 적용
  environment.shellAliases.nsw = "sudo nixos-rebuild switch --flake ~/nixos";
}
