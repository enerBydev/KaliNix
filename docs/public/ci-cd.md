# CI/CD

Todo el pipeline corre en GitHub Actions (runners `ubuntu-24.04`); no depende de
ninguna máquina local para construir, verificar hashes ni publicar.

| Workflow | Disparador | Función |
|---|---|---|
| `ci` | PR / push a main | L0 (`nix flake check` + statix + deadnix + nixfmt) → build `slim` + smoke L2 |
| `build-all` | manual (`workflow_dispatch`) | build de las 9 variantes → `nix store verify` + sha256 doble → L4 (delete+rebuild) → `docker load` supervisado → smoke → artifacts (tar + sha256) |
| `release` | tag `v*` y `workflow_dispatch` | verifica (sha256 doble) → smoke → push GHCR (`vX.Y.Z`, `vX.Y`, `vX`, `sha-<commit>`) → artifact con sha256+digest → GitHub Release idempotente |
| `nightly` | cron diario | rebuild completo + smoke; abre issue automático si algo se pone rojo |
| `digest-update` | cron semanal + manual | `nix-prefetch-docker` del digest de kali-rolling → PR → CI aprobado por API → merge solo si está verde; no-op si upstream no cambió |
| `release-please` | push a main | PR de release SemVer (manifest); al mergearlo crea el tag `vX.Y.Z` y despacha `release.yml` |

## Decisiones clave

- **Evidencia verde/rojo explícita**: cada build verifica `nix store verify` +
  sha256 doble; el `docker load` se supervisa por su **salida** (no por el exit
  code, gotcha #11) y el smoke es obligatorio **antes** de publicar.
- **L4 (reproducibilidad)**: delete + rebuild en el mismo runner y se exige el
  mismo sha256. Mide no-determinismo intra-runner; la deriva entre runs de
  `web`/`full` está documentada en [images.md](images.md) (issue #5).
- **Tags de GHCR**: `vX.Y.Z`, `vX.Y`, `vX`, `sha-<commit>` por variante, todos
  apuntando al mismo digest dentro de una release.
- **`release-please` en modo manifest**: `initial-version 0.1.0`;
  `v1.0.0` queda reservada para el hito final del plan.
- **Sin PAT**: los PRs creados por `GITHUB_TOKEN` tienen su CI retenido
  (`action_required`); se aprueba por API (`actions: write`) y se mergea con el
  token (el merge con token **sí** dispara el push a main; el auto-merge de
  GitHub no). El tag creado por token no dispara `push: tags`, por eso
  `release-please` despacha `release.yml` con `workflow_dispatch` sobre el tag.
- **Limpieza de disco** en runners (`full` descomprimida >20 GB) y
  `upload-artifact` pineado por SHA.

## Cachix

Los pasos de Cachix (`cachix-action`) están configurados con `continue-on-error`
hasta que se defina el secret `CACHIX_AUTH_TOKEN` en el repo (cache `kalinix`).
Sin token, el pipeline no se rompe; con token, los builds se aceleran.
