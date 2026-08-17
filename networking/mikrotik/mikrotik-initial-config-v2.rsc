# ==================================================================
# Segurança
# Proteção SSH/Winbox com blacklist automática
# DNS restrito apenas às LANs
# Anti-spoofing completo (RFC1918 + localhost + multicast)
# Proteção contra port scanning
# Serviços acessíveis apenas pelas LANs
# ICMP rate-limited
# VPN desabilitada por padrão (habilitar após configurar usuários)

# ================================================================
# Performance
# Bridges com protocol-mode=none (remove STP desnecessário)
# WiFi otimizado (canais fixos, larguras adequadas)
# LTE usando DHCP client (correto)
# Script de monitoramento reduzido para 3 minutos
# Logs filtrados (apenas importantes)
# Cache DNS aumentado para 4MB
# ===============================================================
# Configuração
# Interface lists para gerenciamento simplificado
# Failover nativo do RouterOS (sem scripts redundantes)
# Remoção de backup automático
# Estrutura modular e fácil manutenção

# ================================================================
# PRÓXIMOS PASSOS RECOMENDADOS
#	CRÍTICO: Mudar senha WiFi para algo forte (16+ caracteres)
#	Atualizar RouterOS para versão estável mais recente
#	Testar failover: Desconectar WAN e verificar se 4G assume
#	Monitorar CPU: /system resource print - deve ficar < 60%
#	Se usar VPN: Adicionar usuários antes de habilitar servidor L2TP
#	Considerar QoS: Se precisar priorizar tráfego (VoIP, jogos)
#	Performance esperada com configuração otimizada:

# Throughput: 100-120 Mbps
# CPU idle: 30-50%
# CPU com carga: 60-80%
# Latência: < 5ms (LAN), < 30ms (WAN)


# =============================================
# CONFIGURAÇÃO OTIMIZADA MIKROTIK RB952Ui-5ac2nD
# Dual WAN com Segurança Reforçada
# =============================================

# =============================================
# LIMPEZA INICIAL
# =============================================

/ip firewall filter remove [find]
/ip firewall nat remove [find]
/interface bridge remove [find]

# =============================================
# CONFIGURAÇÃO DE INTERFACES
# =============================================

/interface ethernet
set [find default-name=ether1] name=wan
set [find default-name=ether2] name=lan1p2
set [find default-name=ether3] name=lan1p3
set [find default-name=ether4] name=lan2p4
set [find default-name=ether5] name=lan2p5

# =============================================
# BRIDGES COM PROTOCOL-MODE OTIMIZADO
# =============================================
/interface bridge
add name=blan1 protocol-mode=none comment="LAN1 - Rede Principal"
add name=blan2 protocol-mode=none comment="LAN2 - Rede Isolada + VPN"

/interface bridge port
add bridge=blan1 interface=lan1p2
add bridge=blan1 interface=lan1p3
add bridge=blan2 interface=lan2p4
add bridge=blan2 interface=lan2p5

# =============================================
# WIRELESS - OTIMIZADO PARA PERFORMANCE
# =============================================

/interface wireless security-profiles
add name=wlan-security authentication-types=wpa2-psk mode=dynamic-keys \
    wpa2-pre-shared-key="MUDE_ESTA_SENHA_FORTE_16PLUS_CHARS!"

/interface wireless
# 2.4GHz - Otimizado
set wlan1 disabled=no mode=ap-bridge ssid=MikroNet band=2ghz-b/g/n \
    security-profile=wlan-security frequency=2437 channel-width=20mhz \
    distance=indoors wireless-protocol=802.11 country=brazil

# 5GHz - Otimizado
set wlan2 disabled=no mode=ap-bridge ssid=MikroNet-5G band=5ghz-a/n/ac \
    security-profile=wlan-security frequency=5180 channel-width=20/40mhz-XX \
    distance=indoors wireless-protocol=802.11 country=brazil

/interface bridge port
add bridge=blan1 interface=wlan1
add bridge=blan1 interface=wlan2

# =============================================
# LTE - DHCP CLIENT (NÃO ESTÁTICO!)
# =============================================
/interface lte
set [find] apn=ttt disabled=no mode=4g allow-roaming=no

/ip dhcp-client
add interface=lte1 disabled=no use-peer-dns=no use-peer-ntp=no \
    add-default-route=no comment="4G WAN"

# =============================================
# ENDEREÇAMENTO IP
# =============================================
/ip address
add address=192.168.1.1/24 interface=blan1 network=192.168.1.0
add address=192.168.2.1/24 interface=blan2 network=192.168.2.0

# =============================================
# DHCP SERVER
# =============================================
/ip pool
add name=dhcp-blan1 ranges=192.168.1.100-192.168.1.200
add name=dhcp-blan2 ranges=192.168.2.100-192.168.2.200
add name=vpn-pool ranges=192.168.2.201-192.168.2.220

/ip dhcp-server
add address-pool=dhcp-blan1 interface=blan1 name=dhcp1 disabled=no
add address-pool=dhcp-blan2 interface=blan2 name=dhcp2 disabled=no

/ip dhcp-server network
add address=192.168.1.0/24 dns-server=1.1.1.1,1.1.1.2 gateway=192.168.1.1
add address=192.168.2.0/24 dns-server=1.1.1.1,1.1.1.2 gateway=192.168.2.1

# =============================================
# VPN L2TP - SOMENTE SE NECESSÁRIO
# =============================================
# AVISO: Configure usuários antes de habilitar!
# Exemplo: /ppp secret add name=user1 password=SenhaForte123! service=l2tp

/ppp profile
add name=vpn-profile local-address=192.168.2.1 remote-address=vpn-pool \
    use-encryption=required use-mpls=no use-compression=no

/interface l2tp-server server
set enabled=no authentication=mschap2 default-profile=vpn-profile \
    max-mru=1460 max-mtu=1460

/ip ipsec proposal
set [find default=yes] auth-algorithms=sha256 enc-algorithms=aes-256-cbc \
    lifetime=8h pfs-group=modp2048

# =============================================
# DNS - SEGURO E OTIMIZADO
# =============================================
/ip dns
set servers=1.1.1.1,1.1.1.2 allow-remote-requests=yes cache-size=4096KiB

/ip firewall filter
add chain=input protocol=udp dst-port=53 in-interface-list=!LAN action=drop \
    comment="Bloquear DNS externo"

# =============================================
# INTERFACE LISTS - FACILITA GERENCIAMENTO
# =============================================
/interface list
add name=WAN comment="WANs"
add name=LAN comment="LANs"

/interface list member
add list=WAN interface=wan
add list=WAN interface=lte1
add list=LAN interface=blan1
add list=LAN interface=blan2

# =============================================
# DUAL WAN - FAILOVER AUTOMÁTICO NATIVO
# =============================================
/ip route
add dst-address=0.0.0.0/0 gateway=wan distance=1 check-gateway=ping \
    comment="Primary WAN"
add dst-address=0.0.0.0/0 gateway=lte1 distance=2 check-gateway=ping \
    comment="4G Backup"

# =============================================
# FIREWALL - SEGURANÇA REFORÇADA
# =============================================

## INPUT CHAIN - PROTEÇÃO DO ROUTER
/ip firewall filter

# Aceitar estabelecidas/relacionadas
add chain=input connection-state=established,related action=accept \
    comment="Aceitar estabelecidas"

# Drop inválidas
add chain=input connection-state=invalid action=drop \
    comment="Drop conexões inválidas"

# ICMP limitado
add chain=input protocol=icmp icmp-options=8:0 limit=5,5:packet \
    action=accept comment="ICMP Rate Limited"
add chain=input protocol=icmp action=drop

# Aceitar da LAN
add chain=input in-interface-list=LAN action=accept \
    comment="Aceitar tudo da LAN"

# Proteção SSH/Winbox
add chain=input protocol=tcp dst-port=22,2222,8291 \
    connection-state=new src-address-list=ssh_blacklist action=drop \
    comment="Bloquear IPs em blacklist"

add chain=input protocol=tcp dst-port=22,2222,8291 \
    connection-state=new in-interface-list=WAN action=add-src-to-address-list \
    address-list=ssh_stage1 address-list-timeout=1m

add chain=input protocol=tcp dst-port=22,2222,8291 \
    connection-state=new src-address-list=ssh_stage1 action=add-src-to-address-list \
    address-list=ssh_blacklist address-list-timeout=1d

add chain=input protocol=tcp dst-port=22,2222,8291 \
    src-address-list=ssh_blacklist action=drop

# Drop tudo da WAN
add chain=input in-interface-list=WAN action=drop \
    comment="Drop tudo da WAN"

## FORWARD CHAIN
# Aceitar estabelecidas/relacionadas
add chain=forward connection-state=established,related action=accept \
    comment="Aceitar estabelecidas forward"

# Drop inválidas
add chain=forward connection-state=invalid action=drop \
    comment="Drop inválidas forward"

# Anti-spoofing - RFC1918 e outros
add chain=forward in-interface-list=WAN src-address=192.168.0.0/16 \
    action=drop comment="Anti-spoofing 192.168"
add chain=forward in-interface-list=WAN src-address=10.0.0.0/8 \
    action=drop comment="Anti-spoofing 10.x"
add chain=forward in-interface-list=WAN src-address=172.16.0.0/12 \
    action=drop comment="Anti-spoofing 172.16-31"
add chain=forward in-interface-list=WAN src-address=127.0.0.0/8 \
    action=drop comment="Anti-spoofing localhost"
add chain=forward in-interface-list=WAN src-address=169.254.0.0/16 \
    action=drop comment="Anti-spoofing link-local"
add chain=forward in-interface-list=WAN src-address=224.0.0.0/4 \
    action=drop comment="Drop multicast da WAN"

# Proteção contra port scanning (GERAL)
add chain=forward protocol=tcp tcp-flags=fin,!syn,!rst,!psh,!ack,!urg \
    action=drop comment="Drop FIN scan"
add chain=forward protocol=tcp tcp-flags=!fin,!syn,!rst,!psh,!ack,!urg \
    action=drop comment="Drop NULL scan"
add chain=forward protocol=tcp tcp-flags=fin,syn \
    action=drop comment="Drop FIN+SYN"
add chain=forward protocol=tcp tcp-flags=syn,rst \
    action=drop comment="Drop SYN+RST"
	
# Proteção contra port scanning (APENAS WAN)
#add chain=forward in-interface-list=WAN protocol=tcp \
#    tcp-flags=fin,!syn,!rst,!psh,!ack,!urg action=drop \
#    comment="Drop FIN scan da WAN"
#add chain=forward in-interface-list=WAN protocol=tcp \
#    tcp-flags=!fin,!syn,!rst,!psh,!ack,!urg action=drop \
#    comment="Drop NULL scan da WAN"
#add chain=forward in-interface-list=WAN protocol=tcp \
#    tcp-flags=fin,syn action=drop comment="Drop FIN+SYN da WAN"
#add chain=forward in-interface-list=WAN protocol=tcp \
#    tcp-flags=syn,rst action=drop comment="Drop SYN+RST da WAN"

# Controle entre redes
add chain=forward in-interface=blan1 out-interface=blan2 action=drop \
    comment="LAN1 → LAN2 BLOQUEADO"
#add chain=forward in-interface=blan1 out-interface=blan2 action=accept \
#    comment="LAN1 → LAN2 OK"
add chain=forward in-interface=blan2 out-interface=blan1 action=drop \
    comment="LAN2 → LAN1 BLOQUEADO"

# Tráfego interno
add chain=forward in-interface=blan1 out-interface=blan1 action=accept \
    comment="LAN1 interno"
add chain=forward in-interface=blan2 out-interface=blan2 action=accept \
    comment="LAN2 interno"

# Acesso à internet
add chain=forward in-interface-list=LAN out-interface-list=WAN action=accept \
    comment="LAN → Internet"

# Drop resto
add chain=forward action=drop comment="Drop tudo não especificado"

# =============================================
# NAT - MASQUERADE
# =============================================
/ip firewall nat
add chain=srcnat out-interface-list=WAN action=masquerade \
    comment="NAT para todas WANs"

# =============================================
# SERVIÇOS - HARDENING
# =============================================
/ip service
set telnet disabled=yes
set ftp disabled=yes
set www disabled=no port=8080 address=192.168.1.0/24,192.168.2.0/24
set ssh disabled=no port=2222 address=192.168.1.0/24,192.168.2.0/24
set winbox disabled=no port=8291 address=192.168.1.0/24,192.168.2.0/24
set api disabled=yes
set api-ssl disabled=yes

# =============================================
# PROTEÇÕES DO SISTEMA
# =============================================
# not working on this model
#/ip firewall connection tracking
#set tcp-syncookies=yes

/ip settings 
set max-neighbor-entries=2048 tcp-syncookie=yes

# =============================================
# LOGS OTIMIZADOS
# =============================================
/system logging
add topics=critical action=memory
add topics=error action=memory
add topics=warning action=memory
add topics=firewall,info prefix="FW: " action=memory
add topics=system,info action=memory

# =============================================
# MONITORAMENTO LEVE (OPCIONAL)
# =============================================
/system script
add name=wan-status-check source={
    :local wanCheck [/ping 1.1.1.1 count=2 interface=wan];
    :local lteCheck [/ping 1.1.1.1 count=2 interface=lte1];
    
    :if ($wanCheck = 0) do={
        :log warning "WAN principal offline - usando 4G";
    } else={
        :if ($lteCheck > 0) do={
            :log info "WAN OK - 4G standby";
        }
    }
}

# Executar a cada 3 minutos (não 30s!)
/system scheduler
add name=monitor-wan interval=3m on-event=wan-status-check \
    comment="Monitoramento WANs"

# =============================================
# BACKUP MANUAL
# =============================================
# Execute manualmente quando necessário:
# /system backup save name=backup-$(date)
# /export file=config-backup

# =============================================
# NOTES DE CONFIGURAÇÃO
# =============================================
:log info "=========================================="
:log info "CONFIGURAÇÃO OTIMIZADA APLICADA"
:log info "=========================================="
:log info "IMPORTANTE - AÇÕES NECESSÁRIAS:"
:log info "1. MUDAR senha WiFi em /interface wireless security-profiles"
:log info "2. Se usar VPN: adicionar usuários em /ppp secret"
:log info "3. Se usar VPN: habilitar em /interface l2tp-server server"
:log info "4. Testar failover: desconectar WAN e verificar 4G"
:log info "5. Monitorar CPU: /system resource print"
:log info "=========================================="
:log info "Redes configuradas:"
:log info "- LAN1 (blan1): 192.168.1.0/24"
:log info "- LAN2 (blan2): 192.168.2.0/24"
:log info "- Acesso web: http://192.168.1.1:8080"
:log info "- SSH: porta 2222 (somente LANs)"
:log info "=========================================="