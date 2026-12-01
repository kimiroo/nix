# desktop 전용: 이 기기가 쓸 모듈만 import
{ ... }:
{
  imports = [
    ./configuration.nix   # 설치기가 만든 원본 (hardware-configuration.nix를 안에서 import함)
    ../../modules/nvidia.nix
  ];
}
