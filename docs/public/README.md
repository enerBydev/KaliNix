# Documentación pública de KaliNix

Documentación para usuarios y contribuidores del proyecto. La documentación
**interna** (forense de hardware del entorno de desarrollo, plan maestro y
evidencia interna de CI) vive en `docs/internal`, un submódulo que apunta al repo
privado `KaliNix-docs`.

## Guías

- [Guía de inicio](getting-started.md) — consumir como imagen Docker, devShell o
  módulo NixOS; construir desde el repo.
- [Imágenes producidas](images.md) — las 9 variantes, contenido, smoke L2 y
  estado de reproducibilidad.
- [CI/CD](ci-cd.md) — workflows, evidencia verde/rojo y decisiones de pipeline.

## Referencia

- [Matriz de toolchain](toolchain-matrix.md) — origen y estado por herramienta
  (nixpkgs / apt-runtime / descartada).
- [Troubleshooting](troubleshooting.md) — gotchas conocidos y verificados con su
  solución.

## Legal y licencias

- [Aviso legal y uso responsable](legal.md)
- [Licencias unfree permitidas](licenses.md) — auditoría de `allowUnfreePredicate`.
