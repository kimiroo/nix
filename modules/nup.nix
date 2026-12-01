# nup: pull → 입력 업데이트 → "NVIDIA 오픈 모듈이 공식 캐시에 올라와 있는" 가장 최신 커널 선택
#      → 빌드·적용 → kernel.json/flake.lock 커밋·푸시
# 공식 Hydra가 빌드에 성공한 조합만 cache.nixos.org에 올라오므로,
# 캐시에 있는지 = NVIDIA가 그 커널에서 빌드된다는 검증 결과. 로컬 컴파일 없이 조회만 함.
{ pkgs, ... }:
{
  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "nup";
      runtimeInputs = with pkgs; [ git jq ];
      text = ''
        REPO=~/nixos
        NVHOST=yongj-desktop        # NVIDIA 기기 기준으로 커널을 고름 (어느 기기에서 돌려도 동일)
        CACHE=https://cache.nixos.org
        cd "$REPO"

        git pull --rebase --autostash
        nix flake update

        cands=$(nix eval --json ".#nixosConfigurations.$NVHOST.pkgs.linuxKernel.packages" \
          --apply 'ps: builtins.filter (n: builtins.match "linux_[0-9]+_[0-9]+" n != null) (builtins.attrNames ps)' \
          | jq -r '.[]' | sort -t_ -k2,2n -k3,3n -r | head -n 3)

        picked=""
        for k in $cands; do
          out=$(nix eval --raw ".#nixosConfigurations.$NVHOST.pkgs.linuxKernel.packages.$k.nvidiaPackages.stable.open.outPath" 2>/dev/null) || continue
          if nix path-info --store "$CACHE" "$out" >/dev/null 2>&1; then
            picked=$k; break
          fi
          echo ">> $k: NVIDIA 모듈 캐시에 없음 — 다음 후보"
        done

        if [ -n "$picked" ]; then
          echo ">> kernel: $picked"
          printf '{ "kernel": "%s" }\n' "$picked" > kernel.json
        else
          echo ">> 검증된 후보 없음 — 커널은 기존 kernel.json 유지"
        fi

        sudo nixos-rebuild switch --flake "$REPO"

        git add flake.lock kernel.json
        if ! git diff --cached --quiet; then
          git commit -m "update: kernel=$(jq -r .kernel kernel.json)"
          git push
        fi
      '';
    })
  ];
}
