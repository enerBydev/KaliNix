# Changelog

## [0.2.1](https://github.com/enerBydev/KaliNix/compare/v0.2.0...v0.2.1) (2026-12-02)


### Bug Fixes

* **ci:** esperar conclusión real del CI antes de mergear (evita carrera action_required→success en gh run watch; run 46464403309) ([7a65f43](https://github.com/enerBydev/KaliNix/commit/7a65f430dc125b42f7eb4513dd425346210ed123))
* **ci:** esperar solo conclusión TERMINAL real del CI (success/fallo), no estados transitorios ni conclusion vacía ([b4391b4](https://github.com/enerBydev/KaliNix/commit/b4391b4ac0f6d6fe182a3acc1cb3acdb7db542af))

## [0.2.0](https://github.com/enerBydev/secforge/compare/v0.1.1...v0.2.0) (2026-12-02)


### Features

* **rebrand:** secforge → KaliNix + reorganización de documentación y estructura del repo ([fb1a1ba](https://github.com/enerBydev/secforge/commit/fb1a1bacbc333303cc0c2e42be8c1f3b71c11df8))

## [0.1.1](https://github.com/enerBydev/secforge/compare/v0.1.0...v0.1.1) (2026-11-18)


### Bug Fixes

* **ci:** digest-update no commitea build.err/prefetch.txt en el PR (logs a $RUNNER_TEMP) y .gitignore del workspace ([3244a08](https://github.com/enerBydev/secforge/commit/3244a0844a30d6488b99701dad2c0ba26d20f69f))

## 0.1.0 (2026-11-18)


### Features

* esqueleto secforge — flake, presets, imágenes Kali ancladas, tests y CI/CD ([460707c](https://github.com/enerBydev/secforge/commit/460707c069c8f00e1b9d5418843c42524a932690))


### Bug Fixes

* **base:** hash corregido con el 'got' de Nix (gotcha 1 de TROUBLESHOOTING, en vivo) ([28b0f79](https://github.com/enerBydev/secforge/commit/28b0f79d39218fe4a369488e087d8bcac10a9962))
* **images:** maxLayers=3 — particionado trivial, tars byte-reproducibles (L4) ([2116607](https://github.com/enerBydev/secforge/commit/21166071318fce972322abb3864abb152d4815ea))
* L0 en verde — devShells como derivaciones, unfree auditados, digest Kali anclado ([005fe48](https://github.com/enerBydev/secforge/commit/005fe483284e4265071a51c6b5e7cfe3a0cb7d3a))
