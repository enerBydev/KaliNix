# Troubleshooting — gotchas conocidos y verificados

Catálogo de fallos ya diagnosticados, con su causa y solución. Si un bug nuevo
encaja con un patrón, actualiza esta tabla; si no, abre un issue con una repro
mínima (plantilla en `.github/ISSUE_TEMPLATE/bug_report.md`).

> Nota: los diagnósticos de hardware de la máquina de desarrollo (RAM/disco) y la
> evidencia forense asociada viven en la documentación **interna** (`docs/internal`),
> no aquí. Este documento solo recoge gotchas **generalizables** del toolchain.

## 1. `pullImage` devuelve "hash mismatch" o hash inválido

- **Causa**: `nix-prefetch-docker` a veces reporta un hash incorrecto (bug
  confirmado en Discourse 33613).
- **Solución**: copiar el hash EXACTO que Nix sugiere en el mensaje de error
  ("got: sha256-...") en `images/base.nix`, no el del prefetch.

## 2. La capa Nix destruye el `/bin` de la base Kali

- **Causa**: sobre una base Debian usr-merged (`/bin` es un symlink a `/usr/bin`),
  `copyToRoot` sin prefijo crea un `/bin` real que "empaña" las capas inferiores
  → toda la base deja de funcionar. nixpkgs issue #240919.
- **Solución (ACTUALIZADA)**: migrado de `buildImage` a `buildLayeredImage`
  (ver #10). Las herramientas ya NO se colocan en `/usr/bin`: viven solo en
  `/nix/store` y se exponen vía PATH (`${tools}/bin` primero en `config.Env`).
  `fakeRootCommands` restaura `bin → /usr/bin` dentro del propio layer porque
  el `symlinkJoin` interno de `buildLayeredImage` crea un `bin/` real en la
  raíz del layer (lndir) que taparía el usrmerge de nuevo.
- **Síntoma de regresión**: en smoke, el check `base-kali-intacta` falla.

## 3. apt durante el build de Nix

- **Causa**: el sandbox de Nix no tiene red; y usar apt rompería la
  reproducibilidad (Discourse 62454: "No, and you should not want to").
- **Solución**: apt SOLO en runtime (`docker run ... -c 'apt update && apt install ...'`).
  Las tools del hueco se documentan en `docs/public/toolchain-matrix.md` como
  `apt-runtime`.

## 4. De la imagen base solo se hereda `Env`

- **Causa**: manual de dockerTools — `buildImage` hereda únicamente Env de
  `fromImage`.
- **Solución**: definir `config.Cmd` y `config.Env` siempre (ya en `mkImage.nix`).

## 5. Docker-in-Docker / anidamiento

- **Regla**: prohibido. DinD exige `--privileged` (≈ root del host), rompe
  storage drivers y cgroups (jpetazzo 2015, moby wiki, Baeldung 2024,
  docker/for-linux#1390).
- **Alternativa correcta**: contenedores hermanos sobre el mismo runtime del host.

## 6. Wi-Fi / modo monitor no funciona dentro del contenedor

- **Causa**: el kernel es compartido con el host; la inyección/monitorización
  requiere acceso directo al hardware.
- **Solución**: tareas inalámbricas → estación NixOS (módulo) o Kali nativo, no
  contenedor.

## 7. Builds OOM en máquinas con poca RAM

- **Causa**: las imágenes grandes (`full` descomprimida >20 GB) y los builds
  paralelos agotan la memoria en hosts con poca RAM.
- **Solución**: builds secuenciales (no `--jobs` paralelos de imágenes), cerrar
  navegadores/procesos pesados, y si hace falta acotar `buildVMMemorySize`.
  En CI ya se libera espacio en los runners antes de construir.

## 8. El digest de Kali cambió y algo se rompió

- **Causa**: `kali-rolling` es rolling; el snapshot semanal puede traer
  regresiones.
- **Solución**: rollback del digest (`git revert` del PR de `digest-update`) y
  reportar upstream. El `nightly` detecta esto automáticamente.

## 9. Capas con diffID inválido / CRC corrupto al cargar la imagen

- **Síntoma**: `docker load` falla con `invalid diffID` o `invalid tar header`,
  y el digest "got" cambia entre intentos del mismo fichero.
- **Causa general**: si el tar del store es correcto al verificarlo en userspace
  pero `docker load` calcula hashes distintos en cada intento, el problema es
  **inestabilidad del host** (RAM/disco), no de dockerTools ni de KaliNix.
- **Solución**: verifica la integridad con doble hash del tar (build → sha256 →
  releer → sha256 igual) y ejecuta el smoke tras cada `docker load`. Si el mismo
  fichero da hashes distintos en lecturas sucesivas, sospecha del hardware del
  host (memtest86+, SMART) antes que del toolchain.

## 10. `buildLayeredImage` también tapa el usrmerge (variante del #2)

- **Causa**: internamente hace `symlinkJoin { paths = contents; }` con `lndir`:
  los top-level de cada path de `contents` (p.ej. `bin/` de un buildEnv) acaban
  como directorios REALES en la raíz del layer. Un `bin/` real tapa el symlink
  `/bin → /usr/bin` de la base → `/bin/sh` desaparece.
- **Gotcha doble**: `fakeRootCommands` corre con `cd old_out` — las rutas
  ABSOLUTAS (`rm /bin`) apuntan al sandbox, no al layer (y `bash -e` no aborta,
  falla en silencio).
- **Solución**: rutas RELATIVAS en `fakeRootCommands`:
  `rm -rf bin && ln -s /usr/bin bin`.

## 11. `docker load` sale con código 0 pese a fallar

- **Síntoma (trampa)**: `docker load` imprime `Loaded image: ...` PERO a
  continuación `Error unpacking image: ... wrong diff id calculated on
  extraction` — y el exit code fue **0**. Un `docker load < result && echo OK`
  imprime "OK" con la imagen rota.
- **Solución**: la verificación válida es **ejecutar un contenedor** (el smoke lo
  hace); NUNCA confiar en el exit code de `docker load`. Los workflows de CI
  (`build-all`, `release`) capturan la salida y la escanean buscando `error`
  aunque el exit code sea 0.
