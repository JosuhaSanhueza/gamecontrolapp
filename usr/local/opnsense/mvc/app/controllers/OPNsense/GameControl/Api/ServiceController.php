<?php

/*
 * Copyright (C) 2026 Escolarapp Game Manager
 * All rights reserved.
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions are met:
 *
 * 1. Redistributions of source code must retain the above copyright notice,
 *    this list of conditions and the following disclaimer.
 *
 * 2. Redistributions in binary form must reproduce the above copyright notice,
 *    this list of conditions and the following disclaimer in the documentation
 *    and/or other materials provided with the distribution.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
 * AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
 * IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
 * ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE
 * LIABLE FOR ANY DIRECT REPUBLIC, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
 * CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
 * SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
 * INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
 * CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 * ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
 * POSSIBILITY OF SUCH DAMAGE.
 */

namespace OPNsense\GameControl\Api;

use OPNsense\Base\ApiControllerBase;
use OPNsense\Core\Backend;
use OPNsense\Core\Config;

class ServiceController extends ApiControllerBase
{
    private $stateFile = '/var/etc/gamecontrol_unblocked.json';
    private $configFile = '/var/etc/gamecontrol_config.json';
    private $logFile = '/var/log/gamecontrol.log';

    private $defaultConfig = [
        'adguard_host' => '192.168.12.1',
        'adguard_port' => '3000',
        'adguard_user' => '',
        'adguard_pass' => '',
        'blocklist_url' => 'https://raw.githubusercontent.com/JosuhaSanhueza/BlockList/refs/heads/main/GamesBlockList.txt',
        'ip_start' => '192.168.12.101',
        'ip_end' => '192.168.12.145'
    ];

    /**
     * Get module configuration
     */
    private function getConfig()
    {
        if (file_exists($this->configFile)) {
            $content = @file_get_contents($this->configFile);
            if ($content !== false) {
                $data = json_decode($content, true);
                if (is_array($data)) {
                    return array_merge($this->defaultConfig, $data);
                }
            }
        }
        return $this->defaultConfig;
    }

    /**
     * Save module configuration
     */
    private function saveConfig(array $config)
    {
        $dir = dirname($this->configFile);
        if (!is_dir($dir)) {
            @mkdir($dir, 0755, true);
        }

        $merged = array_merge($this->defaultConfig, $config);
        $written = @file_put_contents($this->configFile, json_encode($merged, JSON_PRETTY_PRINT));
        if ($written === false) {
            @chmod($this->configFile, 0666);
            @file_put_contents($this->configFile, json_encode($merged, JSON_PRETTY_PRINT));
        }
        return $merged;
    }

    /**
     * Generate list of IP addresses from range
     */
    private function getIPList($ipStart, $ipEnd)
    {
        $startLong = sprintf('%u', ip2long($ipStart));
        $endLong = sprintf('%u', ip2long($ipEnd));

        if ($startLong == 0 || $endLong == 0 || $startLong > $endLong) {
            $startLong = sprintf('%u', ip2long('192.168.12.101'));
            $endLong = sprintf('%u', ip2long('192.168.12.145'));
        }

        $ips = [];
        $count = 0;
        for ($l = (float)$startLong; $l <= (float)$endLong && $count < 500; $l++, $count++) {
            $ips[] = long2ip((int)$l);
        }
        return $ips;
    }

    /**
     * Read the unblocked IP list from JSON state file
     */
    private function getUnblockedIPs()
    {
        if (file_exists($this->stateFile)) {
            $content = @file_get_contents($this->stateFile);
            if ($content !== false) {
                $data = json_decode($content, true);
                if (isset($data['unblocked']) && is_array($data['unblocked'])) {
                    return $data['unblocked'];
                }
            }
        }
        return [];
    }

    /**
     * Save the unblocked IP list to JSON state file
     */
    private function saveUnblockedIPs(array $unblocked)
    {
        $unblocked = array_values(array_unique($unblocked));
        sort($unblocked);
        $data = [
            'unblocked' => $unblocked,
            'updated_at' => date('Y-m-d H:i:s')
        ];

        $dir = dirname($this->stateFile);
        if (!is_dir($dir)) {
            @mkdir($dir, 0755, true);
        }

        $written = @file_put_contents($this->stateFile, json_encode($data, JSON_PRETTY_PRINT));
        if ($written === false) {
            @chmod($this->stateFile, 0666);
            @file_put_contents($this->stateFile, json_encode($data, JSON_PRETTY_PRINT));
        }
    }

    /**
     * Parse system Dnsmasq hosts, static maps, and DHCP leases
     */
    private function getHostnamesMap()
    {
        $map = [];

        try {
            $config = Config::getInstance()->object();
            if (isset($config->dnsmasq) && isset($config->dnsmasq->hosts)) {
                foreach ($config->dnsmasq->hosts as $host) {
                    $ip = (string)$host->ip;
                    $hostname = (string)$host->host;
                    if (!empty($ip) && !empty($hostname)) {
                        $map[$ip] = $hostname;
                    }
                }
            }
            if (isset($config->dhcpd)) {
                foreach ($config->dhcpd->children() as $if => $dhcp) {
                    if (isset($dhcp->staticmap)) {
                        foreach ($dhcp->staticmap as $static) {
                            $ip = (string)$static->ipaddr;
                            $hostname = (string)$static->hostname;
                            if (!empty($ip) && !empty($hostname) && !isset($map[$ip])) {
                                $map[$ip] = $hostname;
                            }
                        }
                    }
                }
            }
        } catch (\Exception $e) {
            // Ignore config read error
        }

        $hostFiles = [
            '/var/etc/dnsmasq-hosts',
            '/etc/hosts'
        ];

        foreach ($hostFiles as $hf) {
            if (file_exists($hf)) {
                $lines = @file($hf, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
                if (is_array($lines)) {
                    foreach ($lines as $line) {
                        $line = trim($line);
                        if (empty($line) || $line[0] === '#') {
                            continue;
                        }
                        $parts = preg_split('/\s+/', $line);
                        if (count($parts) >= 2 && filter_var($parts[0], FILTER_VALIDATE_IP)) {
                            $ip = $parts[0];
                            $hostname = $parts[1];
                            if (!isset($map[$ip])) {
                                $map[$ip] = $hostname;
                            }
                        }
                    }
                }
            }
        }

        $leaseFiles = [
            '/var/dhcpd/var/db/dhcpd.leases',
            '/var/db/dnsmasq.leases',
            '/var/db/kea/kea-dhcp4.leases'
        ];

        foreach ($leaseFiles as $lf) {
            if (file_exists($lf)) {
                $lines = @file($lf, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
                if (is_array($lines)) {
                    foreach ($lines as $line) {
                        if (preg_match('/lease\s+([0-9\.]+)\s*\{[^}]*client-hostname\s+"([^"]+)";/s', $line, $m)) {
                            if (!isset($map[$m[1]])) {
                                $map[$m[1]] = $m[2];
                            }
                        } elseif (preg_match('/^[0-9]+\s+[a-fA-F0-9:]+\s+([0-9\.]+)\s+([^\s]+)/', $line, $m)) {
                            if ($m[2] !== '*' && !isset($map[$m[1]])) {
                                $map[$m[1]] = $m[2];
                            }
                        }
                    }
                }
            }
        }

        return $map;
    }

    /**
     * GET api/gamecontrol/service/getConfig
     */
    public function getConfigAction()
    {
        $config = $this->getConfig();
        return [
            'status' => 'ok',
            'config' => $config
        ];
    }

    /**
     * POST api/gamecontrol/service/saveConfig
     */
    public function saveConfigAction()
    {
        $postData = [];
        $rawJson = $this->request->getJsonRawBody(true);
        if (is_array($rawJson)) {
            $postData = $rawJson;
        } else {
            $postData = $this->request->getPost();
        }

        $currentConfig = $this->getConfig();
        $fields = ['adguard_host', 'adguard_port', 'adguard_user', 'adguard_pass', 'blocklist_url', 'ip_start', 'ip_end'];

        foreach ($fields as $field) {
            if (isset($postData[$field])) {
                $currentConfig[$field] = trim($postData[$field]);
            }
        }

        $saved = $this->saveConfig($currentConfig);

        // Disparar sincronización backend con la nueva configuración
        $backend = new Backend();
        $response = trim($backend->configdRun('gamecontrol reload'));

        return [
            'status' => 'ok',
            'message' => 'Configuración guardada y sincronización ejecutada exitosamente.',
            'config' => $saved,
            'backend_response' => $response
        ];
    }

    /**
     * GET api/gamecontrol/service/getHosts
     */
    public function getHostsAction()
    {
        $cfg = $this->getConfig();
        $unblocked = $this->getUnblockedIPs();
        $hostnames = $this->getHostnamesMap();
        $ipList = $this->getIPList($cfg['ip_start'], $cfg['ip_end']);

        $hosts = [];
        $counter = 1;

        foreach ($ipList as $ip) {
            $lastOctet = explode('.', $ip);
            $lastNum = end($lastOctet);
            $defaultHost = "Lab2-{$lastNum}";
            $hostname = isset($hostnames[$ip]) ? $hostnames[$ip] : $defaultHost;
            $isUnblocked = in_array($ip, $unblocked, true);

            $hosts[] = [
                'ip' => $ip,
                'hostname' => $hostname,
                'status' => $isUnblocked ? 0 : 1,
                'unblocked' => $isUnblocked
            ];
            $counter++;
        }

        return [
            'status' => 'ok',
            'total' => count($hosts),
            'unblocked_count' => count($unblocked),
            'blocked_count' => count($hosts) - count($unblocked),
            'ip_start' => $cfg['ip_start'],
            'ip_end' => $cfg['ip_end'],
            'hosts' => $hosts
        ];
    }

    /**
     * POST api/gamecontrol/service/toggleHost
     */
    public function toggleHostAction($ip = null, $status = null)
    {
        if ($this->request->hasPost('ip')) {
            $ip = $this->request->getPost('ip');
        }
        if ($this->request->hasPost('status')) {
            $status = $this->request->getPost('status');
        }

        $rawJson = $this->request->getJsonRawBody(true);
        if (is_array($rawJson)) {
            if (isset($rawJson['ip'])) {
                $ip = $rawJson['ip'];
            }
            if (isset($rawJson['status'])) {
                $status = $rawJson['status'];
            }
        }

        if ($this->request->hasQuery('ip')) {
            $ip = $this->request->getQuery('ip');
        }
        if ($this->request->hasQuery('status')) {
            $status = $this->request->getQuery('status');
        }

        if (empty($ip) || !filter_var($ip, FILTER_VALIDATE_IP)) {
            return ['status' => 'error', 'message' => 'IP inválida'];
        }

        $unblocked = $this->getUnblockedIPs();
        $targetStatus = (int)$status;

        if ($targetStatus === 0) {
            if (!in_array($ip, $unblocked, true)) {
                $unblocked[] = $ip;
            }
        } else {
            $unblocked = array_values(array_diff($unblocked, [$ip]));
        }

        $this->saveUnblockedIPs($unblocked);

        $backend = new Backend();
        $response = trim($backend->configdRun('gamecontrol reload'));

        return [
            'status' => 'ok',
            'message' => "Estado de {$ip} actualizado a " . ($targetStatus === 0 ? 'Habilitado' : 'Bloqueado'),
            'ip' => $ip,
            'new_status' => $targetStatus,
            'unblocked' => $unblocked,
            'backend_response' => $response
        ];
    }

    /**
     * POST api/gamecontrol/service/setAll
     */
    public function setAllAction()
    {
        $cfg = $this->getConfig();
        $status = null;
        $action = null;

        if ($this->request->hasPost('status')) {
            $status = $this->request->getPost('status');
        }
        if ($this->request->hasPost('action')) {
            $action = $this->request->getPost('action');
        }

        $rawJson = $this->request->getJsonRawBody(true);
        if (is_array($rawJson)) {
            if (isset($rawJson['status'])) {
                $status = $rawJson['status'];
            }
            if (isset($rawJson['action'])) {
                $action = $rawJson['action'];
            }
        }

        if ($action === 'unblock_all' || (string)$status === '0') {
            $unblocked = $this->getIPList($cfg['ip_start'], $cfg['ip_end']);
        } else {
            $unblocked = [];
        }

        $this->saveUnblockedIPs($unblocked);

        $backend = new Backend();
        $response = trim($backend->configdRun('gamecontrol reload'));

        return [
            'status' => 'ok',
            'message' => 'Acción masiva ejecutada correctamente.',
            'unblocked_count' => count($unblocked),
            'backend_response' => $response
        ];
    }

    /**
     * GET api/gamecontrol/service/getLogs
     */
    public function getLogsAction()
    {
        $logs = [];

        if (file_exists($this->logFile)) {
            $file = file($this->logFile, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
            if (is_array($file)) {
                $logs = array_slice($file, -40);
            }
        } else {
            $logs[] = "El archivo de log {$this->logFile} aún no se ha generado.";
        }

        $unblocked = $this->getUnblockedIPs();

        return [
            'status' => 'ok',
            'unblocked' => $unblocked,
            'logs' => array_reverse($logs)
        ];
    }
}
