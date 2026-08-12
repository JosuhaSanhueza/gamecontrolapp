#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
Escolarapp Game Manager - AdGuard Home Rule Synchronization Script
OPNsense 26.7+ / FreeBSD 15
"""

import sys
import os
import json
import urllib.request
import urllib.error
import datetime
import re
import subprocess
import base64

CONFIG_FILE = "/var/etc/gamecontrol_config.json"
LOCAL_DOMAINS_CACHE = "/var/etc/gamecontrol_domains.txt"
STATE_FILE = "/var/etc/gamecontrol_unblocked.json"
CUSTOM_RULES_FILE = "/var/etc/gamecontrol_adguard_rules.txt"
LOG_FILE = "/var/log/gamecontrol.log"

DEFAULT_CONFIG = {
    "adguard_host": "192.168.12.1",
    "adguard_port": "3000",
    "adguard_user": "",
    "adguard_pass": "",
    "blocklist_url": "https://raw.githubusercontent.com/JosuhaSanhueza/BlockList/refs/heads/main/GamesBlockList.txt",
    "ip_start": "192.168.12.101",
    "ip_end": "192.168.12.145"
}

# Lista embebida de respaldo con dominios de juegos y servidores CDN de imágenes/estilos
FALLBACK_DOMAINS = [
    "1001juegos.com", "13acae8c-ec6a-4823-b1a2-8ea20cea56e7.poki-gdn.com", "1games.io", "2v2.io", "40servidoresmc.es",
    "5dd2c5c4-015f-11ea-ad56-9cb6d0d995f7.poki-gdn.com", "5dd312fa-015f-11ea-ad56-9cb6d0d995f7.poki-gdn.com",
    "66-ez.gitlab.io", "67clicker.bitbucket.io", "6922b02c-40d6-4b41-8250-70ff32fd9b3c.poki-gdn.com", "8games.net",
    "a.poki-cdn.com", "a10.com", "addictinggames.com", "aeon-network.net", "agame.com", "agaonline.io", "agar-io.com",
    "agar.io", "agar.live", "agarcity.io", "agario.com", "agarz.com", "allwebgames.com", "amogus.io", "amongus-online.net",
    "amongus.uk", "amongusfree.io", "amongusonline.io", "amongusplay.online", "arch.lol", "arch.mc", "arealme.com",
    "armorgames.online", "assets.gd.sbs.softgames.de", "aternos.org", "axenthost.com", "azagames.io", "azgames.io",
    "badparentingame.io", "base44.app", "blipzi.com", "bloxd.io", "boing.es",
    "c42ea1fd-7ebe-4bc4-b543-15c26b1fc457.poki-gdn.com", "classroom80x.com", "classrooms6x.gitlab.io", "cleverappssg.com",
    "clickspersecond.com", "cloudfront.net", "cloudmoonapp.com", "cokitos.com", "cooljuegos.com", "cpstest.click",
    "cpstest.net", "cpstest.org", "cptest.io", "craftnite.io", "crazygames.com", "crazygames2.com", "crazygames8.com",
    "cryzen.io", "cubecraft.net", "dashmetry.com", "dashmetry.io", "dashnet.org", "deadshot.io", "delt.io",
    "diegosjuegos.com", "eaglecraft.com.co", "eaglecraft.com", "eaglecraftgame.io", "eaglecraftonline.bitbucket.io",
    "eaglercraft.app", "eaglercraft.com", "eaglercraft.dev", "eaglercraft.ir", "eaglercraft.tools", "eaglercraft.win",
    "eaglercraft1-8.github.io", "eaglercraftgame.io", "eaglercrafthub.com", "eaglercraftservers.com", "eaglercraftweb.com",
    "eaglercraftx.com", "easyfun.gg", "edgesuite.net", "emupedia.net", "emuvault-2.firebaseapp.com", "epicgames.com",
    "essential.gg", "eu.org", "fastly.net", "fivenightsatfreddysgame.io", "flappybird.io", "fnaffree.io", "fnf-games.io",
    "fnfgo.com", "fr9.es", "freedombrowser.org", "freegames.com", "freegames.io", "freegames2.com", "freegames9.com",
    "freemcserver.net", "fridaynightfunkin.app", "friv-2017.com", "friv-7.com", "friv.cm", "friv.com", "friv.io",
    "friv.lol", "friv.uno", "friv1000.com", "friv2021.com", "friv2online.com", "friv4school.com", "frivantiguo.net",
    "frivclasico.co", "frivclassic.com", "frivclassic.github.io", "frivextra.com", "frivez.com", "frivjogosonline.com.br",
    "frivmax.com", "frivoriginal.com", "frivplus.com", "frivusa.com", "frvr.com", "futbol-11.com", "gameflare.online",
    "gamepix.com", "games-games.com", "games.com", "games4.com", "games44.com", "gartic.io", "garticphone.com",
    "geodash.org", "geometry-dash-lite.io", "geometry-dash.net", "geometry-dashpc.com", "geometry-games.io",
    "geometry-lite.com", "geometry-lite2.io", "geometry.games", "geometrydash-lite.io", "geometrydash-pc.com",
    "geometrydash.com", "geometrydash.es", "geometrydash.gg", "geometrydash.online", "geometrydashh.es",
    "geometrydashlite2.io", "geometrydashlite22.io", "geometrydashwave.com", "geometrygames.io", "geometrylitepc.io",
    "geometydashwave.io", "github.io", "gitlab.io-games.com", "giveawayoftheday.com", "googlehosted.com",
    "granny-games.com", "granny-online.com", "granny.es", "granny.games", "granny.gg", "granny.io", "granny1.io",
    "granny2.io", "grannyonline.io", "hahagames.com", "happinessad.github.io", "haxball.com", "hdgames.com",
    "holajuegos.com", "hole-io.com", "holeio.com", "hoodamath.com", "hotgames.io", "hypixel.net", "img.poki-cdn.com",
    "impostor.io", "io-games.com", "io-games.io", "irv77.github.io", "isladejuegos.com", "itch.io", "jetspaz.com",
    "jeuxdefriv2015.com", "jklm.fun", "juegaenlineachile.com", "juegos.com", "juegos.games", "juegos.io",
    "juegosdechicas.com", "juegosfriv-2020.com", "juegosfriv2015.com", "juegosfriv2016.net", "juegosfriv2017.net",
    "juegosfriv2018.net", "juegosfriv3.com", "juegosfrivolo.com", "juegosgratis.games", "juegosjuegos.ws",
    "kbhgames.com", "keepwork.com", "kiz10.com", "kizi.com", "kizi2.com", "kizi5.com", "kongregate.io",
    "kongregate.online", "kour.io", "krunker.io", "kyabai.com", "legionsdk.com", "luckyblocks.io", "maddox.games",
    "makeitmeme.com", "mcdle.net", "mcraft.fun", "mcsrc.dev", "meegames.com", "mergecakegame.com", "messcraft.ovh",
    "mine-craft.io", "minecraft-eaglercraft.github.io", "minecraft-games.com", "minecraft.com", "minecraft.net",
    "minecraftclassic.online", "minecraftforfreex.com", "minecraftforge.net", "minelatino.com", "minijuegos.com",
    "minijuegos.games", "minijuegosgratis.com", "miniplay.com", "mobirix.com", "mobirix.net", "morefriv.com",
    "msauth.net", "msn.com", "msnfun.com", "msngames.com", "nargames.com", "narrow.one", "neal.fun", "neoteo.com",
    "newgrounds.com", "nite.games", "novaskin.me", "now.gg", "nowgames.io", "ohgames.io", "onlinegames.io",
    "onlinegames.net", "ouiheberg.com", "play-games.com", "playbrain.games", "playeaglercraft.com", "playgama.com",
    "playhop.com", "playminigames.net", "playspark.net", "poki-cdn.com", "poki-games.com", "poki-gdn.com",
    "poki.com", "poki.io", "poki1.com", "purogames.com.br", "q13x.com", "roblox.com", "rocketgames.io",
    "rocketgoal.io", "rocketleague.com", "scalacube.com", "scaryteacher-3d.io", "sentry.io", "servidoresminecraft.info",
    "shellshock.io", "shellshockers.io", "shellshockers2.com", "shhnowisnottheti.me", "sigmally.com", "silvergames.com",
    "silvergames.io", "slither.com", "slithergame.io", "slope3.com", "slopegame2.com", "slopeunblocked.games",
    "smcraft.fun", "snokido.com", "spacewaves2.org", "start.gg", "steamcommunity.com", "steampowered.com",
    "stickhook.io", "stickman-unblocked.github.io", "stickmanhookgame.org", "stickmanswing.io", "stumbleguys.com",
    "sunfs.app", "sunstudio.io", "theludos.com", "topeaglerservers.com", "topg.org", "topgames.gg", "twoplayergames.org",
    "ubg76.gitlab.io", "ug76.gitlab.io", "unblocked-games.com", "unity3d.com", "v.poki-cdn.com", "veck.io", "veckio.io",
    "venge.io", "vercel.app", "vidaextra.com", "we-dashers.github.io", "web-dashers.github.io", "wordle-games.com",
    "xbitlabs.com", "y8-games.com", "y8.com", "y8games2.com", "yandex.com", "zapgames.io", "zentic.org", "zynga.com",
    "mineplay.io", "eaglercraft.club", "fridaynightfunkin.net", "ligadegamers.com", "optijuegos.net", "opticraft.net"
]

def log(message, level="INFO"):
    timestamp = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    log_entry = f"[{timestamp}] [{level}] {message}"
    print(log_entry)
    
    try:
        log_dir = os.path.dirname(LOG_FILE)
        if not os.path.exists(log_dir):
            os.makedirs(log_dir, exist_ok=True)
        with open(LOG_FILE, "a", encoding="utf-8") as f:
            f.write(log_entry + "\n")
    except Exception as e:
        print(f"Error escribiendo en log: {e}", file=sys.stderr)

def get_config():
    config = dict(DEFAULT_CONFIG)
    if os.path.exists(CONFIG_FILE):
        try:
            with open(CONFIG_FILE, "r", encoding="utf-8") as f:
                user_cfg = json.load(f)
                if isinstance(user_cfg, dict):
                    config.update(user_cfg)
        except Exception as e:
            log(f"Error leyendo configuración desde {CONFIG_FILE}: {e}", "WARNING")
    return config

def fetch_domains(blocklist_url):
    domains = set()
    
    if not blocklist_url:
        blocklist_url = DEFAULT_CONFIG["blocklist_url"]
        
    try:
        log(f"Descargando lista de juegos desde {blocklist_url}...")
        res = subprocess.run(["curl", "-sSL", "--connect-timeout", "4", blocklist_url], capture_output=True, text=True)
        content = ""
        if res.returncode == 0 and len(res.stdout) > 100:
            content = res.stdout
        else:
            req = urllib.request.Request(
                blocklist_url, 
                headers={"User-Agent": "OPNsense-GameControl/1.0"}
            )
            with urllib.request.urlopen(req, timeout=4) as response:
                content = response.read().decode('utf-8')

        if content:
            for line in content.splitlines():
                line = line.strip()
                if not line or line.startswith("#") or line.startswith("!"):
                    continue
                clean_dom = re.sub(r"^[\|@]*", "", line)
                clean_dom = re.sub(r"\^.*$", "", clean_dom).strip()
                if clean_dom:
                    domains.add(clean_dom)
            
            if len(domains) > 0:
                log(f"Descargados {len(domains)} dominios de juegos exitosamente.")
                try:
                    os.makedirs(os.path.dirname(LOCAL_DOMAINS_CACHE), exist_ok=True)
                    with open(LOCAL_DOMAINS_CACHE, "w", encoding="utf-8") as f:
                        f.write("\n".join(sorted(domains)))
                except Exception:
                    pass
                return sorted(domains)
            
    except Exception as e:
        log(f"Aviso al descargar lista remota: {e}. Usando lista completa embebida.", "WARNING")

    log(f"Cargados {len(FALLBACK_DOMAINS)} dominios de juegos desde la lista embebida.")
    try:
        os.makedirs(os.path.dirname(LOCAL_DOMAINS_CACHE), exist_ok=True)
        with open(LOCAL_DOMAINS_CACHE, "w", encoding="utf-8") as f:
            f.write("\n".join(FALLBACK_DOMAINS))
    except Exception:
        pass
        
    return sorted(FALLBACK_DOMAINS)

def get_unblocked_ips():
    if not os.path.exists(STATE_FILE):
        return []
    try:
        with open(STATE_FILE, "r", encoding="utf-8") as f:
            data = json.load(f)
            return data.get("unblocked", [])
    except Exception as e:
        log(f"Error leyendo archivo de estado {STATE_FILE}: {e}", "ERROR")
        return []

def generate_rules(domains, unblocked_ips):
    if not unblocked_ips:
        return []
        
    client_str = "|".join(unblocked_ips)
    rules = []
    
    for domain in domains:
        rule = f"@@||{domain}^$client={client_str}"
        rules.append(rule)
        
    return rules

def send_rules_to_adguard_api(rules, cfg):
    user = cfg.get("adguard_user", "").strip()
    password = cfg.get("adguard_pass", "").strip()
    host = cfg.get("adguard_host", "192.168.12.1").strip()
    port = cfg.get("adguard_port", "3000").strip()

    headers = {"Content-Type": "application/json"}
    
    if user or password:
        auth_str = f"{user}:{password}"
        b64_auth = base64.b64encode(auth_str.encode('utf-8')).decode('utf-8')
        headers["Authorization"] = f"Basic {b64_auth}"

    payload = json.dumps({"rules": rules}).encode('utf-8')
    
    hosts_to_try = [host, "127.0.0.1", "localhost"]
    for h in hosts_to_try:
        if not h:
            continue
        url = f"http://{h}:{port}/control/filtering/set_rules"
        try:
            req = urllib.request.Request(url, data=payload, headers=headers, method="POST")
            with urllib.request.urlopen(req, timeout=5) as resp:
                if resp.status == 200:
                    log(f"Reglas guardadas exitosamente en AdGuard API vía {url} (Estado {resp.status}).")
                    return True
        except Exception as e:
            log(f"Intento API a {url} falló: {e}", "WARNING")
            
    return False

def get_adguard_yaml_files():
    found = []
    try:
        res = subprocess.run(["ps", "auxw"], capture_output=True, text=True)
        for line in res.stdout.splitlines():
            if "AdGuardHome" in line:
                m_c = re.search(r"-c\s+([^\s]+)", line)
                if m_c and os.path.exists(m_c.group(1)):
                    found.append(m_c.group(1))
                m_w = re.search(r"-w\s+([^\s]+)", line)
                if m_w:
                    w_yaml = os.path.join(m_w.group(1), "AdGuardHome.yaml")
                    if os.path.exists(w_yaml) and w_yaml not in found:
                        found.append(w_yaml)
    except Exception:
        pass

    candidates = [
        "/usr/local/bin/AdGuardHome.yaml",
        "/usr/local/etc/AdGuardHome.yaml",
        "/usr/local/AdGuardHome/AdGuardHome.yaml",
        "/var/db/adguardhome/AdGuardHome.yaml",
        "/var/db/AdGuardHome/AdGuardHome.yaml",
        "/usr/local/etc/adguardhome.yaml",
        "/opt/AdGuardHome/AdGuardHome.yaml"
    ]
    for p in candidates:
        if os.path.exists(p) and p not in found:
            found.append(p)
            
    return found

def save_custom_rules_file(rules):
    try:
        os.makedirs(os.path.dirname(CUSTOM_RULES_FILE), exist_ok=True)
        with open(CUSTOM_RULES_FILE, "w", encoding="utf-8") as f:
            f.write("# Rules generated by Escolarapp Game Manager\n")
            f.write("\n".join(rules) + "\n")
        log(f"Guardadas {len(rules)} reglas en {CUSTOM_RULES_FILE}.")
    except Exception as e:
        log(f"Error escribiendo archivo de reglas: {e}", "ERROR")

def update_adguard_yaml_directly(rules, cfg):
    # 1. Enviar directamente a la API Web de AdGuard con credenciales dinámicas
    api_success = send_rules_to_adguard_api(rules, cfg)
    if api_success:
        return True

    # 2. Modificar el archivo estático AdGuardHome.yaml si la API no respondiera
    yaml_files = get_adguard_yaml_files()
    if not yaml_files:
        log("No se encontraron archivos AdGuardHome.yaml en el sistema.", "ERROR")
        return False

    log(f"Archivos AdGuardHome.yaml detectados ({len(yaml_files)}): {', '.join(yaml_files)}")

    for yaml_path in yaml_files:
        try:
            with open(yaml_path, "r", encoding="utf-8") as f:
                content = f.read()

            if "filtering:" not in content and "dns:" not in content and "bind_port:" not in content:
                continue

            lines = content.splitlines()

            # Extraer reglas manuales del usuario
            manual_rules = []
            in_ur = False
            for line in lines:
                stripped = line.strip()
                if stripped.startswith("user_rules:"):
                    in_ur = True
                    continue
                if in_ur:
                    if line.startswith("  -") or line.startswith("    -"):
                        rule_val = re.sub(r"^\s*-\s*['\"]?", "", line)
                        rule_val = re.sub(r"['\"]?\s*$", "", rule_val)
                        if rule_val and "$client=" not in rule_val and "Auto-generated" not in rule_val:
                            manual_rules.append(rule_val)
                    elif line and not line.startswith(" ") and not line.startswith("\t") and not stripped.startswith("#"):
                        in_ur = False

            all_user_rules = []
            for r in rules:
                all_user_rules.append(r)
            for mr in manual_rules:
                if mr not in all_user_rules:
                    all_user_rules.append(mr)

            cleaned_lines = []
            skip_root_user_rules = False
            for line in lines:
                if re.match(r"^user_rules\s*:", line):
                    skip_root_user_rules = True
                    continue
                if skip_root_user_rules:
                    if line.startswith("  -") or line.startswith("    -") or line.strip() == "[]" or line.strip() == "":
                        continue
                    else:
                        skip_root_user_rules = False
                cleaned_lines.append(line)

            new_lines = []
            in_filtering = False
            user_rules_written = False
            skip_old_user_rules = False

            for line in cleaned_lines:
                stripped = line.strip()

                if line.startswith("filtering:"):
                    in_filtering = True
                    new_lines.append(line)
                    continue

                if in_filtering and stripped.startswith("user_rules:"):
                    skip_old_user_rules = True
                    user_rules_written = True
                    new_lines.append("  user_rules:")
                    for r in all_user_rules:
                        safe_r = r.replace("'", "''")
                        new_lines.append(f"  - '{safe_r}'")
                    continue

                if skip_old_user_rules:
                    if line.startswith("  -") or line.startswith("    -") or stripped.startswith("#"):
                        continue
                    else:
                        skip_old_user_rules = False

                if in_filtering and not user_rules_written and line and not line.startswith(" ") and not line.startswith("\t") and not stripped.startswith("#"):
                    new_lines.append("  user_rules:")
                    for r in all_user_rules:
                        safe_r = r.replace("'", "''")
                        new_lines.append(f"  - '{safe_r}'")
                    user_rules_written = True
                    in_filtering = False
                    new_lines.append(line)
                    continue

                new_lines.append(line)

            if not user_rules_written:
                new_lines.append("filtering:")
                new_lines.append("  user_rules:")
                for r in all_user_rules:
                    safe_r = r.replace("'", "''")
                    new_lines.append(f"  - '{safe_r}'")

            with open(yaml_path, "w", encoding="utf-8") as f:
                f.write("\n".join(new_lines) + "\n")

            log(f"Guardadas {len(all_user_rules)} reglas en {yaml_path} bajo filtering.user_rules.")

        except Exception as e:
            log(f"Error modificando {yaml_path}: {e}", "ERROR")

    restart_adguard_service()
    return True

def restart_adguard_service():
    log("Refrescando y recargando el servicio de AdGuard Home...")
    commands = [
        ["configctl", "adguardhome", "restart"],
        ["pluginctl", "-s", "adguardhome", "restart"],
        ["/usr/local/etc/rc.d/adguardhome_plugin", "restart"],
        ["service", "adguardhome", "restart"],
        ["pkill", "-HUP", "-f", "AdGuardHome"]
    ]
    for cmd in commands:
        try:
            res = subprocess.run(cmd, capture_output=True, timeout=5)
            if res.returncode == 0:
                log(f"Comando exitoso: {' '.join(cmd)}")
        except Exception:
            pass

def main():
    log("=== Inicio de Sincronización de Reglas de Juego ===")
    
    cfg = get_config()
    domains = fetch_domains(cfg.get("blocklist_url"))
    unblocked_ips = get_unblocked_ips()
    
    if unblocked_ips:
        log(f"Equipos con juegos HABILITADOS ({len(unblocked_ips)}): {', '.join(unblocked_ips)}")
    else:
        log("Todos los alumnos tienen juegos BLOQUEADOS (0 exenciones).")
        
    rules = generate_rules(domains, unblocked_ips)
    log(f"Generadas {len(rules)} reglas de exención.")
    
    save_custom_rules_file(rules)
    update_adguard_yaml_directly(rules, cfg)
        
    log("=== Sincronización Completada exitosamente ===")

if __name__ == "__main__":
    main()
