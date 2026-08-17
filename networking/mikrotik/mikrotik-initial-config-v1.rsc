# =============================================
# CONFIGURAÇÃO COMPLETA MIKROTIK - DUAL WAN
# =============================================

# =============================================
# CONFIGURAÇÃO INICIAL DE INTERFACES
# =============================================

/interface ethernet
set [find default-name=ether1] name=wan
set [find default-name=ether2] name=lan1p2
set [find default-name=ether3] name=lan1p3
set [find default-name=ether4] name=lan2p4
set [find default-name=ether5] name=lan2p5

# =============================================
# CONFIGURAÇÃO DAS BRIDGES
# =============================================

/interface bridge
add name=blan1
add name=blan2

/interface bridge port
add bridge=blan1 interface=lan1p2
add bridge=blan1 interface=lan1p3
add bridge=blan2 interface=lan2p4
add bridge=blan2 interface=lan2p5

# =============================================
# CONFIGURAÇÃO WIRELESS PARA LAN1
# =============================================

/interface wireless security-profiles
add name=wlan-security authentication-types=wpa2-psk mode=dynamic-keys \
    wpa2-pre-shared-key=YourSecurePassword123

/interface wireless
set wlan1 disabled=no mode=ap-bridge ssid=MikroNet band=2ghz-b/g/n \
    security-profile=wlan-security frequency=auto
set wlan2 disabled=no mode=ap-bridge ssid=MikroNet band=5ghz-a/n/ac \
    security-profile=wlan-security frequency=auto

/interface bridge port
add bridge=blan1 interface=wlan1
add bridge=blan1 interface=wlan2

# =============================================
# CONFIGURAÇÃO DO MODEM 4G USB
# =============================================

/interface lte
set [find] apn=internet disabled=no mode=4g allow-roaming=no

# =============================================
# CONFIGURAÇÃO DE ENDEREÇAMENTO IP
# =============================================

/ip address remove [find address=192.168.88.1/24]

/ip address
add address=192.168.1.1/24 interface=blan1 network=192.168.1.0
add address=192.168.2.1/24 interface=blan2 network=192.168.2.0
add address=192.168.100.1/24 interface=lte1

# =============================================
# CONFIGURAÇÃO DHCP
# =============================================

/ip pool
add name=dhcp-blan1 ranges=192.168.1.100-192.168.1.200
add name=dhcp-blan2 ranges=192.168.2.100-192.168.2.200
add name=vpn-pool ranges=192.168.2.201-192.168.2.250

/ip dhcp-server
add address-pool=dhcp-blan1 disabled=no interface=blan1 name=dhcp1
add address-pool=dhcp-blan2 disabled=no interface=blan2 name=dhcp2

/ip dhcp-server network
add address=192.168.1.0/24 dns-server=8.8.8.8,1.1.1.1 gateway=192.168.1.1
add address=192.168.2.0/24 dns-server=8.8.8.8,1.1.1.1 gateway=192.168.2.1

# =============================================
# CONFIGURAÇÃO VPN PARA LAN2
# =============================================

/ppp profile
add name=vpn-profile local-address=192.168.2.1 remote-address=vpn-pool \
    use-encryption=yes

/interface l2tp-server server
set enabled=yes default-profile=vpn-profile max-mru=1460 max-mtu=1460

/ip ipsec proposal
set [ find default=yes ] auth-algorithms=sha256 enc-algorithms=aes-256-cbc

# =============================================
# CONFIGURAÇÃO DNS
# =============================================

/ip dns
set servers=8.8.8.8,1.1.1.1
set allow-remote-requests=yes

# =============================================
# CONFIGURAÇÃO DE ROTEAMENTO DUAL WAN
# =============================================

/ip route
add dst-address=0.0.0.0/0 gateway=wan distance=1 check-gateway=ping comment="Primary WAN"
add dst-address=0.0.0.0/0 gateway=lte1 distance=2 check-gateway=ping comment="4G Backup"
add dst-address=192.168.0.0/22 gateway=blan1 comment="Internal route summary"

# =============================================
# CONFIGURAÇÃO DE FIREWALL COMPLETA
# =============================================

/ip firewall filter

# --- REGRAS BÁSICAS ---
add chain=input connection-state=established,related action=accept comment="Accept established"
add chain=forward connection-state=established,related action=accept comment="Accept established forward"
add chain=input connection-state=invalid action=drop comment="Drop invalid"
add chain=forward connection-state=invalid action=drop comment="Drop invalid forward"
add chain=input in-interface=wan action=drop comment="Block WAN input"
add chain=input in-interface=lte1 action=drop comment="Block LTE input"
add chain=input protocol=icmp action=accept comment="Allow ICMP"
add chain=forward protocol=icmp action=accept comment="Allow ICMP forward"

# --- CONTROLE ENTRE REDES INTERNAS ---
add chain=forward in-interface=blan1 out-interface=blan2 action=accept comment="LAN1 to LAN2 allowed"
add chain=forward in-interface=blan2 out-interface=blan1 action=drop comment="LAN2 to LAN1 blocked"

# --- TRÁFEGO INTERNO ---
add chain=forward in-interface=blan1 out-interface=blan1 action=accept comment="LAN1 internal"
add chain=forward in-interface=blan2 out-interface=blan2 action=accept comment="LAN2 internal"

# --- ACESSO À INTERNET ---
add chain=forward in-interface=blan1 out-interface=wan action=accept comment="LAN1 to WAN"
add chain=forward in-interface=blan2 out-interface=wan action=accept comment="LAN2 to WAN"
add chain=forward in-interface=blan1 out-interface=lte1 action=accept comment="LAN1 to LTE"
add chain=forward in-interface=blan2 out-interface=lte1 action=accept comment="LAN2 to LTE"

# --- BLOQUEIO DO MODEM 4G ---
add chain=forward dst-address=192.168.1.192 action=drop comment="Block access to 4G modem"

# --- ANTI-SPOOFING ---
add chain=forward in-interface=wan src-address=192.168.0.0/16 action=drop comment="Block spoofing from WAN"
add chain=forward in-interface=lte1 src-address=192.168.0.0/16 action=drop comment="Block spoofing from LTE"
add chain=forward in-interface=wan src-address=10.0.0.0/8 action=drop comment="Block RFC1918 10.x"
add chain=forward in-interface=wan src-address=172.16.0.0/12 action=drop comment="Block RFC1918 172.16-31"

# =============================================
# CONFIGURAÇÃO NAT PARA AMBAS AS CONEXÕES
# =============================================

/ip firewall nat
add chain=srcnat out-interface=wan action=masquerade comment="NAT for WAN"
add chain=srcnat out-interface=lte1 action=masquerade comment="NAT for LTE"

# =============================================
# CONFIGURAÇÃO DE FAILOVER AUTOMÁTICO
# =============================================

/system script
add name=check-wan-connectivity source="\
    :local wanStatus [/ping 8.8.8.8 count=3 interface=wan];\
    :local lteStatus [/ping 8.8.8.8 count=3 interface=lte1];\
    :if (\$wanStatus = 0) do={\
        /ip route set [find comment=\"Primary WAN\"] disabled=yes;\
        :log info \"WAN failed - switching to 4G\";\
    } else={\
        /ip route set [find comment=\"Primary WAN\"] disabled=no;\
        :if (\$lteStatus > 0) do={\
            :log info \"WAN restored - 4G available as backup\";\
        };\
    }"

/system scheduler
add name=wan-failover-check interval=30s on-event=check-wan-connectivity \
    comment="Check WAN connectivity every 30s"

# =============================================
# CONFIGURAÇÃO DE MONITORAMENTO
# =============================================

/system script
add name=monitor-connections source="\
    :local wanPing [/ping 8.8.8.8 count=1 interface=wan];\
    :local ltePing [/ping 8.8.8.8 count=1 interface=lte1];\
    :local lteSignal [/interface lte monitor [find] once value-name=rssi];\
    :log info (\"Monitoring - WAN: \". \$wanPing . \" packets, LTE: \". \$ltePing . \" packets, LTE Signal: \". \$lteSignal);"

/system scheduler
add name=connection-monitor interval=5m on-event=monitor-connections \
    comment="Monitor connections every 5 minutes"

# =============================================
# CONFIGURAÇÕES DE SEGURANÇA
# =============================================

/ip service
set telnet disabled=yes
set ftp disabled=yes
set www port=8080
set ssh port=2222
set api disabled=yes
set api-ssl disabled=yes

/ip firewall connection tracking
set tcp-syncookie=yes

# =============================================
# LOGS E TROUBLESHOOTING
# =============================================

/system logging
add action=memory topics=firewall,!debug
add action=memory topics=lte,!debug
add action=echo topics=script

/system script
add name=status-report source="\
    /interface wireless print;\
    /interface lte monitor [find];\
    /ip route print;\
    /ip firewall filter print counters;"

# =============================================
# FINALIZAÇÃO E VERIFICAÇÃO
# =============================================

:delay 5s;

:log info "=== VERIFICAÇÃO FINAL DA CONFIGURAÇÃO ==="

# Verificar interfaces
:log info "Interfaces bridge:"
/interface bridge port print

# Verificar wireless
:log info "Status wireless:"
/interface wireless print

# Verificar LTE
:log info "Status LTE:"
/interface lte monitor [find]

# Verificar rotas
:log info "Tabela de rotas:"
/ip route print

# Verificar firewall
:log info "Regras de firewall:"
/ip firewall filter print counters

/system backup save name=complete-dual-wan-config

:log info "=========================================="
:log info "CONFIGURAÇÃO COMPLETA APLICADA COM SUCESSO"
:log info "=========================================="
:log info "LAN1 (blan1): Portas lan1p2, lan1p3 + WiFi MikroNet"
:log info "     Rede: 192.168.1.0/24, Gateway: 192.168.1.1"
:log info "LAN2 (blan2): Portas lan2p4, lan2p5 + VPN"
:log info "     Rede: 192.168.2.0/24, Gateway: 192.168.2.1"
:log info "Dual WAN: WAN principal + 4G backup com failover"
:log info "Segurança: Acesso LAN1→LAN2 permitido, LAN2→LAN1 bloqueado"
:log info "Modem 4G protegido contra acesso interno"
:log info "=========================================="