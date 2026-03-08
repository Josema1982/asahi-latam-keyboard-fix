#!/bin/bash
set -e

# ──────────────────────────────────────────────
# 1. Crear /usr/share/X11/xkb/symbols/latam_apple
# ──────────────────────────────────────────────
cat > /usr/share/X11/xkb/symbols/latam_apple << 'XKBEOF'
// Latin American keyboard layout for Apple MacBook computers
// Based on latam(basic) with Mac-specific adjustments
//
// Physical keyboard: MacBook Pro ISO Spanish (Latin American)
// Keyboard driver: spi-hid-apple-of (Apple SPI HID transport)
//
// Key fixes over standard latam(basic):
//   - <AD11>  dead_acute (not dead_grave on some configs)
//   - <AE12>  ¿ without shift, ¡ with shift (explicit)
//   - <AE03>  shift+3 = # (explicit)
//   - <LSGT>  ISO key between Left Shift and Z (Mac ISO)
//
// Mac AltGr (Option) additions over standard latam:
//   AltGr+Q = @      (at sign)
//   AltGr+E = €      (euro, via latin(type4))
//   AltGr+C = ç      (c-cedilla)
//   AltGr+N = ~      (tilde)

// -------------------------------------------------------------------
// Basic variant (with dead keys)
// -------------------------------------------------------------------
default partial alphanumeric_keys
xkb_symbols "basic" {

    include "latam(basic)"

    name[Group1] = "Spanish (Latin American, Mac)";

    // ISO key between Left Shift and Z — explicitly defined for Mac
    key <LSGT> { [ less, greater, guillemotleft, guillemotright ] };

    // Accent key: dead_acute (not dead_grave)
    key <AD11> { [ dead_acute, dead_diaeresis, bracketleft, dead_abovering ] };

    // ¿ without shift, ¡ with shift (explicit)
    key <AE12> { [ questiondown, exclamdown, dead_cedilla, dead_ogonek ] };

    // shift+3 = # (explicit)
    key <AE03> { [ 3, numbersign, periodcentered, sterling ] };

    // Mac Option key mappings
    key <AD01> { [ q, Q, at,         Greek_OMEGA ] };  // AltGr+Q = @
    key <AB03> { [ c, C, ccedilla,   Ccedilla    ] };  // AltGr+C = ç
    key <AB06> { [ n, N, asciitilde, dead_tilde  ] };  // AltGr+N = ~
};

// -------------------------------------------------------------------
// No dead keys
// -------------------------------------------------------------------
partial alphanumeric_keys
xkb_symbols "nodeadkeys" {

    include "latam(nodeadkeys)"

    name[Group1] = "Spanish (Latin American, Mac, no dead keys)";

    key <LSGT> { [ less, greater, guillemotleft, guillemotright ] };
    key <AD01> { [ q, Q, at,        Greek_OMEGA  ] };
    key <AB03> { [ c, C, ccedilla,  Ccedilla     ] };
    key <AB06> { [ n, N, asciitilde, asciitilde  ] };
};

// -------------------------------------------------------------------
// Dead tilde variant
// -------------------------------------------------------------------
partial alphanumeric_keys
xkb_symbols "deadtilde" {

    include "latam(deadtilde)"

    name[Group1] = "Spanish (Latin American, Mac, dead tilde)";

    key <LSGT> { [ less, greater, guillemotleft, guillemotright ] };
    key <AD01> { [ q, Q, at,        Greek_OMEGA ] };
    key <AB03> { [ c, C, ccedilla,  Ccedilla    ] };
    key <AB06> { [ n, N, dead_tilde, dead_tilde ] };
};
XKBEOF

echo "✓ Creado: /usr/share/X11/xkb/symbols/latam_apple"

# ──────────────────────────────────────────────
# 2. Registrar en evdev.xml (antes de <layout> de 'ke')
# ──────────────────────────────────────────────
EVDEV=/usr/share/X11/xkb/rules/evdev.xml

# Verificar si ya existe la entrada
if grep -q '<name>latam_apple</name>' "$EVDEV"; then
    echo "✓ evdev.xml: entrada latam_apple ya existía, sin cambios"
else
    # Insertar bloque completo antes de la línea que contiene <name>ke</name>
    python3 - "$EVDEV" << 'PYEOF'
import sys, re

path = sys.argv[1]
with open(path, 'r') as f:
    content = f.read()

new_layout = """    <layout>
      <configItem>
        <name>latam_apple</name>
        <shortDescription>es</shortDescription>
        <description>Spanish (Latin American, Mac)</description>
        <countryList>
          <iso3166Id>AR</iso3166Id>
          <iso3166Id>BO</iso3166Id>
          <iso3166Id>CL</iso3166Id>
          <iso3166Id>CO</iso3166Id>
          <iso3166Id>CR</iso3166Id>
          <iso3166Id>CU</iso3166Id>
          <iso3166Id>DO</iso3166Id>
          <iso3166Id>EC</iso3166Id>
          <iso3166Id>GT</iso3166Id>
          <iso3166Id>HN</iso3166Id>
          <iso3166Id>MX</iso3166Id>
          <iso3166Id>NI</iso3166Id>
          <iso3166Id>PA</iso3166Id>
          <iso3166Id>PE</iso3166Id>
          <iso3166Id>PY</iso3166Id>
          <iso3166Id>SV</iso3166Id>
          <iso3166Id>UY</iso3166Id>
          <iso3166Id>VE</iso3166Id>
        </countryList>
        <languageList>
          <iso639Id>spa</iso639Id>
        </languageList>
      </configItem>
      <variantList>
        <variant>
          <configItem>
            <name>nodeadkeys</name>
            <description>Spanish (Latin American, Mac, no dead keys)</description>
          </configItem>
        </variant>
        <variant>
          <configItem>
            <name>deadtilde</name>
            <description>Spanish (Latin American, Mac, dead tilde)</description>
          </configItem>
        </variant>
      </variantList>
    </layout>
"""

# Insert before the <layout> block containing <name>ke</name>
marker = '        <name>ke</name>'
# Find the opening <layout> tag before the marker
idx = content.find(marker)
if idx == -1:
    print("ERROR: no se encontró el marcador '<name>ke</name>'", file=sys.stderr)
    sys.exit(1)

# Walk backwards to find the preceding <layout> opening tag
layout_open = content.rfind('    <layout>', 0, idx)
if layout_open == -1:
    print("ERROR: no se encontró <layout> antes del marcador", file=sys.stderr)
    sys.exit(1)

content = content[:layout_open] + new_layout + content[layout_open:]

with open(path, 'w') as f:
    f.write(content)

print("✓ evdev.xml: entrada latam_apple registrada")
PYEOF
fi

# ──────────────────────────────────────────────
# 3. Configurar KDE Wayland
# ──────────────────────────────────────────────
# kwriteconfig6 debe ejecutarse como el usuario normal, no como root
# Lo haremos con su -c o con sudo -u
KDEUSER="${SUDO_USER:-$USER}"
sudo -u "$KDEUSER" kwriteconfig6 --file kxkbrc --group Layout --key LayoutList "latam_apple"
sudo -u "$KDEUSER" kwriteconfig6 --file kxkbrc --group Layout --key VariantList ""
sudo -u "$KDEUSER" kwriteconfig6 --file kxkbrc --group Layout --key Model "applealu_iso"
sudo -u "$KDEUSER" kwriteconfig6 --file kxkbrc --group Layout --key Use "true"
echo "✓ kxkbrc: layout=latam_apple, variant=(vacío), model=applealu_iso"

# ──────────────────────────────────────────────
# 4. Aplicar sin cerrar sesión (KWin reconfigure)
# ──────────────────────────────────────────────
sudo -u "$KDEUSER" dbus-send --session --dest=org.kde.KWin \
    --type=method_call /KWin org.kde.KWin.reconfigure 2>/dev/null && \
    echo "✓ KWin reconfigurado" || echo "⚠ KWin reconfigure falló (normal si no hay sesión activa)"

# ──────────────────────────────────────────────
# 5. Verificación final
# ──────────────────────────────────────────────
echo ""
echo "=== Estado final ==="
localectl status
echo ""
echo "=== kxkbrc ==="
grep -A6 '\[Layout\]' "/home/$KDEUSER/.config/kxkbrc"
