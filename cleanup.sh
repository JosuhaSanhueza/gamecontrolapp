#!/bin/sh

# ==============================================================================
# Escolarapp Game Manager - Cleanup / Uninstallation Script
# ==============================================================================

echo "============================================================"
echo "Desinstalando Escolarapp Game Manager (os-gamecontrol)..."
echo "============================================================"

# 1. Eliminar archivos de la aplicacion OPNsense
echo "[1/3] Removiendo controladores, modelos, vistas y scripts..."
rm -rf /usr/local/opnsense/mvc/app/controllers/OPNsense/GameControl
rm -rf /usr/local/opnsense/mvc/app/models/OPNsense/GameControl
rm -rf /usr/local/opnsense/mvc/app/views/OPNsense/GameControl
rm -rf /usr/local/opnsense/scripts/OPNsense/GameControl
rm -f /usr/local/opnsense/service/conf/actions.d/actions_gamecontrol.conf

# 2. Limpiar archivos de datos y logs
echo "[2/3] Removiendo archivos temporales, logs y configuraciones..."
rm -f /var/etc/gamecontrol_unblocked.json
rm -f /var/etc/gamecontrol_domains.txt
rm -f /var/etc/gamecontrol_adguard_rules.txt
rm -f /var/log/gamecontrol.log

# 3. Reconstruir caches de OPNsense
echo "[3/3] Reconstruyendo caches de OPNsense..."
if [ -f /usr/local/etc/rc.configure_plugins ]; then
    /usr/local/etc/rc.configure_plugins
fi

if command -v pluginctl >/dev/null 2>&1; then
    pluginctl -c configd
    pluginctl -s configd restart
fi

echo "============================================================"
echo "Desinstalación limpia completada."
echo "============================================================"
