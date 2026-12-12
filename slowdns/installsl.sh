#!/bin/bash
clear
echo "Memasang SlowDNS (Updated Multi-Record)..."
sed -i 's/#DNSStubListener=yes/DNSStubListener=no/g' /etc/systemd/resolved.conf
systemctl restart systemd-resolved 2>/dev/null
mkdir -p /etc/slowdns
cp -f "$(dirname "$0")/dnstt-server-linux-amd64" /usr/local/bin/dnstt-server 2>/dev/null || curl -L -o /usr/local/bin/dnstt-server https://raw.githubusercontent.com/mellyapriliyanti/vip/main/slowdns/dnstt-server-linux-amd64
chmod +x /usr/local/bin/dnstt-server
/usr/local/bin/dnstt-server -gen-key -privkey-file /etc/slowdns/server.key -pubkey-file /etc/slowdns/server.pub
read -rp "Masukkan Nameserver (NS) SlowDNS (contoh: ns.domain.com): " NS_DOMAIN
cat << SVC > /etc/systemd/system/server-sldns.service
[Unit]
Description=SlowDNS Server
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/dnstt-server -udp :5300 -privkey-file /etc/slowdns/server.key ${NS_DOMAIN} 127.0.0.1:22
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
SVC
iptables -I INPUT -p udp --dport 53 -j ACCEPT
iptables -I INPUT -p udp --dport 5300 -j ACCEPT
iptables -t nat -I PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300
ufw allow 53/udp 2>/dev/null
ufw allow 5300/udp 2>/dev/null
systemctl daemon-reload
systemctl enable server-sldns
systemctl restart server-sldns
echo "Nameserver (NS) : $NS_DOMAIN"
echo "Public Key      : $(cat /etc/slowdns/server.pub)"
