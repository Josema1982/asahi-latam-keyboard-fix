# Apple Latin American Keyboard Fix for Asahi Linux / Fix de Teclado Latinoamericano Apple en Asahi Linux

---

## English

### Affected Hardware

- MacBook Pro / MacBook Air with **Latin American (ISO) keyboard** running **Asahi Linux**
- Keyboard driver: `spi-hid-apple-of` (Apple SPI HID transport)
- Tested on: MacBook Pro M1 Pro 16" (J316c), KDE Plasma (Wayland)
- xkeyboard-config version: any (the `latam_apple` layout does not exist upstream)

### Symptoms

When using the standard `latam` layout on an Apple MacBook with a Latin American keyboard under Asahi Linux / KDE Wayland, several keys produce wrong characters:

| Key | Expected | Actual (bug) |
|-----|----------|--------------|
| `[´]` (next to P) | `´` dead acute (accent key) | `` ` `` dead grave |
| `[=]` / `Shift+[=]` | `¿` / `¡` | `¡` / `¿` (inverted) |
| `Shift+[3]` | `#` | `·` (periodcentered) |
| `[<]` (ISO key, left of Z) | `<` / `>` | not mapped or wrong |
| `AltGr+Q` | `@` | nothing |

### Root Cause

The standard `latam(basic)` XKB layout is designed for generic PC keyboards. On Apple MacBook ISO hardware:

- Keycodes for physical keys differ from PC ISO (especially `<AD11>`, `<LSGT>`, `<AE12>`)
- The Apple SPI keyboard driver reports correct keycodes, but `latam(basic)` maps them to wrong symbols
- No Apple-specific `latam` layout existed in `xkeyboard-config` (only `macintosh_vndr/latam` which has different issues)

### Solution

This repository provides `latam_apple`, a new XKB symbols file that:

1. Includes `latam(basic)` as base
2. Overrides the wrongly-mapped keys with correct values for Apple ISO hardware
3. Adds Mac `Option` key mappings (`AltGr+Q=@`, `AltGr+C=ç`, `AltGr+N=~`)
4. Provides three variants: `basic`, `nodeadkeys`, `deadtilde`
5. Registers itself in `evdev.xml` for KDE/GNOME to discover it in the GUI

### One-line Install

```bash
curl -fsSL https://raw.githubusercontent.com/YOUR_USER/asahi-latam-keyboard-fix/main/install-latam-apple-keyboard.sh | sudo bash
```

Or clone and run:

```bash
git clone https://github.com/YOUR_USER/asahi-latam-keyboard-fix.git
cd asahi-latam-keyboard-fix
sudo bash install-latam-apple-keyboard.sh
```

The script will:
- Copy `latam_apple` to `/usr/share/X11/xkb/symbols/`
- Register the layout in `/usr/share/X11/xkb/rules/evdev.xml`
- Configure KDE (`kxkbrc`) with `model=applealu_iso`, `layout=latam_apple`
- Apply changes immediately via `KWin.reconfigure` (no logout needed)

### After Installation

In KDE System Settings → Input Devices → Keyboard:
- **Model**: Apple Aluminium (ISO)
- **Layout**: Spanish (Latin American, Mac)

Or verify from terminal:
```bash
setxkbmap -query        # should show layout: latam_apple
xdotool key dead_acute  # should produce ´
```

### Contributing Upstream to xkeyboard-config

The proper fix should live in the [xkeyboard-config](https://gitlab.freedesktop.org/xkeyboard-config/xkeyboard-config) project.

Steps to contribute:

1. Fork the repo on freedesktop GitLab
2. Copy `latam_apple` to `symbols/latam_apple`
3. Add the `<layout>` block from `evdev.xml` into `rules/evdev.xml` in the repo
4. Update `rules/base.xml` similarly
5. Add a test entry in `tests/` (see existing `.ke` files for format)
6. Open a Merge Request with title: `symbols: Add latam_apple layout for Apple MacBook ISO keyboards`
7. Reference this issue/repo in the MR description

Upstream issue tracker: https://gitlab.freedesktop.org/xkeyboard-config/xkeyboard-config/-/issues

---

## Español

### Hardware afectado

- MacBook Pro / MacBook Air con **teclado latinoamericano (ISO)** corriendo **Asahi Linux**
- Driver de teclado: `spi-hid-apple-of` (transporte SPI HID de Apple)
- Probado en: MacBook Pro M1 Pro 16" (J316c), KDE Plasma (Wayland)
- Versión de xkeyboard-config: cualquiera (el layout `latam_apple` no existe upstream)

### Síntomas

Al usar el layout estándar `latam` en un MacBook Apple con teclado latinoamericano bajo Asahi Linux / KDE Wayland, varias teclas producen caracteres incorrectos:

| Tecla | Esperado | Real (bug) |
|-------|----------|------------|
| `[´]` (junto a P) | `´` acento agudo muerto | `` ` `` acento grave muerto |
| `[=]` / `Shift+[=]` | `¿` / `¡` | `¡` / `¿` (invertidos) |
| `Shift+[3]` | `#` | `·` (punto centrado) |
| `[<]` (tecla ISO, izq. de Z) | `<` / `>` | sin asignar o incorrecto |
| `AltGr+Q` | `@` | nada |

### Causa raíz

El layout estándar `latam(basic)` de XKB está diseñado para teclados PC genéricos. En hardware MacBook ISO de Apple:

- Los keycodes de las teclas físicas difieren de PC ISO (especialmente `<AD11>`, `<LSGT>`, `<AE12>`)
- El driver SPI del teclado Apple reporta keycodes correctos, pero `latam(basic)` los mapea a símbolos incorrectos
- No existía un layout `latam` específico para Apple en `xkeyboard-config` (solo `macintosh_vndr/latam` que tiene otros problemas)

### Solución

Este repositorio provee `latam_apple`, un nuevo archivo de símbolos XKB que:

1. Incluye `latam(basic)` como base
2. Sobreescribe las teclas mal mapeadas con los valores correctos para hardware ISO Apple
3. Agrega los mapeos de la tecla Mac `Option` (`AltGr+Q=@`, `AltGr+C=ç`, `AltGr+N=~`)
4. Provee tres variantes: `basic`, `nodeadkeys`, `deadtilde`
5. Se registra en `evdev.xml` para que KDE/GNOME lo descubra en la GUI

### Instalación en una línea

```bash
curl -fsSL https://raw.githubusercontent.com/YOUR_USER/asahi-latam-keyboard-fix/main/install-latam-apple-keyboard.sh | sudo bash
```

O clonar y ejecutar:

```bash
git clone https://github.com/YOUR_USER/asahi-latam-keyboard-fix.git
cd asahi-latam-keyboard-fix
sudo bash install-latam-apple-keyboard.sh
```

El script:
- Copia `latam_apple` a `/usr/share/X11/xkb/symbols/`
- Registra el layout en `/usr/share/X11/xkb/rules/evdev.xml`
- Configura KDE (`kxkbrc`) con `model=applealu_iso`, `layout=latam_apple`
- Aplica los cambios inmediatamente vía `KWin.reconfigure` (no se necesita cerrar sesión)

### Después de la instalación

En KDE Configuración del sistema → Dispositivos de entrada → Teclado:
- **Modelo**: Apple Aluminium (ISO)
- **Distribución**: Spanish (Latin American, Mac)

O verificar desde terminal:
```bash
setxkbmap -query   # debe mostrar layout: latam_apple
```

### Cómo contribuirlo upstream a xkeyboard-config

La corrección correcta debería vivir en el proyecto [xkeyboard-config](https://gitlab.freedesktop.org/xkeyboard-config/xkeyboard-config).

Pasos para contribuir:

1. Hacer fork del repo en freedesktop GitLab
2. Copiar `latam_apple` a `symbols/latam_apple`
3. Agregar el bloque `<layout>` del `evdev.xml` en `rules/evdev.xml` del repo
4. Actualizar `rules/base.xml` de forma similar
5. Agregar una entrada de test en `tests/` (ver archivos `.ke` existentes como referencia)
6. Abrir un Merge Request con título: `symbols: Add latam_apple layout for Apple MacBook ISO keyboards`
7. Referenciar este repositorio/issue en la descripción del MR

Tracker de issues upstream: https://gitlab.freedesktop.org/xkeyboard-config/xkeyboard-config/-/issues

---

## Files / Archivos

| File | Description |
|------|-------------|
| `latam_apple` | XKB symbols file — copy to `/usr/share/X11/xkb/symbols/` |
| `install-latam-apple-keyboard.sh` | Full install script (requires `sudo`) |

## License / Licencia

MIT — feel free to use, fork, and submit upstream.
