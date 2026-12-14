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
  imageDigest = "sha256:a79b63a1439fb97f56f1029996d85769660f739127ea1137e7f633b95aed9b93";
  sha256 = "sha256-4AonbGYtwg9mE20C863fS3p7BgCGLIyUl/Yokhs5Au0=";
  finalImageName = "kali";
  finalImageTag = "pinned";
}
