# RTX 4070 Ti Super (Ada) — 오픈 커널 모듈 사용, 커널은 기본(LTS) 유지
{ ... }:
{
  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    open = true;
    modesetting.enable = true;
    nvidiaSettings = true;
  };
}
