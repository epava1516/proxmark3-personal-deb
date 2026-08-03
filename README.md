# Proxmark3 Personal Debian Packaging

Repo separado para generar un `.deb` de Proxmark3 basado en upstream `RfidResearchGroup/proxmark3`, automatizar su instalación en tu portátil y publicar una release automática cuando upstream cambie.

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
- Puede instalar localmente ese `.deb` y mantener tu portátil al día sin GitHub Actions.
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

## Automatización local

Actualización manual completa:

```bash
cd /home/eduardo/proxmark3/proxmark3-personal-deb
./scripts/auto_update_local.sh
```

Esto hace:

- consulta el SHA actual de upstream
- compara contra `state/last-installed-upstream-sha`
- recompila solo si hay cambios
- instala el `.deb` generado con `sudo apt install -y`
- guarda el SHA instalado localmente

Instalación del timer local:

```bash
cd /home/eduardo/proxmark3/proxmark3-personal-deb
./scripts/install_local_automation.sh
systemctl --user status proxmark3-personal-update.timer
```

Con eso, tu portátil revisará upstream automáticamente cada 12 horas y reconstruirá/reinstalará solo cuando haya un commit nuevo.

## Workflows

- `ci.yml`: valida que el empaquetado sigue construyendo.
- `release-on-upstream.yml`: corre a diario y en `workflow_dispatch`. Si detecta un commit nuevo upstream, genera el `.deb` y crea una release.

## Modelo operativo recomendado

- Automatización local: mantener tu portátil actualizado e instalar el paquete real que usas.
- GitHub Actions: generar artefactos y releases versionadas para trazabilidad y recuperación.

## Publicación del repo

```bash
cd /home/eduardo/proxmark3/proxmark3-personal-deb
git init
git add .
git commit -m "Initial Proxmark3 personal packaging automation"
gh repo create proxmark3-personal-deb --private --source=. --remote=origin --push
```

## Limitaciones y decisiones

- El workflow usa `ubuntu-24.04` para CI/release. Eso produce un `.deb` Debian-like genérico `amd64`, no uno compilado específicamente para tu Kali.
- La automatización local sí compila en tu propio portátil y por tanto es la vía correcta para personalización real del entorno.
- El paquete desactiva `ModemManager` en `postinst` porque suele interferir con PM3 por USB CDC.
