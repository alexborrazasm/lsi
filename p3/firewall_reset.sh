#!/bin/sh

IPTABLES=$(which iptables)
IPTABLES6=$(which ip6tables)

TIMER="240"

################################################################################

echo "CLEAN_RULES"

$IPTABLES -F
$IPTABLES -X
$IPTABLES -Z

$IPTABLES6 -F
$IPTABLES6 -X
$IPTABLES6 -Z

$IPTABLES -P INPUT ACCEPT
$IPTABLES -P FORWARD ACCEPT
$IPTABLES -P OUTPUT ACCEPT

$IPTABLES6 -P INPUT ACCEPT
$IPTABLES6 -P FORWARD ACCEPT
$IPTABLES6 -P OUTPUT ACCEPT

################################################################################

echo "\033[0;31m[!] A partir de ahora tienes 4 minutos para probar el funcionamiento, suerte [!]\033[0m"
sleep $TIMER

echo "\033[0;34m[!] Reiniciando la máquina\033[0m"
reboot
