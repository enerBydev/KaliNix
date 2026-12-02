# Guía de inicio — consumir KaliNix

KaliNix distribuye toolchains de ciberseguridad sobre base Kali Linux real,
construidas con Nix. Puedes consumirlas de tres formas: como **imagen Docker**
(sin necesidad de Nix), como **devShell** (flake input) o como **módulo NixOS**.

> ⚠️ **Uso responsable**: solo ejecuta pruebas contra sistemas que poseas o donde
> tengas **autorización escrita**. Ver [legal.md](legal.md).

## 1. Como imagen Docker (sin Nix)

Las imágenes están publicadas en GHCR con pull anónimo:

```bash
docker run -it ghcr.io/enerbydev/kalinix-web:v0.2.0
```

Tags disponibles por variante: `vX.Y.Z` (versión exacta), `vX.Y`, `vX` y
`sha-<commit>`. Fija siempre una versión para producción.

Las herramientas Nix viven en `/nix/store` y se exponen por `PATH`. La base Kali
sigue siendo auténtica: puedes instalar en runtime lo que nixpkgs no empaqueta:

```bash
docker run -it ghcr.io/enerbydev/kalinix-web:v0.2.0 \
  -c 'apt update && apt install -y beef-xss'
```

Variantes disponibles: ver [images.md](images.md).

## 2. Como devShell (flake input)

En el `flake.nix` de tu proyecto:

```nix
{
  inputs.kalinix.url = "github:enerBydev/KaliNix?ref=v0.2.0";

  outputs = { self, kalinix }: {
    devShells.x86_64-linux.pentest = kalinix.devShells.x86_64-linux.web;
  };
}
```

Y entras con `nix develop`. Los devShells disponibles son los presets:
`slim`, `network`, `web`, `password`, `recon`, `forensics`, `blueteam`,
`redteam`, `full` (más `dev` para mantenimiento del propio repo).

## 3. Como estación de trabajo NixOS

> **Estado**: el módulo NixOS está definido pero **aún no validado** (la VM de
> prueba no ha arrancado todavía). Úsalo bajo tu propia evaluación.

```nix
{
  imports = [ kalinix.nixosModules.default ];

  kalinix.pentesting = {
    enable = true;
    categories = {
      network = true;
      web = true;
    };
  };
}
```

## Construir desde el repo (desarrollo)

```bash
git clone https://github.com/enerBydev/KaliNix
cd KaliNix
nix flake check                 # L0: linters + evaluación
nix build .#kalinix-slim        # construir una variante
docker load < result
bash tests/smoke.sh kalinix-slim:nix tests/smoke/slim.tsv
```

## El hueco de herramientas (apt en runtime)

nixpkgs no empaqueta el 100 % de Kali. Las herramientas ausentes (BeEF, OpenVAS,
rkhunter, responder, netexec, peass…) se instalan **en runtime** dentro del
contenedor, que sigue siendo un Kali auténtico. La matriz completa está en
[toolchain-matrix.md](toolchain-matrix.md).
