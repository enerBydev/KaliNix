# KaliNix

Toolchains de ciberseguridad sobre **base Kali Linux real**, construidas con Nix:
imágenes Docker reproducibles, devShells declarativos y un módulo NixOS para
estaciones de trabajo de pentesting.

> ⚠️ **Uso responsable**: solo ejecuta pruebas contra sistemas que poseas o donde
> tengas **autorización escrita**. Ver [docs/public/legal.md](docs/public/legal.md).

## Estado

**Funcional en CI/publicación.** Releases publicadas: `v0.1.0`, `v0.1.1`, `v0.2.0`
(última; primera con el nombre **KaliNix** y las imágenes `kalinix-*`).

- [x] Esqueleto del repo, presets, imágenes, tests, CI/CD definidos
- [x] Base Kali anclada por digest (bump semanal automatizado vía PR)
- [x] L0 en verde: `nix flake check` + statix + deadnix + nixfmt
- [x] Build + smoke L2 en CI para las 9 variantes (`build-all` y `nightly`)
- [x] Imágenes publicadas en GHCR con tags `vX.Y.Z`, `vX.Y`, `vX` y `sha-<commit>`
- [x] Rebuild determinista (L4) en 9/9; 7/9 byte-idénticas entre runs
- [x] Versionado y changelog automatizados (`release-please`, modo manifest)
- [ ] Demo L3 (DVWA) — requiere máquina sana para el runtime de Docker
- [ ] DevShells consumidos desde un segundo repo
- [ ] Módulo NixOS validado con VM de prueba
- [ ] `web`/`full` byte-reproducibles entre runs (issue #5: colisión `dbus`/`dbus-lib`)

`v1.0.0` queda reservada para el hito final del plan.

## Consumo rápido

```bash
# Imagen Docker (pull anónimo, sin Nix)
docker run -it ghcr.io/enerbydev/kalinix-web:v0.2.0
```

```nix
# devShell como flake input
{
  inputs.kalinix.url = "github:enerBydev/KaliNix?ref=v0.2.0";
  outputs = { self, kalinix }: {
    devShells.x86_64-linux.pentest = kalinix.devShells.x86_64-linux.web;
  };
}
```

Guía completa (imagen, devShell, módulo NixOS, construcción desde el repo):
**[docs/public/getting-started.md](docs/public/getting-started.md)**.

## Imágenes producidas

| Paquete (flake) | Imagen | Contenido |
|---|---|---|
| `kalinix-slim` | `kalinix-slim:nix` | base Kali + núcleo de auditoría |
| `kalinix-network` | `kalinix-network:nix` | + red/enumeración |
| `kalinix-web` | `kalinix-web:nix` | + web (sqlmap, nikto, burpsuite…) |
| `kalinix-password` | `kalinix-password:nix` | + cracking (hashcat, john, hydra…) |
| `kalinix-recon` | `kalinix-recon:nix` | + OSINT (amass, subfinder…) |
| `kalinix-forensics` | `kalinix-forensics:nix` | + forense (binwalk, sleuthkit…) |
| `kalinix-blueteam` | `kalinix-blueteam:nix` | + defensa (lynis, suricata, yara, zeek) |
| `kalinix-redteam` | `kalinix-redteam:nix` | + explotación (metasploit, impacket…) |
| `kalinix-full` | `kalinix-full:nix` | todo lo anterior |

Detalle, smoke L2 y reproducibilidad: [docs/public/images.md](docs/public/images.md).

## El hueco de herramientas (apt en runtime)

nixpkgs no empaqueta el 100 % de Kali. Las herramientas ausentes (BeEF, OpenVAS,
rkhunter, responder, netexec, peass…) se instalan **en runtime** dentro del
contenedor, que sigue siendo un Kali auténtico:

```bash
docker run -it ghcr.io/enerbydev/kalinix-web:v0.2.0 -c 'apt update && apt install -y beef-xss'
```

Matriz por herramienta: [docs/public/toolchain-matrix.md](docs/public/toolchain-matrix.md).

## Documentación

- **[docs/public/](docs/public/README.md)** — guías de inicio, imágenes, CI/CD,
  matriz de toolchain, troubleshooting, legal y licencias.
- `docs/internal/` — documentación interna (submódulo privado `KaliNix-docs`:
  forense de hardware del entorno de desarrollo, plan maestro y evidencia de CI).

## CI/CD

| Workflow | Disparador | Función |
|---|---|---|
| `ci` | PR/push | L0 + build slim + smoke |
| `build-all` | manual | build + verificación + smoke de las 9 variantes, L4 y artifacts (evidencia) |
| `release` | tag `v*` / dispatch | verifica → smoke → publica las 9 imágenes en GHCR (`vX.Y.Z`, `vX.Y`, `vX`, `sha-<commit>`) → GitHub Release |
| `nightly` | diario | rebuild completo + smoke; abre issue si algo se pone rojo |
| `digest-update` | semanal | PR con el nuevo digest de Kali; el CI se aprueba y se mergea solo si está verde |
| `release-please` | push a main | PR de release SemVer; al mergearlo crea el tag `vX.Y.Z` y despacha `release.yml` |

Todo el pipeline corre en GitHub Actions; no depende de la máquina local para
builds, hashes ni publicación. Detalle: [docs/public/ci-cd.md](docs/public/ci-cd.md).
