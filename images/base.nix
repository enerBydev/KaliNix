# Base Kali Linux anclada por digest — REPRODUCIBILIDAD GARANTIZADA.
#
# ACTUALIZAR (solo vía PR automático digest-update.yml o manualmente):
#   nix run nixpkgs#nix-prefetch-docker -- \
#     --image-name kalilinux/kali-rolling --image-tag latest --arch amd64 --os linux
#
# Gotcha conocido: nix-prefetch-docker a veces devuelve un hash incorrecto;
# si el build falla con "invalid hash", copiar el hash EXACTO que Nix sugiere
# en el mensaje de error (ver docs/public/troubleshooting.md).
#
# Estado: anclado al snapshot semanal del 2026-11-16 (digest 1ff4a2be...).
{ pkgs }:
pkgs.dockerTools.pullImage {
  imageName = "kalilinux/kali-rolling";
  imageDigest = "sha256:84f3e2652478d27ec240743a5935be6948c409e099207f407517f7891ab56321";
  sha256 = "sha256-RvZj2PNJSus248iDbRgm8hvemIYAwCJlY+pvURYFgAg=";
  finalImageName = "kali";
  finalImageTag = "pinned";
}
