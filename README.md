# Escolarapp Game Manager (`os-gamecontrol`)

Plugin nativo modular para **OPNsense 26.7+** que permite el control dinámico del acceso a juegos por cada equipo de laboratorio/alumno, integrándose directamente con la API REST de **AdGuard Home** (`POST /control/filtering/set_rules`).

![OPNsense Plugin](https://img.shields.io/badge/OPNsense-26.7+-orange.svg)
![FreeBSD](https://img.shields.io/badge/FreeBSD-15-blue.svg)
![AdGuard Home](https://img.shields.io/badge/AdGuard--Home-Integration-green.svg)

---

## 🚀 Características Principales

- 🎮 **Control Modular de Rangos IP Configurables**: Define la IP Inicial (ej: `192.168.12.101`) e IP Final (ej: `192.168.12.145`) desde la pestaña de configuración web para adaptarlo a cualquier subred o laboratorio escolar.
- 🔑 **Gestión de Credenciales en la Web UI**: Pestaña **⚙️ Configuración Parámetros** en el panel de OPNsense para ingresar el Usuario, Contraseña, Host y Puerto de AdGuard Home sin hardcodear claves en el código.
- 🌐 **Sincronización Directa por API REST**: Inyección instantánea de reglas de exención en tiempo real (`@@||dominio.com^$client=192.168.12.XXX`) sin interrupciones en la resolución DNS.
- 📦 **Soporte Completo para CDNs de Juegos (340+ Dominios)**: Exención automática de sitios principales (`poki.com`, `crazygames.com`, `roblox.com`) y servidores CDN de imágenes/estilos (`img.poki-cdn.com`, `a.poki-cdn.com`).
- 🖥️ **Integración Nativa con Dnsmasq**: Mapeo automático de nombres de host (ej: `Lab2-1` a `Lab2-45`) desde las reservas y arrendamientos de Dnsmasq / DHCP de OPNsense.
- 🌙 **Diseño Moderno e High-Contrast Dark Mode**: Interfaz gráfica responsiva con estadísticas en tiempo real y botones de acción rápida.

---

## 🛠️ Configuración en la Interfaz Web (OPNsense)

Al instalar el plugin, ingresa a **Servicios ➔ Escolarapp Game Control ➔ Configuración Parámetros**:

1. **Host / IP de AdGuard Home**: IP de la interfaz de administración (ej: `192.168.12.1`).
2. **Puerto de AdGuard Home**: Puerto de la API/UI (ej: `3000`).
3. **Usuario de AdGuard Home**: Tu usuario administrador de AdGuard.
4. **Contraseña de AdGuard Home**: Tu contraseña de AdGuard.
5. **Rango IP Inicial / Final**: Rango de IPs del laboratorio (ej: `192.168.12.101` a `192.168.12.145`).
6. **URL de Lista de Bloqueo**: URL remota de la lista de juegos en formato Hosts/AdGuard.

---

## 📥 Instalación Rápida

1. Clona el repositorio en la carpeta temporal de OPNsense:
   ```bash
   cd /tmp
   git clone https://github.com/JosuhaSanhueza/gamecontrolapp.git
   cd /tmp/gamecontrolapp
   ```

2. Ejecuta el script de instalación:
   ```bash
   sh install.sh
   ```

3. Accede al panel web de OPNsense:
   **Servicios ➔ Escolarapp Game Control**

---

## 🧹 Desinstalación Clean

Si necesitas remover el plugin de OPNsense:
```bash
cd /tmp/gamecontrolapp
sh cleanup.sh
```

---

## 👨‍💻 Autor y Licencia

Desarrollado para la gestión eficiente de laboratorios educativos en OPNsense.  
Licencia BSD 2-Clause.
