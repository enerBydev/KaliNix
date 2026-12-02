# Imágenes producidas

Cada variante es una imagen Docker construida con Nix sobre base Kali Linux
anclada por digest. Se publican en GHCR con pull anónimo.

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

En GHCR el nombre es `ghcr.io/enerbydev/kalinix-<variante>` con los tags
`vX.Y.Z`, `vX.Y`, `vX` y `sha-<commit>`.

## Smoke tests (L2)

Cada variante tiene un manifiesto en `tests/smoke/<variante>.tsv` con una prueba
por herramienta. El smoke verifica que cada binario existe y ejecuta; no demuestra
utilidad (eso es L3). Resultado actual en CI: **todas las variantes 0 FAIL**.

| Variante | PASS |
|---|---|
| slim | 15 |
| network | 9 |
| web | 10 |
| password | 6 |
| recon | 3 |
| forensics | 5 |
| blueteam | 4 |
| redteam | 4 |
| full | 56 |

## Reproducibilidad

- **7/9 variantes** son byte-idénticas entre máquinas y entre runs (hashes
  canónicos estables verificados en CI).
- **`web` y `full`** presentan dos estados válidos por una colisión de symlinks
  en el rootfs FHS de `burpsuite` (`dbus`/`dbus-lib`) → ver issue #5. Cada
  release graba el digest exacto por variante en el artifact
  `release-<variante>.txt` (`sha256_tar` + `image_digest`); ese digest es el
  contrato de la release.
