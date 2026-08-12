{#
 # Copyright (C) 2026 Escolarapp Game Manager
 # All rights reserved.
 #}

<style>
    .gamecontrol-header {
        background: linear-gradient(135deg, #1e1e2f 0%, #2d2b55 100%);
        color: #ffffff;
        padding: 20px 25px;
        border-radius: 8px;
        margin-bottom: 25px;
        box-shadow: 0 4px 15px rgba(0, 0, 0, 0.15);
    }

    .gamecontrol-header h1 {
        margin: 0;
        font-size: 24px;
        font-weight: 600;
        color: #ffffff !important;
        display: flex;
        align-items: center;
        gap: 12px;
    }

    .stat-card {
        background: #252836 !important;
        border: 1px solid #333748 !important;
        border-radius: 8px;
        padding: 15px;
        text-align: center;
        box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
    }

    .stat-card .stat-label {
        font-size: 13px;
        font-weight: 700;
        color: #a0aec0 !important;
        text-transform: uppercase;
        letter-spacing: 0.5px;
        display: block;
        margin-bottom: 5px;
    }

    .stat-card .stat-number {
        font-size: 32px;
        font-weight: 800;
        line-height: 1.2;
    }

    .badge-status-blocked {
        background-color: #e74c3c !important;
        color: #ffffff !important;
        padding: 6px 14px;
        border-radius: 50px;
        font-weight: 700;
        font-size: 12px;
        display: inline-block;
    }

    .badge-status-unblocked {
        background-color: #2ecc71 !important;
        color: #ffffff !important;
        padding: 6px 14px;
        border-radius: 50px;
        font-weight: 700;
        font-size: 12px;
        display: inline-block;
    }

    .btn-action-enable {
        background-color: #27ae60 !important;
        color: #ffffff !important;
        font-weight: 700 !important;
        border: 1px solid #219653 !important;
        padding: 6px 16px;
        border-radius: 4px;
        font-size: 13px;
        cursor: pointer;
        transition: all 0.2s ease-in-out;
    }

    .btn-action-enable:hover {
        background-color: #219653 !important;
        color: #ffffff !important;
        box-shadow: 0 0 10px rgba(39, 174, 96, 0.4);
    }

    .btn-action-disable {
        background-color: #e74c3c !important;
        color: #ffffff !important;
        font-weight: 700 !important;
        border: 1px solid #c0392b !important;
        padding: 6px 16px;
        border-radius: 4px;
        font-size: 13px;
        cursor: pointer;
        transition: all 0.2s ease-in-out;
    }

    .btn-action-disable:hover {
        background-color: #c0392b !important;
        color: #ffffff !important;
        box-shadow: 0 0 10px rgba(231, 76, 60, 0.4);
    }

    .log-container {
        background-color: #111827;
        color: #10b981;
        font-family: 'Courier New', Courier, monospace;
        padding: 15px;
        border-radius: 6px;
        height: 380px;
        overflow-y: auto;
        font-size: 13px;
        white-space: pre-wrap;
        border: 1px solid #1f2937;
    }

    .btn-bulk-block {
        background-color: #e74c3c !important;
        color: #ffffff !important;
        font-weight: 700 !important;
        font-size: 14px;
    }

    .btn-bulk-unblock {
        background-color: #27ae60 !important;
        color: #ffffff !important;
        font-weight: 700 !important;
        font-size: 14px;
    }
</style>

<div class="content-box">
    <!-- Header banner -->
    <div class="gamecontrol-header">
        <h1>
            <i class="fa fa-gamepad" aria-hidden="true"></i> 
            ESCOLARAPP GAME MANAGER
        </h1>
        <p class="mb-0" style="color: #cbd5e1 !important; margin-top: 5px; font-size: 14px;">
            Control granular y filtrado DNS por cliente (AdGuard Home Integration - OPNsense 26.7+)
        </p>
    </div>

    <!-- Navigation Tabs -->
    <ul class="nav nav-tabs" data-tabs="tabs" id="maintabs">
        <li class="active">
            <a data-toggle="tab" href="#control-tab">
                <i class="fa fa-desktop" aria-hidden="true"></i> Control Modular
            </a>
        </li>
        <li>
            <a data-toggle="tab" href="#config-tab">
                <i class="fa fa-cogs" aria-hidden="true"></i> Configuración Parámetros
            </a>
        </li>
        <li>
            <a data-toggle="tab" href="#guide-tab">
                <i class="fa fa-book" aria-hidden="true"></i> Guía de Configuración
            </a>
        </li>
        <li>
            <a data-toggle="tab" href="#logs-tab">
                <i class="fa fa-terminal" aria-hidden="true"></i> Depurador & Logs
            </a>
        </li>
    </ul>

    <!-- Tab Contents -->
    <div class="tab-content content-box" style="padding: 20px;">
        
        <!-- TAB 1: CONTROL MODULAR -->
        <div id="control-tab" class="tab-pane fade in active">
            <!-- Counters & Actions bar -->
            <div class="row" style="margin-bottom: 20px;">
                <div class="col-md-3">
                    <div class="stat-card">
                        <span class="stat-label">Total Equipos LAN</span>
                        <div class="stat-number" style="color: #3b82f6;" id="stat-total">0</div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="stat-card">
                        <span class="stat-label">Juegos Bloqueados</span>
                        <div class="stat-number" style="color: #ef4444;" id="stat-blocked">0</div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="stat-card">
                        <span class="stat-label">Juegos Habilitados</span>
                        <div class="stat-number" style="color: #10b981;" id="stat-unblocked">0</div>
                    </div>
                </div>
                <div class="col-md-3" style="display: flex; flex-direction: column; justify-content: center; gap: 8px;">
                    <button class="btn btn-bulk-block btn-block" id="btn-block-all">
                        <i class="fa fa-lock"></i> Bloquear Todos
                    </button>
                    <button class="btn btn-bulk-unblock btn-block" id="btn-unblock-all">
                        <i class="fa fa-gamepad"></i> Habilitar Juegos a Todos
                    </button>
                </div>
            </div>

            <hr style="border-color: #333748;"/>

            <!-- Filter Controls -->
            <div class="row" style="margin-bottom: 15px;">
                <div class="col-md-6">
                    <div class="input-group">
                        <span class="input-group-addon"><i class="fa fa-search"></i></span>
                        <input type="text" id="search-filter" class="form-control" placeholder="Filtrar por IP o Estudiante/Hostname...">
                    </div>
                </div>
                <div class="col-md-6 text-right">
                    <button class="btn btn-default" id="btn-refresh">
                        <i class="fa fa-refresh"></i> Actualizar Lista
                    </button>
                </div>
            </div>

            <!-- Hosts Table -->
            <div class="table-responsive">
                <table class="table table-striped table-hover align-middle" id="table-hosts">
                    <thead>
                        <tr>
                            <th style="width: 5%;">#</th>
                            <th style="width: 25%;">Dirección IP</th>
                            <th style="width: 35%;">Estudiante / Hostname</th>
                            <th style="width: 20%;">Estado de Acceso</th>
                            <th style="width: 15%; text-align: center;">Acción</th>
                        </tr>
                    </thead>
                    <tbody id="hosts-tbody">
                        <tr>
                            <td colspan="5" class="text-center" style="padding: 20px;">
                                <i class="fa fa-spinner fa-spin fa-2x"></i><br>Cargando lista de equipos...
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- TAB 2: CONFIGURACIÓN PARÁMETROS -->
        <div id="config-tab" class="tab-pane fade">
            <div class="panel panel-default">
                <div class="panel-heading">
                    <h3 class="panel-title"><i class="fa fa-cogs"></i> Parámetros del Plugin y AdGuard Home</h3>
                </div>
                <div class="panel-body">
                    <form id="form-config" onsubmit="return false;">
                        <div class="row">
                            <div class="col-md-6">
                                <h4><i class="fa fa-server"></i> Conexión AdGuard Home</h4>
                                <div class="form-group">
                                    <label for="cfg-adguard-host">Host / IP de AdGuard Home:</label>
                                    <input type="text" class="form-control" id="cfg-adguard-host" placeholder="ej: 192.168.12.1">
                                    <span class="help-block">Dirección IP donde escucha la interfaz de administración de AdGuard.</span>
                                </div>
                                <div class="form-group">
                                    <label for="cfg-adguard-port">Puerto de AdGuard Home:</label>
                                    <input type="text" class="form-control" id="cfg-adguard-port" placeholder="ej: 3000">
                                </div>
                                <div class="form-group">
                                    <label for="cfg-adguard-user">Usuario de AdGuard Home:</label>
                                    <input type="text" class="form-control" id="cfg-adguard-user" placeholder="ej: admin">
                                </div>
                                <div class="form-group">
                                    <label for="cfg-adguard-pass">Contraseña de AdGuard Home:</label>
                                    <input type="password" class="form-control" id="cfg-adguard-pass" placeholder="Ingresa la contraseña de AdGuard">
                                </div>
                            </div>

                            <div class="col-md-6">
                                <h4><i class="fa fa-sliders"></i> Rangos IP y Lista Remota</h4>
                                <div class="form-group">
                                    <label for="cfg-ip-start">IP Inicial del Rango LAN:</label>
                                    <input type="text" class="form-control" id="cfg-ip-start" placeholder="ej: 192.168.12.101">
                                    <span class="help-block">Dirección IP inicial del laboratorio.</span>
                                </div>
                                <div class="form-group">
                                    <label for="cfg-ip-end">IP Final del Rango LAN:</label>
                                    <input type="text" class="form-control" id="cfg-ip-end" placeholder="ej: 192.168.12.145">
                                    <span class="help-block">Dirección IP final del laboratorio.</span>
                                </div>
                                <div class="form-group">
                                    <label for="cfg-blocklist-url">URL de la Lista de Bloqueo de Juegos:</label>
                                    <input type="text" class="form-control" id="cfg-blocklist-url" placeholder="https://raw.githubusercontent.com/.../GamesBlockList.txt">
                                </div>
                            </div>
                        </div>

                        <hr style="border-color: #333748;"/>

                        <div class="text-right">
                            <button type="button" class="btn btn-primary" id="btn-save-config">
                                <i class="fa fa-save"></i> Guardar Configuración
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>

        <!-- TAB 3: GUÍA DE CONFIGURACIÓN -->
        <div id="guide-tab" class="tab-pane fade">
            <div class="panel panel-default">
                <div class="panel-heading">
                    <h3 class="panel-title"><i class="fa fa-info-circle"></i> Arquitectura de Red y Servicios</h3>
                </div>
                <div class="panel-body">
                    <h4>1. AdGuard Home (Puerto 53)</h4>
                    <ul>
                        <li><strong>Resolución DNS LAN:</strong> AdGuard Home atiende las peticiones respondiendo a toda la red escolar.</li>
                        <li><strong>Lista de Bloqueo Activa:</strong> Mantiene cargada la lista <code>GamesBlockList.txt</code> (340+ dominios de juegos desde GitHub / repositorio personal).</li>
                        <li><strong>Upstream DNS Cifrado:</strong> Utiliza DNS sobre TLS (DoT) como <code>tls://1.1.1.1</code> o <code>family.cloudflare-dns.com</code>.</li>
                        <li><strong>Caché en RAM:</strong> Asignado a 256 MB para máxima velocidad de respuesta local.</li>
                        <li><strong>Unbound DNS:</strong> Se encuentra deshabilitado para evitar conflictos en el puerto 53.</li>
                    </ul>

                    <h4>2. Mecanismo de Desbloqueo Granular (Pipe Syntax)</h4>
                    <p>
                        Para permitir el acceso a videojuegos a un grupo de estudiantes mientras se bloquea al resto, AdGuard Home evalúa la regla de exención compacta:
                    </p>
                    <pre>@@||dominio.com^$client=192.168.12.101|192.168.12.102</pre>

                    <h4>3. Fuente de la Lista de Bloqueo</h4>
                    <p>
                        Repositorio oficial de la lista de bloqueo: 
                        <a href="https://raw.githubusercontent.com/JosuhaSanhueza/BlockList/refs/heads/main/GamesBlockList.txt" target="_blank" rel="noopener noreferrer">
                            GitHub JosuhaSanhueza/BlockList <i class="fa fa-external-link"></i>
                        </a>
                    </p>
                </div>
            </div>
        </div>

        <!-- TAB 4: DEPURADOR & LOGS -->
        <div id="logs-tab" class="tab-pane fade">
            <div class="row">
                <div class="col-md-12" style="margin-bottom: 15px;">
                    <div class="pull-right">
                        <button class="btn btn-default btn-sm" id="btn-refresh-logs">
                            <i class="fa fa-refresh"></i> Recargar Log
                        </button>
                    </div>
                    <h4 style="margin-top: 0;"><i class="fa fa-list-alt"></i> Registro de Operaciones (/var/log/gamecontrol.log)</h4>
                </div>
            </div>

            <div class="log-container" id="log-output">
                Cargando registros...
            </div>

            <div style="margin-top: 20px;">
                <h5><i class="fa fa-check-circle text-success"></i> IPs actualmente exentas (Juegos HABILITADOS):</h5>
                <div id="unblocked-ips-list">
                    <span class="text-muted">Ninguna</span>
                </div>
            </div>
        </div>

    </div>
</div>

<script>
    $(document).ready(function() {
        var hostsData = [];

        function loadConfig() {
            $.ajax({
                type: 'GET',
                url: '/api/gamecontrol/service/getConfig',
                dataType: 'json',
                success: function(data) {
                    if (data && data.status === 'ok' && data.config) {
                        var cfg = data.config;
                        $('#cfg-adguard-host').val(cfg.adguard_host || '');
                        $('#cfg-adguard-port').val(cfg.adguard_port || '');
                        $('#cfg-adguard-user').val(cfg.adguard_user || '');
                        $('#cfg-adguard-pass').val(cfg.adguard_pass || '');
                        $('#cfg-blocklist-url').val(cfg.blocklist_url || '');
                        $('#cfg-ip-start').val(cfg.ip_start || '');
                        $('#cfg-ip-end').val(cfg.ip_end || '');
                    }
                }
            });
        }

        function saveConfig() {
            var btn = $('#btn-save-config');
            btn.prop('disabled', true).html('<i class="fa fa-spinner fa-spin"></i> Guardando...');

            var payload = {
                adguard_host: $('#cfg-adguard-host').val().trim(),
                adguard_port: $('#cfg-adguard-port').val().trim(),
                adguard_user: $('#cfg-adguard-user').val().trim(),
                adguard_pass: $('#cfg-adguard-pass').val().trim(),
                blocklist_url: $('#cfg-blocklist-url').val().trim(),
                ip_start: $('#cfg-ip-start').val().trim(),
                ip_end: $('#cfg-ip-end').val().trim()
            };

            $.ajax({
                type: 'POST',
                url: '/api/gamecontrol/service/saveConfig',
                data: payload,
                dataType: 'json',
                success: function(data) {
                    btn.prop('disabled', false).html('<i class="fa fa-save"></i> Guardar Configuración');
                    if (data && data.status === 'ok') {
                        alert('Configuración guardada exitosamente.');
                        loadHosts();
                        loadLogs();
                    } else {
                        alert('Error guardando configuración: ' + (data.message || 'Error desconocido'));
                    }
                },
                error: function(xhr, status, error) {
                    btn.prop('disabled', false).html('<i class="fa fa-save"></i> Guardar Configuración');
                    alert('Error de conexión al guardar configuración (' + xhr.status + '): ' + error);
                }
            });
        }

        function loadHosts() {
            $.ajax({
                type: 'GET',
                url: '/api/gamecontrol/service/getHosts',
                dataType: 'json',
                success: function(data) {
                    if (data && data.status === 'ok') {
                        hostsData = data.hosts;
                        $('#stat-total').text(data.total);
                        $('#stat-blocked').text(data.blocked_count);
                        $('#stat-unblocked').text(data.unblocked_count);
                        renderTable();
                    } else {
                        $('#hosts-tbody').html('<tr><td colspan="5" class="text-danger text-center">Error al cargar datos.</td></tr>');
                    }
                },
                error: function() {
                    $('#hosts-tbody').html('<tr><td colspan="5" class="text-danger text-center">Error de comunicación con el servidor.</td></tr>');
                }
            });
        }

        function renderTable() {
            var filter = $('#search-filter').val().toLowerCase().trim();
            var html = '';
            var count = 0;

            $.each(hostsData, function(idx, item) {
                if (filter !== '') {
                    if (item.ip.toLowerCase().indexOf(filter) === -1 && item.hostname.toLowerCase().indexOf(filter) === -1) {
                        return true;
                    }
                }
                count++;
                var isUnblocked = (item.status === 0);
                var statusBadge = isUnblocked ? 
                    '<span class="badge-status-unblocked"><i class="fa fa-gamepad"></i> Habilitado</span>' : 
                    '<span class="badge-status-blocked"><i class="fa fa-lock"></i> Bloqueado</span>';
                
                var actionBtn = isUnblocked ?
                    '<button class="btn-action-disable btn-toggle" data-ip="' + item.ip + '" data-status="1"><i class="fa fa-lock"></i> Bloquear</button>' :
                    '<button class="btn-action-enable btn-toggle" data-ip="' + item.ip + '" data-status="0"><i class="fa fa-gamepad"></i> Habilitar</button>';

                html += '<tr>';
                html += '<td>' + count + '</td>';
                html += '<td><strong>' + item.ip + '</strong></td>';
                html += '<td>' + item.hostname + '</td>';
                html += '<td>' + statusBadge + '</td>';
                html += '<td style="text-align: center;">' + actionBtn + '</td>';
                html += '</tr>';
            });

            if (count === 0) {
                html = '<tr><td colspan="5" class="text-center text-muted">No se encontraron equipos que coincidan con la búsqueda.</td></tr>';
            }

            $('#hosts-tbody').html(html);
        }

        function loadLogs() {
            $.ajax({
                type: 'GET',
                url: '/api/gamecontrol/service/getLogs',
                dataType: 'json',
                success: function(data) {
                    if (data && data.status === 'ok') {
                        $('#log-output').text(data.logs.join("\n"));
                        if (data.unblocked && data.unblocked.length > 0) {
                            var badges = $.map(data.unblocked, function(ip) {
                                return '<span class="label label-success" style="margin-right: 5px; font-size: 12px; padding: 4px 8px;">' + ip + '</span>';
                            });
                            $('#unblocked-ips-list').html(badges.join(' '));
                        } else {
                            $('#unblocked-ips-list').html('<span class="text-muted">Ninguna (Todos los alumnos bloqueados)</span>');
                        }
                    }
                }
            });
        }

        // Search Filter Event
        $('#search-filter').on('keyup change', function() {
            renderTable();
        });

        // Toggle Single Host Event
        $(document).on('click', '.btn-toggle', function() {
            var btn = $(this);
            var ip = btn.data('ip');
            var targetStatus = btn.data('status');
            btn.prop('disabled', true).html('<i class="fa fa-spinner fa-spin"></i> Procesando...');

            $.ajax({
                type: 'POST',
                url: '/api/gamecontrol/service/toggleHost',
                data: { ip: ip, status: targetStatus },
                dataType: 'json',
                success: function(data) {
                    if (data && data.status === 'ok') {
                        loadHosts();
                        loadLogs();
                    } else {
                        alert('Respuesta API: ' + (data.message || JSON.stringify(data)));
                        btn.prop('disabled', false).html('<i class="fa fa-gamepad"></i> Habilitar');
                    }
                },
                error: function(xhr, status, error) {
                    alert('Error en llamada AJAX (' + xhr.status + '): ' + error);
                    btn.prop('disabled', false).html('<i class="fa fa-gamepad"></i> Habilitar');
                }
            });
        });

        // Save Config Event
        $('#btn-save-config').click(function() {
            saveConfig();
        });

        // Bulk Actions
        $('#btn-block-all').click(function() {
            if (confirm('¿Está seguro de BLOQUEAR el acceso a videojuegos a TODOS los alumnos?')) {
                $(this).prop('disabled', true);
                $.ajax({
                    type: 'POST',
                    url: '/api/gamecontrol/service/setAll',
                    data: { action: 'block_all', status: 1 },
                    dataType: 'json',
                    success: function() {
                        $('#btn-block-all').prop('disabled', false);
                        loadHosts();
                        loadLogs();
                    }
                });
            }
        });

        $('#btn-unblock-all').click(function() {
            if (confirm('¿Está seguro de HABILITAR los videojuegos a TODOS los alumnos?')) {
                $(this).prop('disabled', true);
                $.ajax({
                    type: 'POST',
                    url: '/api/gamecontrol/service/setAll',
                    data: { action: 'unblock_all', status: 0 },
                    dataType: 'json',
                    success: function() {
                        $('#btn-unblock-all').prop('disabled', false);
                        loadHosts();
                        loadLogs();
                    }
                });
            }
        });

        // Refresh Buttons
        $('#btn-refresh').click(function() {
            loadHosts();
        });

        $('#btn-refresh-logs').click(function() {
            loadLogs();
        });

        // Initial Load
        loadConfig();
        loadHosts();
        loadLogs();
    });
</script>
