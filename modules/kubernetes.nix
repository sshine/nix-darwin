{ ... }:
{
  darwinSystemModules = [
    (
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          k9s
          kubectl
          kubectx
          kubernetes-helm
          kubeseal
          kustomize
          yq-go
          ytt

          git-lfs
        ];
      }
    )
  ];
}
