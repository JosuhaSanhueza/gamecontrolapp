#!/bin/sh

# ==============================================================================
# Escolarapp Game Manager - Installation Script for OPNsense (26.7+ / FreeBSD 15)
# ==============================================================================

echo "============================================================"
echo "Instalando Escolarapp Game Manager (os-gamecontrol)..."
echo "============================================================"

BASE_DIR="$(cd "$(dirname "$0")" && pwd)"

# 1. Limpiar archivos antiguos si existen
echo "[1/6] Limpiando instalacion previa..."
rm -rf /usr/local/opnsense/mvc/app/controllers/OPNsense/GameControl
rm -rf /usr/local/opnsense/mvc/app/models/OPNsense/GameControl
rm -rf /usr/local/opnsense/mvc/app/views/OPNsense/GameControl
rm -rf /usr/local/opnsense/scripts/OPNsense/GameControl
rm -f /usr/local/opnsense/service/conf/actions.d/actions_gamecontrol.conf

# 2. Crear directorios destino
echo "[2/6] Creando directorios de OPNsense..."
mkdir -p /usr/local/opnsense/mvc/app/controllers/OPNsense/GameControl/Api
mkdir -p /usr/local/opnsense/mvc/app/models/OPNsense/GameControl/ACL
mkdir -p /usr/local/opnsense/mvc/app/models/OPNsense/GameControl/Menu
mkdir -p /usr/local/opnsense/mvc/app/views/OPNsense/GameControl
mkdir -p /usr/local/opnsense/scripts/OPNsense/GameControl
mkdir -p /usr/local/opnsense/service/conf/actions.d
mkdir -p /var/etc
mkdir -p /var/log

# 3. Copiar archivos del plugin
echo "[3/6] Copiando archivos del plugin..."
cp -R "${BASE_DIR}/usr/local/opnsense/mvc/app/controllers/OPNsense/GameControl/"* /usr/local/opnsense/mvc/app/controllers/OPNsense/GameControl/
cp -R "${BASE_DIR}/usr/local/opnsense/mvc/app/models/OPNsense/GameControl/"* /usr/local/opnsense/mvc/app/models/OPNsense/GameControl/
cp -R "${BASE_DIR}/usr/local/opnsense/mvc/app/views/OPNsense/GameControl/"* /usr/local/opnsense/mvc/app/views/OPNsense/GameControl/
cp -R "${BASE_DIR}/usr/local/opnsense/scripts/OPNsense/GameControl/"* /usr/local/opnsense/scripts/OPNsense/GameControl/
cp "${BASE_DIR}/usr/local/opnsense/service/conf/actions.d/actions_gamecontrol.conf" /usr/local/opnsense/service/conf/actions.d/

# 4. Ajustar permisos
echo "[4/6] Configurando permisos de ejecucion y propiedad de usuario web..."
chmod +x /usr/local/opnsense/scripts/OPNsense/GameControl/update_rules.py

# Inicializar archivo de estado con permisos para el usuario del servidor web (www)
touch /var/etc/gamecontrol_unblocked.json
if [ ! -s /var/etc/gamecontrol_unblocked.json ]; then
    echo '{"unblocked": [], "updated_at": "initial"}' > /var/etc/gamecontrol_unblocked.json
fi
chmod 666 /var/etc/gamecontrol_unblocked.json
chown www:wheel /var/etc/gamecontrol_unblocked.json 2>/dev/null || true

touch /var/etc/gamecontrol_domains.txt
chmod 666 /var/etc/gamecontrol_domains.txt
chown www:wheel /var/etc/gamecontrol_domains.txt 2>/dev/null || true

touch /var/etc/gamecontrol_adguard_rules.txt
chmod 666 /var/etc/gamecontrol_adguard_rules.txt
chown www:wheel /var/etc/gamecontrol_adguard_rules.txt 2>/dev/null || true

# Inicializar log con permisos de escritura completa
touch /var/log/gamecontrol.log
chmod 666 /var/log/gamecontrol.log
chown www:wheel /var/log/gamecontrol.log 2>/dev/null || true

# 5. Reconstruir cachés de OPNsense y configd
echo "[5/6] Reconstruyendo caches de OPNsense y reiniciando configd..."
if [ -f /usr/local/etc/rc.configure_plugins ]; then
    /usr/local/etc/rc.configure_plugins
fi

if command -v pluginctl >/dev/null 2>&1; then
    pluginctl -c configd
    pluginctl -s configd restart
fi

# 6. Sincronizacion inicial de reglas
echo "[6/6] Ejecutando sincronizacion inicial de reglas con AdGuard Home..."
/usr/local/opnsense/scripts/OPNsense/GameControl/update_rules.py

echo "============================================================"
echo "¡Instalación completada exitosamente!"
echo "Acceso WEB: Servicios -> Escolarapp Game Control"
echo "============================================================"
