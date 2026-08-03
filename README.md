# Proxmark3 Personal Debian Packaging

Repo separado para generar un `.deb` de Proxmark3 basado en upstream `RfidResearchGroup/proxmark3` y publicar una release automática cuando upstream cambie.

## Perfil actual

- Portátil: Kali GNU/Linux Rolling `2026.3`, `amd64`
- CPU: Intel Core `i5-1235U`, `12` hilos lógicos
- PM3: USB CDC `9ac4:4b8f`
- Hardware PM3: `AT91SAM7S512 Rev B`, flash externa presente, sin smartcard, sin FPC USART
- Puerto habitual: `/dev/ttyACM0`

## Qué hace este repo

- Consulta el último commit de `master` en upstream.
- Clona o actualiza upstream en `work/upstream`.
- Compila `bootrom`, `fullimage` y `client`.
- Ejecuta `make install` sobre un staging root.
- Añade personalización local:
  - wrapper `/usr/bin/pm3-eduardo`
  - wrapper `/usr/bin/pm3-flash-eduardo`
  - regla `udev` para crear `/dev/proxmark3`
- Construye un `.deb` con dependencias calculadas automáticamente.
- Publica una GitHub Release por cada commit nuevo upstream.

## Flujo de uso local

```bash
cd /home/eduardo/proxmark3/proxmark3-personal-deb
./scripts/get_upstream_sha.sh
./scripts/build_deb.sh <sha>
sudo apt install ./dist/proxmark3-eduardo_*.deb
pm3-eduardo -c 'hw version'
pm3-flash-eduardo
```

## Workflows

- `ci.yml`: valida que el empaquetado sigue construyendo.
- `release-on-upstream.yml`: corre a diario y en `workflow_dispatch`. Si detecta un commit nuevo upstream, genera el `.deb` y crea una release.

## Publicación del repo

```bash
cd /home/eduardo/proxmark3/proxmark3-personal-deb
git init
git add .
git commit -m "Initial Proxmark3 personal packaging automation"
gh repo create proxmark3-personal-deb --private --source=. --remote=origin --push
```

## Limitaciones y decisiones

- El workflow usa `ubuntu-24.04` para CI/release. Eso produce un `.deb` Debian-like genérico `amd64`, no uno compilado con `-march=native` para tu i5-1235U.
- Si quieres optimización estricta para tu portátil, la variante correcta es un runner `self-hosted` en tu Kali y un perfil adicional de build.
- El paquete desactiva `ModemManager` en `postinst` porque suele interferir con PM3 por USB CDC.
