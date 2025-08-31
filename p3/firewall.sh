#!/bin/sh

IPTABLES=$(which iptables)
IPTABLES6=$(which ip6tables)

MI_33="10.11.48.142"
MI_34="10.11.50.142"
MI_LINK6="fe80::250:56ff:fe97:f67b"
MI_6TO4="2002:a0b:308e::1"
MI_TUN1="172.160.0.1"
COMPI_33="10.11.48.148"
COMPI_34="10.11.50.148"
COMPI_LINK6="fe80::250:56ff:fe97:f43a"
COMPI_6TO4="2002:a0b:3094::1"
COMPI_TUN1="172.160.0.2"

REPO_1="151.101.194.132,151.101.2.132,151.101.130.132,151.101.66.132"

DNS_1="10.8.12.49"
DNS_2="10.8.12.50"
DNS_3="10.8.12.47"

VPN="10.30.8.0/21"
EDUROAM="10.20.32.0/21"

TIMER="240"

################################################################################
echo "CLEAN_RULES"

$IPTABLES -F
$IPTABLES -X
$IPTABLES -Z

$IPTABLES6 -F
$IPTABLES6 -X
$IPTABLES6 -Z

################################################################################
echo "STATE"

$IPTABLES -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
$IPTABLES -A OUTPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

$IPTABLES6 -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
$IPTABLES6 -A OUTPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

################################################################################
echo "LOCALHOST"

$IPTABLES -A INPUT -i lo -j ACCEPT
$IPTABLES -A OUTPUT -o lo -j ACCEPT
$IPTABLES6 -A INPUT -i lo -j ACCEPT
$IPTABLES6 -A OUTPUT -o lo -j ACCEPT

################################################################################
echo "SSH"

$IPTABLES -A INPUT -s $COMPI_33 -d $MI_33 -p tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
$IPTABLES -A OUTPUT -s $MI_33 -d $COMPI_33 -p tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT

$IPTABLES -A INPUT -s $COMPI_34 -d $MI_34 -p tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
$IPTABLES -A OUTPUT -s $MI_34 -d $COMPI_34 -p tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT

$IPTABLES6 -A INPUT -s $COMPI_6TO4 -d $MI_6TO4 -p tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
$IPTABLES6 -A OUTPUT -s $MI_6TO4 -d $COMPI_6TO4 -p tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT

################################################################################
echo "NTPSEC"

$IPTABLES -A INPUT -s $COMPI_34 -d $MI_34 -p udp --dport 123 -m conntrack --ctstate NEW -j ACCEPT

################################################################################
echo "ICMP"

$IPTABLES -A INPUT -s $COMPI_33 -d $MI_33 -p icmp -m conntrack --ctstate NEW -j ACCEPT
$IPTABLES -A OUTPUT -s $MI_33 -d $COMPI_33 -p icmp -m conntrack --ctstate NEW -j ACCEPT

$IPTABLES -A INPUT -s $COMPI_34 -d $MI_34 -p icmp -m conntrack --ctstate NEW -j ACCEPT
$IPTABLES -A OUTPUT -s $MI_34 -d $COMPI_34 -p icmp -m conntrack --ctstate NEW -j ACCEPT

################################################################################
echo "ICMP_IPV6"

$IPTABLES -A INPUT -i ens33 -p ipv6 -m conntrack --ctstate NEW -j ACCEPT
$IPTABLES -A OUTPUT -o ens33 -p ipv6 -m conntrack --ctstate NEW -j ACCEPT

$IPTABLES6 -A INPUT -s $COMPI_6TO4 -d $MI_6TO4 -p ipv6-icmp -m conn NEW -j ACCEPT
$IPTABLES6 -A OUTPUT -s $MI_6TO4 -d $COMPI_6TO4 -p ipv6-icmp -m conntrack --ctstate NEW -j ACCEPT

$IPTABLES6 -A INPUT -s $COMPI_LINK6 -d $MI_LINK6 -i ens33 -p ipv6-icmp -m conntrack --ctstate NEW -j ACCEPT
$IPTABLES6 -A OUTPUT -s $MI_LINK6 -d $COMPI_LINK6 -o ens33 -p ipv6-icmp -m conntrack --ctstate NEW -j ACCEPT

$IPTABLES6 -A INPUT -p ipv6-icmp --icmpv6-type 133 -j ACCEPT
$IPTABLES6 -A INPUT -p ipv6-icmp --icmpv6-type 134 -j ACCEPT
$IPTABLES6 -A INPUT -p ipv6-icmp --icmpv6-type 135 -j ACCEPT
$IPTABLES6 -A INPUT -p ipv6-icmp --icmpv6-type 136 -j ACCEPT

$IPTABLES6 -A OUTPUT -p ipv6-icmp --icmpv6-type 133 -j ACCEPT
$IPTABLES6 -A OUTPUT -p ipv6-icmp --icmpv6-type 134 -j ACCEPT
$IPTABLES6 -A OUTPUT -p ipv6-icmp --icmpv6-type 135 -j ACCEPT
$IPTABLES6 -A OUTPUT -p ipv6-icmp --icmpv6-type 136 -j ACCEPT


################################################################################
echo "DNS"

$IPTABLES -A OUTPUT -s $MI_33 -d $DNS_1 -p udp --dport 53 -m conntrack --ctstate NEW -j ACCEPT
$IPTABLES -A OUTPUT -s $MI_33 -d $DNS_2 -p udp --dport 53 -m conntrack --ctstate NEW -j ACCEPT
$IPTABLES -A OUTPUT -s $MI_33 -d $DNS_3 -p udp --dport 53 -m conntrack --ctstate NEW -j ACCEPT

################################################################################
echo "RSYSLOG"

$IPTABLES -A OUTPUT -s $MI_33 -d $COMPI_33 -p tcp --dport 514 -m conntrack --ctstate NEW -j ACCEPT

################################################################################
echo "REPOS"

$IPTABLES -A OUTPUT -s $MI_33 -d $REPO_1 -p tcp --dport 80 -m conntrack --ctstate NEW -j ACCEPT

################################################################################
echo "APACHE2"

$IPTABLES -A INPUT -s $COMPI_33 -d $MI_33 -p tcp --dport 80 -m conntrack --ctstate NEW -j ACCEPT
$IPTABLES -A INPUT -s $COMPI_33 -d $MI_33 -p tcp --dport 443 -m conntrack --ctstate NEW -j ACCEPT

$IPTABLES -A OUTPUT -s $MI_33 -d $COMPI_33 -p tcp --dport 80 -m conntrack --ctstate NEW -j ACCEPT
$IPTABLES -A OUTPUT -s $MI_33 -d $COMPI_33 -p tcp --dport 443 -m conntrack --ctstate NEW -j ACCEPT


$IPTABLES -A INPUT -s $COMPI_34 -d $MI_34 -p tcp --dport 80 -m conntrack --ctstate NEW -j ACCEPT
$IPTABLES -A INPUT -s $COMPI_34 -d $MI_34 -p tcp --dport 443 -m conntrack --ctstate NEW -j ACCEPT

$IPTABLES -A OUTPUT -s $MI_34 -d $COMPI_34 -p tcp --dport 80 -m conntrack --ctstate NEW -j ACCEPT
$IPTABLES -A OUTPUT -s $MI_34 -d $COMPI_34 -p tcp --dport 443 -m conntrack --ctstate NEW -j ACCEPT

################################################################################
echo "EDUROAM"

$IPTABLES -A INPUT -s $EDUROAM -d $MI_33 -p tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT

################################################################################
echo "IVANTI"

$IPTABLES -A INPUT -s $VPN -d $MI_33 -p tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT

################################################################################
echo "OPEN_VPN"

$IPTABLES -A INPUT -s $COMPI_TUN1 -d $MI_TUN1 -m conntrack --ctstate NEW -j ACCEPT
$IPTABLES -A OUTPUT -s $MI_TUN1 -d $COMPI_TUN1 -m conntrack --ctstate NEW -j ACCEPT

$IPTABLES -A INPUT -s $COMPI_33 -d $MI_33 -p udp --dport 5555 -m conntrack --ctstate NEW -j ACCEPT
$IPTABLES -A OUTPUT -s $MI_33 -d $COMPI_33 -p udp --dport 5555 -m conntrack --ctstate NEW -j ACCEPT

################################################################################
echo "DEFAULT_DROP"

$IPTABLES -P INPUT DROP
$IPTABLES -P OUTPUT DROP
$IPTABLES -P FORWARD DROP

$IPTABLES6 -P INPUT DROP
$IPTABLES6 -P OUTPUT DROP
$IPTABLES6 -P FORWARD DROP

################################################################################
echo "OCULTAR_FIREWALL"

$IPTABLES -A INPUT -p tcp -j REJECT --reject-with tcp-reset
$IPTABLES -A INPUT -p udp -j REJECT --reject-with icmp-port-unreachable

$IPTABLES6 -A INPUT -p tcp -j REJECT --reject-with tcp-reset
$IPTABLES6 -A INPUT -p udp -j REJECT --reject-with icmp6-port-unreachable

################################################################################

echo "\033[0;31m[!] A partir de ahora tienes 4 minutos para probar el funcionamiento, suerte [!]\033[0m"
sleep $TIMER

echo "\033[0;34m[!] Reiniciando la máquina\033[0m"
reboot
