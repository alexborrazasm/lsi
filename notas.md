# Prácticas LSI 2024-2025

# Índice

1. [Máquinas](#máquinas)
    
    1.1 [Mi máquina](#mi-máquina)

    1.2 [Compañero](#compañero)

    1.3 [Si perdemos la máquina](#si-se-nos-cae-la-máquina)

    1.4 [Acceso](#acceso)

    1.5 [Entorno y características](#entorno-y-características)

2. [TO DO](#to-do)

    2.3 [Contraseña](#contraseña)

    2.3 [SUDO](#sudo)

    2.4 [Añadir usuario](#añadir-un-usuario)

    2.4 [DHCP](#dhcp)

    2.5 [DNS](#dns)

    2.6 [/etc/hosts](#etchosts)

    2.7 [/etc/nsswitch.conf](#etcnsswitchconf)

    2.8 [Hostname](#cambiar-el-hostname)

    2.9 [Qué versión de Linux tengo?](#lsb_release)

    2.10 [Actualizar a Debian 12](#actualizar-a-debian-12)

    2.11 [Tipos de Units](#tipos-de-units)

    2.12 [Quitar servicios](#quitar-servicios-no-necesarios)

    2.13 [Cambiar default.target](#cambiar-el-defaulttarget)

    2.14 [Quitar paquetes](#quitar-paquetes-no-necesarios)

    2.15 [TCP Wrappers](#tcp-wrappers)

    2.16 [Módulos del kernel](#módulos-del-kernel)

    2.17 [Interfaces lógicas](#interfaces-lógicas)

    2.18 [Tabla de enrutamiento](#tabla-de-enrutamiento)

    2.19 [4to6](#4to6)

    2.20 [Desactivar ipv6](#desactivar-ipv6)
    
    2.21 [Script de arranque](#bot-de-telegram)
    
    2.22 [NTPSEC](#cliente-y-servidor-ntpsec)

    2.23 [Rsyslog](#servidor-de-logs)

    2.24 [SPLUNK](#splunk)

3. [Anexo](#anexo)

    3.1 [ps](#ps)
    
    3.2 [systemctl](#systemctl)

    3.3 [cat](#cat)

    3.4 [apt](#apt)

    3.5 [dpkg](#dpkg)

# Máquinas

En la primera clase nos dan una máquina en el CPD de la facultad.

Nos da un código del estilo:

```bash
2.2.x-y.z   # 2.2 es el grupo de prácticas
```  

Y la ip de la máquina será:

```bash
10.11.y.z  # interfaz 1 la que usamos para acceder
10.11.50.z # interfaz 2
```

La máquina es un Debian virtualizada sobre VMware.

## Mi máquina

En mi caso el código de la máquina es:

```bash
Máquina:  2.2.2-48.142
IP:       10.11.48.142
IP2:      10.11.50.142
```

## Compañero

En caso de mi compañero tiene la máquina e ip siguientes:

```bash
Máquina: 2.2.2-48.148 
IP:      10.11.48.148
IP2:     10.11.50.148
```

## Si se nos cae la máquina...

Ponemos un mensaje por temas al profesor, en mi caso Nino.

`antonino.santos@udc.es`

Poniendo siempre que máquina somos.

## Acceso

Para acceder a nuestra máquina usamos [SSH](#https://es.wikipedia.org/wiki/Secure_Shell) también conocido como Secure Shell.

Es un protocolo para acceder remotamente a una máquina por medio de terminal.

Para conectarnos por ssh, tenemos que estar:
    
1. Conectados a al wifi de la facultad.

2. Conectados a la VPN de la UDC.

## Entorno y características

### Usuario y contraseña

Por defecto tenemos 2 usuarios:

1. LSI (NO ROOT).

2. ROOT (ROOT).

Los 2 con contraseña: `virtual;..`

### Red

Nuestras máquinas tienes 3 interfaces de red:

1. ens33 -> interfaz de la tarjeta de red 1, salida a internet

2. ens34 -> interfaz de la tarjeta de red 2, sin salida a internet

3. lo -> interfaz de loopback, es la propia máquina local.

`TIP:` Puedes las interfaces de tu máquina con:

```bash
alex@virtualdiva:~$ ls /sys/class/net/
ens33  ens34  lo
```

### Red principal

Conectada a la interfaz `ens33`.

```bash
red:       10.11.48.0
máscara:   255.255.254.0  # 510 host + red + broadcast
mi ip:     10.11.48.142   # 10.11.y.z de forma general
broadcast: 10.11.49.255
router:    10.11.48.1
```
Los servidores dns son:

```bash
DNS: 10.8.12.49
     10.8.12.50
     10.8.12.47
```

Vemos que tenemos varios por si uno falla.

Está red en teoría tiene todo filtrado menos los puertos:

```bash
Entrada
    22  (ssh)
Salida:
    443 (https)
    80  (http)
```

### Segunda red

Conectada a la interfaz `ens34`. Esta red no tiene salida a internet.

```bash
red:       10.11.50.0     # en nuestro caso
máscara:   255.255.254.0  # 512 IPs
mi ip:     10.11.50.142   # 10.11.50.z de forma general
broadcast: 10.11.50.255
router:    0.0.0.0        # no tiene salida a internet
```

Esta interfaz y red es interesante para hacer pruebas o montar servicios como cliente-servidor. Sin arriesgarnos a perder la conexión ssh.

# TO DO

Nos han dado un Debian para usar como servidor, pero con todos los servicios y configuraciones típicas de un portátil, al principio de las prácticas la idea es dejarlo como debe estar un servidor.

## Contraseña

Como es obvio, tener la misma contraseña que toda la clase no es nada seguro.

Vamos a cambiarla para lsi y root.

Para lsi:

```bash
passwd lsi
```

Para root:
```bash
su root # entramos a la cuenta root
passwd root
```

`TIP:` Para salir del usuario root y volver a lsi, puedes usar `exit`.

## SUDO

Con sudo podemos obtener permisos de administrador (root), sin ser la cuenta root.

Hacemos un:

```bash
su root
```

Y añadimos a lsi a grupo sudo:

```bash
usermod -aG sudo lsi
```

Debemos volver a hacer login para tener los permisos actualizados.

Podemos salir y entrar en el ssh o un `su lsi`.

## Añadir un usuario

Por seguridad, dado que todas las máquinas tienen el usuario lsi, podemos añadir uno y borrarlo.

```bash
sudo adduser alex            # crea el usuario alex

sudo usermod -aG sudo alex   # añade al usuario alex al grupo sudo

sudo userdel -r lsi          # borra el usuario lsi y so /home/lsi
```

## DHCP

DHCP (Dynamic Host Configuration Protocol) es un protocolo que asigna automáticamente direcciones IP y otros parámetros de red a los dispositivos en una red.

Como tenemos un servidor, no tiene sentido, es mejor establecer todo estático.

Editamos el archivo:

```bash
nano /etc/network/interfaces
```

En mi caso con las IP que corresponde a mi máquina:

```bash
# This file describes the network interfaces available on your system
# and how to activate them. For more information, see interfaces(5).
#source /etc/network/interfaces.d/*

# interfaces que se inician al arranque
auto lo ens33 ens34

# loopback localhost
iface lo inet loopback

# red principal
iface ens33 inet static 
address 10.11.48.142
netmask 255.255.254.0
broadcast 10.11.49.255
network 10.11.48.0
gateway 10.11.48.1

# red secundaria sin salida a internet
iface ens34 inet static
address 10.11.50.142
netmask 255.255.254.0
broadcast 10.11.51.255
network 10.11.50.0
```

`Nota:` Sin la interfaz de loopback seguramente la máquina no arranque.

`Nota2:` Si pongo mal la `ens34` no pasaría nada, si pongo mal la `ens33` pierdo el ssh.

Podemos comprobarlo con:

```bash
ifconfig -a
```
Luego podemos reiniciar la máquina o el servicio de red con:

```bash
sudo systemctl restart networking.service
```

## DNS

Un DNS (Domain Name System) es un sistema que traduce los nombres de dominio que utilizamos para acceder a sitios web (como www.google.com) en direcciones IP que los dispositivos en la red pueden entender (como 142.250.72.206).

En `/etc/resolveconf` se configuran los servidores dns que usará tu máquina.

No hace falta tocar nada.

El contenido lo podemos ver con, por ejemplo [cat](#cat):

```bash
alex@virtualdiva:~$ cat /etc/resolv.conf
domain udc.pri
search udc.pri
nameserver 10.8.12.49
nameserver 10.8.12.50
nameserver 10.8.12.47
```

## /etc/hosts

Es el fichero de alias, es decir es como una pequeña agenda local que permite que tu máquina resuelva direcciones IP sin consultar un servidor DNS.

En mi casi tenia esto:

````bash
alex@debian:~$ cat /etc/hosts
127.0.0.1	localhost
127.0.1.1	debian

# The following lines are desirable for IPv6 capable hosts
::1     localhost ip6-localhost ip6-loopback
ff02::1 ip6-allnodes
ff02::2 ip6-allrouters
````

Recomendación de Nino, cambiar 127.0.1.1 de debian (el hostname de nuestra máquina) por su IP en la red con salida a internet.

```bash
alex@debian:~$ cat /etc/hosts
127.0.0.1	    localhost
10.11.48.142	debian

# The following lines are desirable for IPv6 capable hosts
::1     localhost ip6-localhost ip6-loopback
ff02::1 ip6-allnodes
ff02::2 ip6-allrouters
```

## Cambiar el hostname

Para cambiar el hostname, tenemos que editar el archivo des apartado anterior.

```bash
127.0.0.1	    localhost
10.11.48.142	virtualdiva # cambia virtualdiva por lo que quieras

# The following lines are desirable for IPv6 capable hosts
::1     localhost ip6-localhost ip6-loopback
ff02::1 ip6-allnodes
ff02::2 ip6-allrouters
```

Y además debemos editar `/etc/hostname`:

```bash
alex@debian:~$ cat /etc/hostname
virtualdiva # pon aquí el mismo nombre que en el anterior.
```

Luego de estos cambios en el siguiente reinicio debería ver cambiado el nombre de la máquina.

```bash
alex@virtualdiva:~$
```

## /etc/nsswitch.conf

No tenemos que tocarlo, pero es interesante saber para que sirve.

En este fichero configuramos en nuestro SO, donde buscar x cosas y en que orden.

```
alex@virtualdiva:~$ cat /etc/nsswitch.conf
# /etc/nsswitch.conf
#
# Example configuration of GNU Name Service Switch functionality.
# If you have the `glibc-doc-reference' and `info' packages installed, try:
# `info libc "Name Service Switch"' for information about this file.

passwd:         files systemd
group:          files systemd
shadow:         files
gshadow:        files

hosts:          files mdns4_minimal [NOTFOUND=return] dns
networks:       files

protocols:      db files
services:       db files
ethers:         db files
rpc:            db files
```

## lsb_release

Para ver que version de Linux tengo. Podemos usar `lsb_release`.

```bash
lsb_release -a
No LSB modules are available.
Distributor ID:	Debian
Description:	Debian GNU/Linux 10 (buster)
Release:	10
Codename:	buster
```

Como vemos tenemos un debian 10.

## Actualizar a Debian 12

Como vimos con [lsb_release](#lsb_release) tenemos debian 10, y vamos en debian 12.

Esto no hace estar por detrás de muchas actualizaciones de seguridad y hace a nuestras máquinas estén desprotegidas.

Como tenemos la versión debian 11 por el medio, seguramente si actualizamos de golpe a debian 12, la máquina no arranque. Entonces tenemos que hacerlo paso a paso. Es decir de 10 a 11 y de 11 a 12.

### Actualizar a la última versión posible de Debian 10

Para actualizar debian, usamos [apt](#apt), que es el gestor de paquetes por defecto, al igual que por ejemplo Ubuntu, que es una distro que parte de Debian.

```bash
sudo apt update  # darle que si a todo

sudo apt upgrade  # se nos abre vi, pulsar q para salir

# cuando pregunte donde instalar grub, IMPORTANTE
# instalar grub en sda no sda1
# en ese menu, espacio aceptas/marcas y tab te mueves

sudo apt autoremove --purge # eliminar paquetes huérfanos
```

Ahora tenemos debian 10 con todo actualizado.

### Debian 10 a 11

1. Tenemos que editar `/etc/apt/sources.list` para cambiar los repos de debian 10 por los de 11:

```bash
sudo nano /etc/apt/sources.list
```

Vemos este archivo:

```bash
# deb cdrom:[Debian GNU/Linux 10.4.0 _Buster_ - Official amd64 DVD Binary-1 20200509-10:26]/ buster contrib main

#deb cdrom:[Debian GNU/Linux 10.4.0 _Buster_ - Official amd64 DVD Binary-1 20200509-10:26]/ buster contrib main

deb http://deb.debian.org/debian/ buster main
deb-src http://deb.debian.org/debian/ buster main

deb http://security.debian.org/debian-security buster/updates main contrib
deb-src http://security.debian.org/debian-security buster/updates main contrib

# buster-updates, previously known as 'volatile'
deb http://deb.debian.org/debian/ buster-updates main contrib
deb-src http://deb.debian.org/debian/ buster-updates main contrib
```

Debemos hacer estos cambios, `buster` (Debian 10) por `bullseye` (Debian 11).

Borra el fichero y pega esto:

```bash
 deb http://deb.debian.org/debian bullseye main
 deb-src http://deb.debian.org/debian bullseye main

 deb http://security.debian.org/ bullseye-security main
 deb-src http://security.debian.org/ bullseye-security main

 deb http://deb.debian.org/debian bullseye-updates main
 deb-src http://deb.debian.org/debian bullseye-updates main
```

Una vez cambiados:

```bash
sudo apt update

sudo apt upgrade --without-new-pkgs

# si a reiniciar servicios
# q para salir de vi

sudo apt full-upgrade 
# q para salir de vi

lsb_release -a
No LSB modules are available.
Distributor ID:	Debian
Description:	Debian GNU/Linux 11 (bullseye)
Release:	11
Codename:	bullseye

# YA ESTAMOS EN DEBIAN 11

sudo apt --purge autoremove

sudo reboot # para reiniciar la máquina
```

### Debian 11 a 12

El paso de 11 a 12 es casi análogo con el de 10 a 11.

Vamos otra vez a `/etc/apt/sources.list`, y cambiamos bullseye (debian 11) por bookworm (debian 12).

Quedando así:

```bash
 deb http://deb.debian.org/debian bookworm main
 deb-src http://deb.debian.org/debian bookworm main

 deb http://security.debian.org/  bookworm-security main
 deb-src http://security.debian.org/  bookworm-security main

 deb http://deb.debian.org/debian bookworm-updates main
 deb-src http://deb.debian.org/debian bookworm-updates main
```

Ahora repetimos los comandos de apt:

```bash
sudo apt update

sudo apt upgrade --without-new-pkgs
# q para salir de vi
# Si nos preguntan sobre la configuración de grub, conservamos la que tenemos

sudo apt full-upgrade  # apt full-upgrade es similar a apt dist-upgrade, pero mejor.
# q para salir

lsi@debian:~$ lsb_release -a
No LSB modules are available.
Distributor ID:	Debian
Description:	Debian GNU/Linux 12 (bookworm)
Release:	12
Codename:	bookworm

sudo apt autoremove --purge
```

Listo ya tenemos Debian 12 y actualizado.

## Tipos de Units

En nuestras máquinas tenemos varios tipos de units.

Los podemos ver con [systemctl](#systemctl):

```bash
systemctl list-units
```

`1. Service`

Unidades que definen servicios o `demonios` que se ejecutan en segundo plano. Estas unidades describen cómo iniciar, detener y reiniciar servicios.
    
    sshd.service: Servicio de OpenSSH.
    cron.service: Servicio de programación de tareas.

`2. Socket`

Unidades que describen sockets o puertos de red. Estas unidades suelen estar emparejadas con una unidad .service.

    sshd.socket: Activa sshd.service cuando hay una conexión SSH.
    cups.socket: Activa el servicio de impresión CUPS cuando se detecta una solicitud de impresión.

`3 Target`

Unidades que agrupan otras unidades en grupos lógicos. Los .target no realizan trabajo por sí mismos, solo activan o desactivan otros servicios.

    multi-user.target: Equivalente al nivel de ejecución 3 (sin entorno gráfico).
    graphical.target: Equivalente al nivel de ejecución 5 (con entorno gráfico).
    network.target: Garantiza que las unidades dependientes de la red se inicien solo después de que la red esté disponible.

`4 Swap`

Unidades que gestionan espacio de intercambio (swap) en el sistema. Estas unidades describen cómo activar o desactivar la memoria de intercambio.
    
    swap.target: Gestiona el uso de swap.
    dev-sda1.swap: Activa el swap en una partición específica.

`5 Timer`

Unidades que reemplazan las tareas programadas por cron. Estas unidades describen tareas que deben ejecutarse a intervalos de tiempo o en momentos específicos.

    fstrim.timer: Ejecuta el comando fstrim periódicamente.
    logrotate.timer: Rota los logs en un horario definido.

## Quitar "servicios" no necesarios

Como tenemos un montón de servicios que no necesitamos, en la primera práctica non piden quitar todo lo que sobre en un servidor.

Con [systemctl](#systemctl), podemos ver los servicios activos.

Para deshabilitar el servicio, lo suyo es hacer un `systemctl stop` luego `disable` y por último `mask` para evitar que algo lo vuelva a iniciar.

### avahi-daemon

Es un servicio que implementa el protocolo Zeroconf (Zero Configuration Networking), que permite el descubrimiento automático de servicios y dispositivos en una red local sin necesidad de configurar un servidor DNS. 

Como vemos que un servidor con su ip estática no hace falta esto, hacemos un `stop`, `disable` y `mask`. 

```bash
sudo systemctl stop avahi-daemon.service
sudo systemctl stop avahi-daemon.socket

sudo systemctl disable avahi-daemon.service
sudo systemctl disable avahi-daemon.socket  

sudo systemctl mask avahi-daemon.service
sudo systemctl mask avahi-daemon.socket  
```

En este caso tenemos el `.socket` y el `.service`. 

Al parar el .socket deja de escuchar en los puertos por defecto que tiene establecidos. En este caso el UDP 548 y UDP 5353.

### CUPS

CUPS (Common Unix Printing System) es un sistema de impresión modular para sistemas operativos tipo Unix (como Linux y macOS). CUPS actúa como un servidor de impresión.

Como vemos tampoco tiene sentido en un servidor, si mo vamos a usar una impresora.

```bash
alex@virtualdiva:~$ sudo systemctl stop cups
alex@virtualdiva:~$ sudo systemctl disable cups
Synchronizing state of cups.service with SysV service script with /lib/systemd/systemd-sysv-install.
Executing: /lib/systemd/systemd-sysv-install disable cups
Removed "/etc/systemd/system/sockets.target.wants/cups.socket".
Removed "/etc/systemd/system/printer.target.wants/cups.service".
Removed "/etc/systemd/system/multi-user.target.wants/cups.service".
Removed "/etc/systemd/system/multi-user.target.wants/cups.path".
alex@virtualdiva:~$ sudo systemctl mask cups
Created symlink /etc/systemd/system/cups.service → /dev/null.

alex@virtualdiva:~$ sudo systemctl stop cups-browsed.service
[sudo] contraseña para alex:
alex@virtualdiva:~$ sudo systemctl disable cups-browsed.service
Synchronizing state of cups-browsed.service with SysV service script with /lib/systemd/systemd-sysv-install.
Executing: /lib/systemd/systemd-sysv-install disable cups-browsed
Removed "/etc/systemd/system/multi-user.target.wants/cups-browsed.service".
alex@virtualdiva:~$ sudo systemctl mask cups-browsed.service
Created symlink /etc/systemd/system/cups-browsed.service → /dev/null.
```

### wpa_suplicant

Gestiona la conexión de dispositivos a redes Wi-Fi que utilizan seguridad basada en WPA (Wi-Fi Protected Access). 

Como tenemos una conexión cableada no tiene sentido tenerlo.

```bash
alex@virtualdiva:~$ sudo systemctl stop wpa_supplicant.service
alex@virtualdiva:~$ sudo systemctl disable wpa_supplicant.service
Removed "/etc/systemd/system/dbus-fi.w1.wpa_supplicant1.service".
Removed "/etc/systemd/system/multi-user.target.wants/wpa_supplicant.service".
alex@virtualdiva:~$ sudo systemctl mask wpa_supplicant.service
Created symlink /etc/systemd/system/wpa_supplicant.service → /dev/null.
```

### Network-Manager

NetworkManager es un gestor de redes, pero como tenemos la red estática no lo necesitamos.

```bash
alex@virtualdiva:~$ sudo  systemctl stop NetworkManager.service
alex@virtualdiva:~$ sudo  systemctl disable NetworkManager.service
Removed /etc/systemd/system/dbus-org.freedesktop.nm-dispatcher.service.
Removed /etc/systemd/system/network-online.target.wants/NetworkManager-wait-online.service.
Removed /etc/systemd/system/multi-user.target.wants/NetworkManager.service.
alex@virtualdiva:~$ sudo  systemctl mask NetworkManager.service
Created symlink /etc/systemd/system/NetworkManager.service → /dev/null.
```

### Plymouth

Plymouth es un programa utilizado en sistemas operativos Linux para gestionar la pantalla de inicio (boot splash) durante el proceso de arranque del sistema. Plymouth muestra una animación o una imagen gráfica en lugar de la típica salida de texto que se ve cuando el sistema está iniciando, lo que da una apariencia más moderna y pulida al proceso de arranque.

```bash
alex@virtualdiva:~$ sudo systemctl disable plymouth
Synchronizing state of plymouth.service with SysV service script with /lib/systemd/systemd-sysv-install.
Executing: /lib/systemd/systemd-sysv-install disable plymouth
alex@virtualdiva:~$ sudo systemctl mask plymouth
Created symlink /etc/systemd/system/plymouth.service → /dev/null.

alex@virtualdiva:~$ sudo systemctl stop plymouth-log.service plymouth-quit-wait.service plymouth-read-write.service plymouth-start.service

alex@virtualdiva:~$ sudo systemctl disable plymouth-log.service plymouth-quit-wait.service plymouth-read-write.service plymouth-start.service
Synchronizing state of plymouth-log.service with SysV service script with /lib/systemd/systemd-sysv-install.
Executing: /lib/systemd/systemd-sysv-install disable plymouth-log

alex@virtualdiva:~$ sudo systemctl mask plymouth-log.service plymouth-quit-wait.service plymouth-read-write.service plymouth-start.service
Created symlink /etc/systemd/system/plymouth-log.service → /dev/null.
Created symlink /etc/systemd/system/plymouth-quit-wait.service → /dev/null.
Created symlink /etc/systemd/system/plymouth-read-write.service → /dev/null.
Created symlink /etc/systemd/system/plymouth-start.service → /dev/null.
```

Deberíamos quitarlo del grub:

```bash
sudo nano /etc/default/grub

# editamos eso
GRUB_CMDLINE_LINUX_DEFAULT="quiet splash" # quitar el splash

sudo update-grub  # actualizar el grub
```

Podemos optar por desinstalarlo directamente:

```bash
alex@virtualdiva:~$ sudo apt-get remove --purge plymouth
Leyendo lista de paquetes... Hecho
Creando árbol de dependencias... Hecho
Leyendo la información de estado... Hecho
El paquete indicado a continuación se instaló de forma automática y ya no es necesario.
  libplymouth5
Utilice «sudo apt autoremove» para eliminarlo.
Los siguientes paquetes se ELIMINARÁN:
  plymouth* plymouth-label*
0 actualizados, 0 nuevos se instalarán, 2 para eliminar y 0 no actualizados.
Se liberarán 767 kB después de esta operación.
¿Desea continuar? [S/n] s
(Leyendo la base de datos ... 161478 ficheros o directorios instalados actualmente.)
Desinstalando plymouth-label (22.02.122-3) ...
Desinstalando plymouth (22.02.122-3) ...
update-initramfs: deferring update (trigger activated)
Procesando disparadores para man-db (2.11.2-2) ...
Procesando disparadores para initramfs-tools (0.142+deb12u1) ...
update-initramfs: Generating /boot/initrd.img-6.1.0-25-amd64
(Leyendo la base de datos ... 161360 ficheros o directorios instalados actualmente.)
Purgando ficheros de configuración de plymouth (22.02.122-3) ...
alex@virtualdiva:~$ sudo apt-get autoremove
Leyendo lista de paquetes... Hecho
Creando árbol de dependencias... Hecho
Leyendo la información de estado... Hecho
Los siguientes paquetes se ELIMINARÁN:
  libplymouth5
0 actualizados, 0 nuevos se instalarán, 1 para eliminar y 0 no actualizados.
Se liberarán 387 kB después de esta operación.
¿Desea continuar? [S/n] s
(Leyendo la base de datos ... 161354 ficheros o directorios instalados actualmente.)
Desinstalando libplymouth5:amd64 (22.02.122-3) ...
Procesando disparadores para libc-bin (2.36-9+deb12u8) ...
```

### GDM

GDM (GNOME Display Manager) es un gestor de pantalla (display manager) utilizado principalmente en sistemas que ejecutan el entorno de escritorio GNOME. Un gestor de pantalla es responsable de gestionar la interfaz gráfica que se presenta antes de que un usuario inicie sesión, así como de manejar las sesiones gráficas de los usuarios en el sistema.

```bash
alex@virtualdiva:~$ sudo systemctl stop gdm.service
alex@virtualdiva:~$ sudo systemctl disable gdm.service
alex@virtualdiva:~$ sudo systemctl mask gdm.service
Created symlink /etc/systemd/system/gdm.service → /dev/null.
```

### Servidores de audio

Tenemos instalados 2 servidores de pulseaudio y pipewire.

Como no queremos para nada audio en el servidor, procedemos a quitar todos los servicios.

```bash
# pulseaudio
alex@virtualdiva:~$ sudo systemctl stop pulseaudio-enable-autospawn.service
alex@virtualdiva:~$ sudo systemctl disable pulseaudio-enable-autospawn.service
pulseaudio-enable-autospawn.service is not a native service, redirecting to systemd-sysv-install.
Executing: /lib/systemd/systemd-sysv-install disable pulseaudio-enable-autospawn
alex@virtualdiva:~$ sudo systemctl mask pulseaudio-enable-autospawn.service
Created symlink /etc/systemd/system/pulseaudio-enable-autospawn.service → /dev/null.
alex@virtualdiva:~$ sudo /lib/systemd/systemd-sysv-install disable pulseaudio-enable-autospawn

# pipewire
alex@virtualdiva:~$ systemctl --user stop pipewire.socket
alex@virtualdiva:~$ systemctl --user stop pipewire.service
alex@virtualdiva:~$ systemctl --user disable pipewire.socket
alex@virtualdiva:~$ systemctl --user disable pipewire.service
alex@virtualdiva:~$ systemctl --user mask pipewire.socket
Created symlink /home/alex/.config/systemd/user/pipewire.socket → /dev/null.
alex@virtualdiva:~$ systemctl --user mask pipewire.service
Created symlink /home/alex/.config/systemd/user/pipewire.service → /dev/null.

# pipewire-pulse
alex@virtualdiva:~$ systemctl stop --user pipewire-pulse.socket
alex@virtualdiva:~$ systemctl stop --user pipewire-pulse.service
alex@virtualdiva:~$ systemctl disable --user pipewire-pulse.socket
alex@virtualdiva:~$ systemctl disable --user pipewire-pulse.service
alex@virtualdiva:~$ systemctl mask --user pipewire-pulse.service
Created symlink /home/alex/.config/systemd/user/pipewire-pulse.service → /dev/null.
alex@virtualdiva:~$ systemctl mask --user pipewire-pulse.socket
Created symlink /home/alex/.config/systemd/user/pipewire-pulse.socket → /dev/null.
```

### dconf

Es una base de datos de configuración utilizada por varias aplicaciones en el entorno de escritorio GNOME y otras aplicaciones que utilizan el sistema de configuración de GNOME.

```bash
alex@virtualdiva:~$ systemctl stop dconf.service --type=service --user
alex@virtualdiva:~$ systemctl disable dconf.service --type=service --user
alex@virtualdiva:~$ systemctl mask dconf.service --type=service --user
Created symlink /home/alex/.config/systemd/user/dconf.service → /dev/null.
```

### e2scrub

Chequea que la máquina no tenga mal el disco ext4, no si me pueda hacer falta, por eso no le hice `mask`.

```bash
alex@virtualdiva:~$ sudo systemctl stop e2scrub_reap.service
alex@virtualdiva:~$ sudo systemctl disable e2scrub_reap.service
Removed "/etc/systemd/system/default.target.wants/e2scrub_reap.service".
```

Ojo que deja el timer:

```bash
systemctl stop e2scrub_all.timer
systemctl disable e2scrub_all.timer
systemctl mask e2scrub_all.timer
```

### cron

Es el servicio de timers, para tener tareas programadas, como por ahora no tengo ninguna. Lo desactivo, no hago un `mask`por si lo necesito más tarde.

```bash
alex@virtualdiva:~$ sudo systemctl stop cron
alex@virtualdiva:~$ sudo systemctl disable cron
Synchronizing state of cron.service with SysV service script with /lib/systemd/systemd-sysv-install.
Executing: /lib/systemd/systemd-sysv-install disable cron
Removed "/etc/systemd/system/multi-user.target.wants/cron.service".
```

### anacron

Es un servicio que se encarga de ejecutar tareas programadas que se perdieron debido a que el sistema estaba apagado cuando 
deberían haberse ejecutado. Es útil en sistemas que no están siempre encendidos, como laptops o servidores que pueden estar apagados durante largos periodos. 

Como es nuestro está siempre encendido.

```bash
alex@virtualdiva:~$ sudo systemctl stop anacron.time
Failed to stop anacron.time.service: Unit anacron.time.service not loaded.
alex@virtualdiva:~$ ^C
alex@virtualdiva:~$ sudo systemctl stop anacron.timer
alex@virtualdiva:~$ sudo systemctl disable anacron.timer
Removed "/etc/systemd/system/timers.target.wants/anacron.timer".
alex@virtualdiva:~$ sudo systemctl disable anacron.service
Synchronizing state of anacron.service with SysV service script with /lib/systemd/systemd-sysv-install.
Executing: /lib/systemd/systemd-sysv-install disable anacron
Removed "/etc/systemd/system/multi-user.target.wants/anacron.service".
alex@virtualdiva:~$ sudo systemctl mask anacron.service
Created symlink /etc/systemd/system/anacron.service → /dev/null.
alex@virtualdiva:~$ sudo systemctl mask anacron.timer
Created symlink /etc/systemd/system/anacron.timer → /dev/null.
```

### udisks2

Es un demonio que monta discos automáticamente al conectarlos.

```bash
alex@virtualdiva:~$ sudo systemctl stop udisks2.service
alex@virtualdiva:~$ sudo systemctl disable udisks2.service
Removed "/etc/systemd/system/graphical.target.wants/udisks2.service".
alex@virtualdiva:~$ sudo systemctl mask udisks2.service
Created symlink /etc/systemd/system/udisks2.service → /dev/null.
```

### apparmor

Controla que aplicación puede acceder a que recursos.

```bash
alex@virtualdiva:~$ sudo aa-status
[sudo] contraseña para alex:
apparmor module is loaded.
10 profiles are loaded.
10 profiles are in enforce mode.
   /usr/bin/man
   /usr/lib/NetworkManager/nm-dhcp-client.action
   /usr/lib/NetworkManager/nm-dhcp-helper
   /usr/lib/connman/scripts/dhclient-script
   /{,usr/}sbin/dhclient
   lsb_release
   man_filter
   man_groff
   nvidia_modprobe
   nvidia_modprobe//kmod
0 profiles are in complain mode.
0 profiles are in kill mode.
0 profiles are in unconfined mode.
0 processes have profiles defined.
0 processes are in enforce mode.
0 processes are in complain mode.
0 processes are unconfined but have a profile defined.
0 processes are in mixed mode.
0 processes are in kill mode.
```

Como no estamos usando apparmor para nada, los desactivamos.

```bash
alex@virtualdiva:~$ sudo systemctl disable apparmor.service
Synchronizing state of apparmor.service with SysV service script with /lib/systemd/systemd-sysv-install.
Executing: /lib/systemd/systemd-sysv-install disable apparmor
Removed "/etc/systemd/system/sysinit.target.wants/apparmor.service".
alex@virtualdiva:~$ sudo systemctl stop apparmor.service
alex@virtualdiva:~$ sudo systemctl mask apparmor.service
Created symlink /etc/systemd/system/apparmor.service → /dev/null.
```

### remote-fs

Si no vamos a usar sistemas de archivos remotos:

```bash
systemctl stop remote-fs.target
disable remote-fs.target
mask remote-fs.target
```

### pstore 

Este servicio es responsable de gestionar la interacción con el Persistent Storage (pstore) en el sistema, como no lo vamos a usar.

```bash
systemctl stop systemd-pstore.service
systemctl disable systemd-pstore.service
systemctl mask systemd-pstore.service
```

### Sospechoso ssa.service

Servicio puesto por Dios Nino, es para que no tengamos todas las máquinas las mismas claves ssh.

```bash
alex@virtualdiva:~$ systemctl cat ssa.service
# /lib/systemd/system/ssa.service
[Unit]
Description=OpenBSD Secure Shell VM shell generator
Before=ssh.socket ssh.service ssh@.service
Conflicts=ssh.socket
ConditionPathExists=!/etc/ssh/sshd_not_to_be_run

[Service]
ExecStart=/usr/sbin/ssa

[Install]
WantedBy=multi-user.target
Alias=ssa.service
```

```bash
alex@virtualdiva:~$ cat /usr/sbin/ssa
#!/bin/sh
if [ ! -e /etc/ssh/ssh_host_dsa_key ]; then
/bin/rm /etc/ssh/*key*
/usr/bin/ssh-keygen -t dsa -f /etc/ssh/ssh_host_dsa_key -N ""
/usr/bin/ssh-keygen -t rsa -f /etc/ssh/ssh_host_rsa_key -N ""
/usr/bin/ssh-keygen -t ecdsa -f /etc/ssh/ssh_host_ecdsa_key -N ""
/usr/bin/ssh-keygen -t ed25519 -f /etc/ssh/ssh_host_ed25519_key -N ""
fi
```

```bash
alex@virtualdiva:~$ sudo systemctl stop ssa.service
alex@virtualdiva:~$ sudo systemctl disable ssa.service
Removed "/etc/systemd/system/ssa.service".
Removed "/etc/systemd/system/multi-user.target.wants/ssa.service".
alex@virtualdiva:~$ sudo systemctl mask ssa.service
Created symlink /etc/systemd/system/ssa.service → /dev/null.
```

### Comprobación

Podemos comprobar los servicios que nos quedan activos con:

```bash
systemctl list-unit-files --state=enabled
```

## Cambiar el default.target

Existen varios **targets** en `systemd` que controlan el proceso de arranque y el estado del sistema. Uno de estos targets es `default.target`, que a menudo es un enlace simbólico a otros targets, como `graphical.target` o `multi-user.target`.

El target `default.target` es un nodo que define el target de arranque predeterminado del sistema. Muchas veces, `default.target` es un enlace a `graphical.target` o a `multi-user.target`. Este target determina qué servicios y procesos se inician por defecto cuando arranca el sistema.

Para ver todas las dependencias y los targets que se lanzan cuando se inicia `default.target`, puedes usar el siguiente comando:

```bash
systemctl list-dependencies default.target
```

Por defecto en Debian es el `graphical.target`.

Podemos verlo así:

```bash
alex@virtualdiva:~$ systemctl get-default
graphical.target
```

Podemos cambiar al target default al `multi-user-target` dado que no vamos a usar entorno gráfico. Así ya quitamos muchos servicios innecesarios.

```bash
systemctl set-default multi-user.target
```

Lo podemos comprobar ahora otra vez:

```bash
alex@virtualdiva:~$ systemctl get-default
multi-user.target
```

## Quitar paquetes no necesarios

En lugar de ir deshabilitando los servicios uno a uno, si tenemos claro que no vamos a volver a usarlos, podemos directamente desinstalar el paquete con [apt](#apt).

Además así a parte de quitar los servios, también liberamos espacio en el disco, y si luego nos hace falta siempre podemos volver a instalarlo.

Ojo si quitamos algo crítico, que podemos cargarnos la máquina.

### Firefox

Firefox es un navegador web, para que queremos un navegador web en un servidor sin entorno gráfico?

```bash
sudo apt remove --purge firefox-esr  # desinstalar firefox
```

### LibreOffice

La suite de LibreOffice obviamente tampoco nos hace falta.

```bash
sudo apt-get remove --purge libreoffice-common
```

### GNOME

GNOME (GNU Network Object Model Environment) es un entorno de escritorio ampliamente utilizado en sistemas operativos Linux y otros sistemas basados en Unix, como BSD. Es uno de los entornos de escritorio más populares y accesibles, diseñado para ofrecer una experiencia de usuario coherente y fácil de usar.

Como estamos en un servidor y no vamos usar entorno gráfico.

```bash
sudo apt-get remove --purge gnome* adwaita-icon-theme gvfs tracker nautilus-sendto gdm hicolor-icon-theme
```

Tracker es el indexador de nautilus, el gestor de ficheros de gnome.

Gdm es el gestor de sesiones de gnome.

### Kernels antiguos

Revisando veo que tengo instalados 2 kernels de Linux antiguos, me imagino de son arrastrados de debian 10 y 11.

Vamos a eliminarlos para liberar espacio:

```bash
dpkg --list | grep linux-image # ver que kernels tengo instalados
rc  linux-image-4.19.0-27-amd64           4.19.316-1                          amd64        Linux 4.19 for 64-bit PCs (signed)
ii  linux-image-5.10.0-32-amd64           5.10.223-1                          amd64        Linux 5.10 for 64-bit PCs (signed)
ii  linux-image-6.1.0-25-amd64            6.1.106-3                           amd64        Linux 6.1 for 64-bit PCs (signed)
ii  linux-image-amd64                     6.1.106-3                           amd64        Linux for 64-bit PCs (meta-package)

sudo apt purge linux-image-4.19.0-27-amd64 linux-image-5.10.0-32-amd64 # desinstalar los kernels anteriores
```

`Nota:` [dpkg](#dpkg) es otro gestor de paquetes de debian.

Hemos liberado 300mb.

Para saber que kernel estamos usando podemos hacer:

```bash
❯ uname -r
6.10.9-200.fc40.x86_64
```

### Wifi

```bash
sudo apt remove --purge wireless-* wpasupplicant
```

### Bluetooth

```bash
sudo apt remove --purge bluetooth bluez*
```

### openVM tools  

Como el principio no tenemos que virtualizar nada.

```bash
sudo apt remove --purge open-vm-tools

sudo apt autoremove --purge
```

### CUPS 

Lo hemos deshabilitado antes, pero como no lo vamos a usar y algo de la impresora que no va a hacer falta. No se si tienen que ver.

```bash
sudo apt remove --purge cups* system-config-printer-udev
```

### avahi-daemon

También lo hemos deshabilitado antes, podemos desinstalarlo para liberar espacio de disco.

```bash
sudo apt remove --purge avahi-*
```

### xdg-utils

Es un conjunto de herramientas que proporciona utilidades para la integración de aplicaciones en entornos de escritorio que siguen las especificaciones de XDG (Cross-Desktop Group), como GNOME, KDE, y otros.

Como no tenemos entorno gráfico.

```bash
sudo apt remove --purge xdg-utils xdg-user-dirs
``` 

### Quitar todos los servidores de audio

Anteriormente los hemos deshabilitado, como sé que no necesito fijo audio en el servidor.

```bash
sudo apt remove --purge pulseaudio-utils pipewire alsa-*
```

### xserver x11 y xorg

Son la base para tener entorno gráfico, en sistemas más modernos se usa `Wayland`.

```bash
sudo apt remove --purge xorg xserver-* x11-* mesa-*
```

### man

Si necesitamos espacio extra podemo quitar man, dado que los tenemos en google.

```bash
alex@virtualdiva:~$ sudo apt remove --purge man manpages*
```

### anacron y cron

Para ejecutar los timers cuando una máquina pasa mucho tiempo apagada y crom no nos hace falta, tenemos otro sistema de timers.

```bash
alex@virtualdiva:~$ sudo apt remove --purge anacron cron*
```

### os-prober

Es un programa que cuando generas la configuración del grub, busca si tienes más sistemas operativos instalados.

```bash
alex@virtualdiva:~$ sudo apt remove --purge os-prober
```

### apparmor

Los desactivamos antes.

```bash
alex@virtualdiva:~$ sudo apt remove --purge apparmor
```

### Polkit

Polkit permite a los procesos no privilegiados comunicarse con procesos privilegiados y tomar decisiones de seguridad. Básicamente, facilita la ejecución de acciones que requieren privilegios administrativos sin necesidad de usar `sudo` o `su` de manera directa.

```bash
alex@virtualdiva:~$ sudo apt remove --purge polkitd* policykit-1
```

### Hacer un autoremove

Luego de esto suelen quedar paquetes huérfanos. Entonces:

```bash
sudo apt autoremove --purge
```

## TCP Wrappers

Es una herramienta de seguridad que controla el acceso a los servicios de red en sistemas Unix y Linux. Algo parecido a un firewall. Y se utiliza para filtrar `TCP` no `UDP`, incluso si compilas un binario de un programa `TCP` sin incluir `libwrap` no se filtran.

Se configuran en:

```bash
    /etc/hosts.allow # Lista de clientes permitidos para conectarse a servicios
    /etc/hosts.deny: # Lista de clientes a los que se les deniega el acceso
```

Caracteristicas principales:

1. Control de acceso: Permite definir políticas de acceso basadas en las direcciones IP o nombres de host de los clientes que intentan conectarse a un servicio.

2. Registro de actividad: Proporciona capacidad de registro (logging) para rastrear intentos de conexión, lo cual ayuda a detectar posibles intentos de ataque o acceso no autorizado.

3. Integración: Aunque es una capa de control externo, TCP Wrappers puede integrarse con muchos servicios de red al modificar el código del servidor para llamar la biblioteca `libwrap`. Esto permite que los servicios sean "protegidos" por TCP Wrappers.

No hay que reiniciar nada, nada más guardar el archivo empiezan a funcionar.

El /etc/hosts.`allow` se utiliza para permitir el acceso a ciertos servicios y clientes específicos. Las reglas en este archivo `tienen prioridad` sobre las que se definen en /etc/hosts.`deny`.

### Formato /host.allow:

```bash
<nombre_del_servicio>: <cliente> [opciones_adicionales]
sshd: 192.168.1.100, x.x.x.x # solo puede acceder está ip a ssh
sshd: 192.168.1.    # solo las ip de mi red local
sshd: ALL           # cualquier host
ALL: ALL            # acceso a todos
```

### Formato /host.deny

```bash
sshd: ALL           # bloquea todas las ip ssh
sshd: malicioso.com # bloquea a un host específico
sshd: ALL: spawn (/bin/echo "%c attempted access on %d" >> /var/log/tcp_wrappers.log) & : DENY # bloquea y guarda la información
```

### Resultado final

hosts.allow
```bash
sshd : 127.0.0.1, localhost : spawn (/bin/echo "pid %p service %d -> %c (hostname %n) connect to %A at $(date)" >> /var/log/permitidos) &

sshd : 10.11.48.148, 10.11.50.148 : spawn (/bin/echo "pid %p service %d -> %c (hostname %n) connect to %A at $(date)" >> /var/log/permitidos) &

sshd : 10.20.32.0/255.255.248.0 : spawn (/bin/echo "pid %p service %d -> %c (hostname %n) connect to %A at $(date)" >> /var/log/permitidos) &

sshd : 10.30. : spawn (/bin/echo "pid %p service %d -> %c (hostname %n) connect to %A at $(date)" >> /var/log/permitidos) &
 
sshd : [2002:a0b:3090::1] : spawn (/bin/echo "pid %p service %d -> %c (hostname %n) connect to %A at $(date)" >> /var/log/permitidos) &
```

hosts.deny:
```bash
ALL:ALL: spawn (/bin/echo "pid %p service %d -> %c (hostname %n) attempted access to %A at $(date)" >> /var/log/denegados) &
```

## Módulos del kernel

Módulos iniciales:

Para mejorar aún más los tiempo de bootado, cuando ya no tenemos más servicios que podamos quitar, toca quitar módulos del kernel que no estemos usando, para ver que modulos tenemos cargados podemos usar el comando `lsmod`. Estos son los que tenia mi máquina.

```bash
alex@virtualdiva:~$ lsmod
Module                  Size  Used by
intel_rapl_msr         20480  0
intel_rapl_common      32768  1 intel_rapl_msr
ghash_clmulni_intel    16384  0
sha512_ssse3           49152  0
sha512_generic         16384  1 sha512_ssse3
sha256_ssse3           32768  0
sha1_ssse3             32768  0
aesni_intel           393216  0
crypto_simd            16384  1 aesni_intel
cryptd                 28672  2 crypto_simd,ghash_clmulni_intel
rapl                   20480  0
vmwgfx                372736  0
vmw_balloon            24576  0
drm_ttm_helper         16384  1 vmwgfx
pcspkr                 16384  0
ttm                    94208  2 vmwgfx,drm_ttm_helper
drm_kms_helper        212992  3 vmwgfx
vmw_vmci               98304  1 vmw_balloon
button                 24576  0
ac                     20480  0
evdev                  28672  2
joydev                 28672  0
sg                     40960  0
serio_raw              20480  0
binfmt_misc            24576  1
drm                   614400  5 vmwgfx,drm_kms_helper,drm_ttm_helper,ttm
fuse                  176128  1
dm_mod                184320  0
loop                   32768  0
efi_pstore             16384  0
configfs               57344  1
ip_tables              36864  0
x_tables               61440  1 ip_tables
autofs4                53248  2
ext4                  983040  1
crc16                  16384  1 ext4
mbcache                16384  1 ext4
jbd2                  167936  1 ext4
crc32c_generic         16384  0
hid_generic            16384  0
usbhid                 65536  0
hid                   159744  2 usbhid,hid_generic
sd_mod                 65536  3
t10_pi                 16384  1 sd_mod
sr_mod                 28672  0
crc64_rocksoft         20480  1 t10_pi
crc64                  20480  1 crc64_rocksoft
crc_t10dif             20480  1 t10_pi
cdrom                  81920  1 sr_mod
crct10dif_generic      16384  0
ata_generic            16384  0
ahci                   49152  2
ata_piix               45056  0
libahci                49152  1 ahci
uhci_hcd               57344  0
ehci_pci               20480  0
ehci_hcd              102400  1 ehci_pci
libata                401408  4 ata_piix,libahci,ahci,ata_generic
psmouse               184320  0
crct10dif_pclmul       16384  1
crct10dif_common       16384  3 crct10dif_generic,crc_t10dif,crct10dif_pclmul
crc32_pclmul           16384  0
crc32c_intel           24576  2
usbcore               348160  4 ehci_pci,usbhid,ehci_hcd,uhci_hcd
scsi_mod              286720  4 sd_mod,libata,sg,sr_mod
usb_common             16384  3 usbcore,ehci_hcd,uhci_hcd
pcnet32                49152  0
mii                    16384  1 pcnet32
i2c_piix4              28672  0
scsi_common            16384  4 scsi_mod,libata,sg,sr_mod
```

### Desactivar módulos

Para quitar temporalmente un módulo tenemos 2 comandos:

```bash
sudo rmmod nombre_del_modulo # quita el módulo
sudo modprobe -r nombre_del_modulo # quita el módulo y las dependencias automáticamente
```

Para desactivar un módulo permanentemente vamos a `/etc/modprobe.d/blacklist.conf`:

```bash
sudo nano /etc/modprobe.d/blacklist.conf
```

Aquí podenemos:
```bash
blacklist <nombre_módulo>
blacklist <otro>
```

En algunos casos, cuando quitas o deshabilitas módulos del kernel que están incluidos en la imagen del initramfs, puede ser necesario regenerar el initramfs para asegurarte de que los cambios se apliquen correctamente durante el arranque.

### ¿Qué es el initramfs?

El initramfs es una imagen mínima de sistema de archivos que el kernel carga en la memoria al inicio del arranque. Esta imagen contiene controladores y módulos necesarios para que el sistema pueda montar el sistema de archivos raíz y continuar el proceso de arranque. Si quitas módulos que están incluidos en el initramfs, como controladores de discos o sistemas de archivos, es importante regenerar la imagen para que esos cambios se reflejen.

Para renerarlo tenemos el comando:

```bash
sudo update-initramfs -u
```

### Como me quedo el `blacklist.conf`:

```bash
alex@virtualdiva:~$ cat /etc/modprobe.d/blacklist.conf
blacklist vmwgfx
blacklist usbhid
blacklist usbcore
blacklist usb_common
blacklist ehci_pci
blacklist ehci_hcd
blacklist uhci_hcd
blacklist pcspkr
blacklist joydev
blacklist drm
blacklist drm_kms_helper
blacklist drm_ttm_helper
blacklist psmouse
blacklist sr_mod
blacklist cdrom
blacklist fuse
blacklist i2c_piix4  # este daba error al arrancar, es para ver temperaturas etc. fallo de estar en una vm
```

## Interfaces lógicas

### Dinamicamente

Usando `ifconfig`:

```bash
# Añadir
sudo ifconfig ens34:0 192.168.1.100 netmask 255.255.255.0 up
alex@virtualdiva:~$ ifconfig | grep ens34
ens34: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
ens34:0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
# Quitarla
alex@virtualdiva:~$ sudo ifconfig ens34:0 down
alex@virtualdiva:~$ ifconfig | grep ens34
ens34: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
```

De forma estática:

Podemos editar el "/etc/network/interfaces":

```bash
auto ens34:0
iface ens34:0 inet static
    address 192.168.1.100
    netmask 255.255.255.0
```

## Tabla de enrutamiento

Para verla la tabla con `route`:

```bash
alex@virtualdiva:~$ route -n
Kernel IP routing table
Destination     Gateway         Genmask         Flags Metric Ref    Use Iface
0.0.0.0         10.11.48.1      0.0.0.0         UG    0      0        0 ens33
10.11.48.0      0.0.0.0         255.255.254.0   U     0      0        0 ens33
10.11.50.0      0.0.0.0         255.255.254.0   U     0      0        0 ens34
```

Con `ìp`, comando nuevo:

```bash
alex@virtualdiva:~$ ip route show
default via 10.11.48.1 dev ens33 onlink
10.11.48.0/23 dev ens33 proto kernel scope link src 10.11.48.142
10.11.50.0/23 dev ens34 proto kernel scope link src 10.11.50.142
```

### Añadir una entrada

Con `route`:

```bash
alex@virtualdiva:~$ sudo route add -net 192.168.2.0 netmask 255.255.255.0 gw 10.11.48.1 dev ens34
SIOCADDRT: La red es inaccesible
alex@virtualdiva:~$ sudo route add -net 192.168.2.0 netmask 255.255.255.0 gw 10.11.48.1 dev ens33
alex@virtualdiva:~$ route -n
Kernel IP routing table
Destination     Gateway         Genmask         Flags Metric Ref    Use Iface
0.0.0.0         10.11.48.1      0.0.0.0         UG    0      0        0 ens33
10.11.48.0      0.0.0.0         255.255.254.0   U     0      0        0 ens33
10.11.50.0      0.0.0.0         255.255.254.0   U     0      0        0 ens34
192.168.2.0     10.11.48.1      255.255.255.0   UG    0      0        0 ens33
alex@virtualdiva:~$ sudo route del -net 192.168.2.0 netmask 255.255.255.0
alex@virtualdiva:~$ route -n
Kernel IP routing table
Destination     Gateway         Genmask         Flags Metric Ref    Use Iface
0.0.0.0         10.11.48.1      0.0.0.0         UG    0      0        0 ens33
10.11.48.0      0.0.0.0         255.255.254.0   U     0      0        0 ens33
10.11.50.0      0.0.0.0         255.255.254.0   U     0      0        0 ens34
```

Con `ìp`, comando nuevo:

```bash
alex@virtualdiva:~$ sudo ip route add 192.168.2.0/24 via 10.11.48.1 dev ens33
alex@virtualdiva:~$ ip route show
default via 10.11.48.1 dev ens33 onlink
10.11.48.0/23 dev ens33 proto kernel scope link src 10.11.48.142
10.11.50.0/23 dev ens34 proto kernel scope link src 10.11.50.142
192.168.2.0/24 via 10.11.48.1 dev ens33 # <- aquí está
# Borrarla
alex@virtualdiva:~$ sudo ip route del 192.168.2.0/24
alex@virtualdiva:~$ ip route show
default via 10.11.48.1 dev ens33 onlink
10.11.48.0/23 dev ens33 proto kernel scope link src 10.11.48.142
10.11.50.0/23 dev ens34 proto kernel scope link src 10.11.50.142
```

## 4to6

Añadimos al `/etc/network/interfaces`:

```bash
alex@virtualdiva:~$ cat /etc/network/interfaces
# This file describes the network interfaces available on your system
# and how to activate them. For more information, see interfaces(5).
#source /etc/network/interfaces.d/*

auto lo ens33 ens34 6to4

iface lo inet loopback

iface ens33 inet static
    address 10.11.48.142
    netmask 255.255.254.0
    broadcast 10.11.49.255
    network 10.11.48.0
    gateway 10.11.48.1

iface ens34 inet static
    address 10.11.50.142
    netmask 255.255.254.0
    broadcast 10.11.51.255
    network 10.11.50.0

iface 6to4 inet6 v4tunnel
    address 2002:a0b:308e::1
    netmask 16
    endpoint any
    local 10.11.48.142
```

## Desactivar ipv6

### Manera 1

```bash
sudo nano /etc/sysctl.conf
```

Añaadimos estás lineas:

```bash
net.ipv6.conf.all.disable_ipv6 = 1
net.ipv6.conf.default.disable_ipv6 = 1
net.ipv6.conf.lo.disable_ipv6 = 1
```

### Manera 2

Directamente le decimos al kernel que no carge ipv6

```bash
sudo nano /etc/default/grub
```

Y buscamos la línea que comienza con `GRUB_CMDLINE_LINUX_DEFAULT` y añadimos `ipv6.disable=1`.

```bash
GRUB_CMDLINE_LINUX_DEFAULT="quiet ipv6.disable=1"
```

Volvemos a generar la configuración de `grub`:

```bash
sudo update-grub
```

Después de reiniciar debería estar desactivado.

### Comprobar

Podemos ver si tenemos ipv6 activado simplemente viendo las interfaces:
```bash
ip a
```

## Bot de telegram

Nos piden un servicio que se ejecute al arrancar, yo implemente un bot de telegram que me dice cuando me puedo conectar al `ssh`.

Creamos el script.sh:

```bash
#!/bin/bash
BOT_TOKEN="<bot_token>"
CHAT_ID="<chat_id>"

MESSAGE="$1"
DF=$(df -h /dev/sda1 | awk 'NR==2 {print $5}')

curl -s -X POST "https://api.telegram.org/bot$BOT_TOKEN/sendMessage" \
-d chat_id=$CHAT_ID \
-d text="$MESSAGE"

curl -s -X POST "https://api.telegram.org/bot$BOT_TOKEN/sendMessage" \
-d chat_id=$CHAT_ID \
-d text="Disk usage: $DF"
```

Luego configuramos el unit.

```
[Unit]
Description=host ON telegram msg
After=ssh.service # después del ssh

[Service]
ExecStart=/usr/local/bin/notify_telegram.sh "virtualdiva ON"

[Install]
WantedBy=multi-user.target
```

Ahora los activamos

```bash
sudo systemctl daemon-reload
sudo systemctl enable notify_telegram.service
```

### Extra

Vamos a añadir un timer para que periódicamente nos diga cuanto espacio quede.

```bash
sudo nano /etc/systemd/system/telegram-disk-check.service
```

```bash
[Unit]
Description=Disk check Telegram

[Service]
ExecStart=/usr/local/bin/notify_telegram.sh "Disk check"
```

```bash
sudo nano /etc/systemd/system/telegram-disk-check.timer
```

```bash
[Unit]
Description=Timer to send a telegram message with the percentage of disk usage

[Timer]
OnBootSec=8h
OnUnitActiveSec=8h

[Install]
WantedBy=timers.target
```

## Cliente y servidor NTPSEC

La idea es un servidor de sincroniza con su reloj interno y el cliente se sincroniza contra el servidor.

### Tanto cliente como servidor

```bash
sudo apt remove --purge systemd-timesyncd 

sudo apt install ntpsec # instalamos ntpsec
```

Ahora vamos a editar el archivo de configuración:

```
sudo nano /etc/ntpsec/ntp.conf
```
Descomentamos estás lineas para guardar logs:

```bash
#statsdir /var/log/ntpsec/
statistics loopstats peerstats clockstats
filegen loopstats file loopstats type day enable
filegen peerstats file peerstats type day enable
filegen clockstats file clockstats type day enable
```

Cambiamos de 3 a 1 dado que solo vamos a tener 1 reloj:

```bash
# the clock by itself (e.g. if the system is not connected to the network>
tos minclock 4 minsane 1
```

En los 2 comentamos los servidores por defecto:

```bash
# pool: <https://www.pool.ntp.org/join.html>
#pool 0.debian.pool.ntp.org iburst
#pool 1.debian.pool.ntp.org iburst
#pool 2.debian.pool.ntp.org iburst
#pool 3.debian.pool.ntp.org iburst
```

### Servidor

Añadimos como su servidor el reloj de la bios y le damos un estracto bajo para que tenga prioridad:
```bash
# Specify one or more NTP servers.
server 127.127.1.1 burst iburst prefer minpoll 4
fudge 127.127.1.1 stratum 1
```

Luego abajo:

```bash
# By default, exchange time with everybody, but don't allow configuration.
#restrict default kod nomodify nopeer noquery limited
restrict default ignore # ignora todas las peticiones no especificadas

# Local users may interrogate the ntp server more closely.
restrict 127.0.0.1
restrict ::1

# ip del cliente
restrict 10.11.50.148 nomodify noquery

# no bloquear al servidor del que obtenemos la hora
restrict source

# Limitar las interfaces para que no escuche en la ens33
interface listen 127.0.0.1
interface listen 10.11.50.142
``` 

### Cliente

Añadimos al servidor que acabamos de configurar y le ponemos un estracto alto a su hora, para que prefiera la de nuestro servidor.

```bash
server 10.11.50.142 burst iburst prefer minpoll 4
fudge 127.127.1.1 stratum 10
```

Luego abajo

```bash
# By default, exchange time with everybody, but don't allow configuration.
#restrict default kod nomodify nopeer noquery limited
restrict default ignore  # ignora todas las peticiones no especificadas

# Local users may interrogate the ntp server more closely.
restrict 127.0.0.1
restrict ::1

# no bloquear al servidor del que obtenemos la hora
restrict source

# Limitar las interfaces para que no escuche en la ens33
interface listen 127.0.0.1
interface listen 10.11.50.148
```

### Terminar y comprobar

En ambos reiniciamos el servicio:

```bash
sudo systemctl restart ntpsec
```

Cliente:

```bash
intruso@debian:~$ ntpq -p
     remote                                   refid      st t when poll reach   delay   offset   jitter
=======================================================================================================
*10.11.50.142                            127.127.1.1      2 u    6   16  377   0.2861   0.0083   0.0151
```

Servidor

```bash
alex@virtualdiva:~$ ntpq -p
     remote                                   refid      st t when poll reach   delay   offset   jitter
=======================================================================================================
*LOCAL(1)                                .LOCL.           1 l    7   16  377   0.0000   0.0000   0.0000
```

En ambos nos tiene que salir el `*` si todo va bien.

Podemos comprobar si el servidor nos responde manualmente con `ntpdate <ip>`

```bash
alex@virtualdiva:~$ ntpdate 10.11.50.148
2024-09-30 22:46:53.20259 (+0200) +0.000058 +/- 0.000223 10.11.50.148 s3 no-leap
```

## Servidor de logs

Vamos a usar `rsyslog.conf`. Para configurarlo vamos a `/etc/rsyslog.conf`.

El fichero por defecto:

```bash
# /etc/rsyslog.conf configuration file for rsyslog
#
# For more information install rsyslog-doc and see
# /usr/share/doc/rsyslog-doc/html/configuration/index.html


#################
#### MODULES ####
#################

module(load="imuxsock") # provides support for local system logging
module(load="imklog")   # provides kernel logging support
#module(load="immark")  # provides --MARK-- message capability

# provides UDP syslog reception
#module(load="imudp")
#input(type="imudp" port="514")

# provides TCP syslog reception
#module(load="imtcp")
#input(type="imtcp" port="514")


###########################
#### GLOBAL DIRECTIVES ####
###########################

#
# Set the default permissions for all log files.
#
$FileOwner root
$FileGroup adm
$FileCreateMode 0640
$DirCreateMode 0755
$Umask 0022

#
# Where to place spool and state files
#
$WorkDirectory /var/spool/rsyslog

#
# Include all config files in /etc/rsyslog.d/
#
$IncludeConfig /etc/rsyslog.d/*.conf


###############
#### RULES ####
###############

#
# Log anything besides private authentication messages to a single log file
#
*.*;auth,authpriv.none          -/var/log/syslog

#
# Log commonly used facilities to their own log file
#
auth,authpriv.*                 /var/log/auth.log
cron.*                          -/var/log/cron.log
kern.*                          -/var/log/kern.log
mail.*                          -/var/log/mail.log
user.*                          -/var/log/user.log

#
# Emergencies are sent to everybody logged in.
#
*.emerg                         :omusrmsg:*
```

### Servidor

En el servidor tenemos que poner un "patrón" para diferenciar los logs de las 2 máquinas. Y por seguridad solo permitir mandar logs a nuestro compañero. En este caso la ip `10.11.48.142`

```bash
#################
#### MODULES ####
#################

module(load="imuxsock") # provides support for local system logging
module(load="imklog")   # provides kernel logging support
#module(load="immark")  # provides --MARK-- message capability

# provides UDP syslog reception
#module(load="imudp")
#input(type="imudp" port="514")

# provides TCP syslog reception
module(load="imtcp")
input(type="imtcp" port="514")
$AllowedSender TCP, 127.0.0.1, 10.11.48.142

###########################
#### GLOBAL DIRECTIVES ####
###########################

#
# Set the default permissions for all log files.
#
$FileOwner root
$FileGroup adm
$FileCreateMode 0640
$DirCreateMode 0755
$Umask 0022

#
# Where to place spool and state files
#
$WorkDirectory /var/spool/rsyslog

#
# Include all config files in /etc/rsyslog.d/
#
$IncludeConfig /etc/rsyslog.d/*.conf


###############
#### RULES ####
###############
$template remote, "/var/log/%fromhost-ip%/%programname%.log"
*.* ?remote
#
# Log anything besides private authentication messages to a single log file
#
*.*;auth,authpriv.none          -/var/log/syslog

#
# Log commonly used facilities to their own log file
#
#auth,authpriv.*                 /var/log/auth.log
#cron.*                          -/var/log/cron.log
#kern.*                          -/var/log/kern.log
#mail.*                          -/var/log/mail.log
#user.*                          -/var/log/user.log

#
# Emergencies are sent to everybody logged in.
#
#*.emerg                         :omusrmsg:*
```

### Cliente

Aquí simplemente le mandamos los logs a nuestro compañero.

```bash
#################
#### MODULES ####
#################

module(load="imuxsock") # provides support for local system logging
module(load="imklog")   # provides kernel logging support
#module(load="immark")  # provides --MARK-- message capability

# provides UDP syslog reception
#module(load="imudp")
#input(type="imudp" port="514")

# provides TCP syslog reception
#module(load="imtcp")
#input(type="imtcp" port="514")


###########################
#### GLOBAL DIRECTIVES ####
###########################

#
# Set the default permissions for all log files.
#
$FileOwner root
$FileGroup adm
$FileCreateMode 0640
$DirCreateMode 0755
$Umask 0022

#
# Where to place spool and state files
#
$WorkDirectory /var/spool/rsyslog

#
# Include all config files in /etc/rsyslog.d/
#
$IncludeConfig /etc/rsyslog.d/*.conf


###############
#### RULES ####
###############
*.* action(
type="omfwd" 
target="10.11.48.148" 
port="514" 
protocol="tcp" 
action.resumeRetryCount="-1"
queue.type="linkedlist"
queue.filename="/var/log/rsyslog-queue"
queue.saveOnShutdown="on")
#
# Log anything besides private authentication messages to a single log file
#
*.*;auth,authpriv.none          -/var/log/syslog

#
# Log commonly used facilities to their own log file
#
auth,authpriv.*                 /var/log/auth.log
cron.*                          -/var/log/cron.log
kern.*                          -/var/log/kern.log
mail.*                          -/var/log/mail.log
user.*                          -/var/log/user.log

#
# Emergencies are sent to everybody logged in.
#
*.emerg                         :omusrmsg:*
```

### Reiniciar servicio

En ambas máquinas al hacer los cambios tenemos que reiniciar el servicio o en su defecto la máquina.

```bash
systemctl restart rsyslog.service
```

### Probar el servicio

Ponemos en el cliente:

```bash
logger "hola1"
```

Vamos al servidor:

```bash
intruso@debian:~$ sudo cat /var/log/10.11.48.142/alex.log
[sudo] contraseña para intruso: 
2024-10-01T20:33:21+02:00 virtualdiva alex: hola1
```

Como vemos ha llegado y esta funcionando.

## SPLUNK

Primero conseguimos el `.deb` para proceder a instalarlo.

Por seguridad lo suyo es chequear la firma con el `md5`.

```bash
md5sum -c splunk-9.3.1-0b8d769cb912-linux-2.6-amd64.deb.md5
```

Luego lo subimos de nuestra máquina al servidor:

```bash
❯ scp Downloads/splunk-9.3.1-0b8d769cb912-linux-2.6-amd64.deb lsi:/home/alex
splunk-9.3.1-0b8d769cb912-linux-2.6-amd64.deb                                                100%  715MB  13.8MB/s   00:51
```

Nota: tengo configurado el ssh de lsi con un atajo,  si no lo tienes cambia `lsi:` por `usuario@ip:`.

Y la ruta `/home/alex` por tu ruta de home.

Nos conectamos a la máquina y procedemos a instalar:

```bash
sudo dpkg -i splunk-9.3.1-0b8d769cb912-linux-2.6-amd64.deb
```

Al terminan borramos el .deb, ya no nos hace falta.

```bash
rm splunk-9.3.1-0b8d769cb912-linux-2.6-amd64.deb
```

### Iniciar el servicio

Vamos a su ruta de instalación y lo iniciamos.

```bash
sudo /opt/splunk/bin/splunk start
```

Nos salen los términos y condiciones, le damos a espacio y luego a yes varías veces. 

Nos pide una `contraseña` y un `usuario`, ponemos algo fácil.

Esperamos a que se inicie, y veremos algo así:

```bash
The Splunk web interface is at http://virtualdiva:8000
```

Esto quiere decir que podemos abrir el navegador y ir a `http://ipens33:8000`.

Nos conectamos a la VPN, si no en mi caso no me deja acceder al puerto. Y ya tenemos la interfaz para hacer lo que nos pide la práctica.

### Para detener el servicio

```bash
sudo /opt/splunk/bin/splunk stop
```

Es mejor que no tengamos corriendo splunk, dado que genero muchos logs y nos podría llenar el disco al ser muy limitado.

`Nota: Importante haber vaciado el disco antes de instalar splunk.`

### Justos de espacio

Al hacer una query es posible que nos de un error por no tener 5GB libres, en ese caso o de forma preventiva, vamos a `/opt/splunk/etc/system/default/server.conf` y `copiamos` lo siguiente:

```bash
# disk usage processor settings
[diskUsage]
minFreeSpace = 5000
pollingFrequency = 100000
pollingTimerFrequency = 10
````

Lo pegamos al final de ` /opt/splunk/etc/system/local/server.conf`.

Cambiamos 5000 (5GB) a 50.

```bash
[diskUsage]
minFreeSpace = 50
pollingFrequency = 100000
pollingTimerFrequency = 10
```

Reiniciamos el splunk. Si lo teníamos corriendo.

```bash
sudo /opt/splunk/bin/splunk restart
```

Listo.

#### Desinstalar el Splunk

Como no lo vamos a usar más y ocupa mucho para nuestras máquinas, vamos a desinstalarlo.

```bash
sudo dpkg -P splunk # desinstalar el splunk y sus ficheros de configuración
# en mi casi me quedaron restos en /opt/ entonces:
sudo rm -rf /opt/splunk
```

### La interfaz web

Nos piden hacer varias cosas.

1. Genere una query que visualice los logs internos del Splunk.

    `Menu principal "search & reporting" -> Ponemos en el cuadro "index=_internal" -> enter`

2. Cargué el fichero /var/log/apache2/access.log y el journald del sistema y visualícelos.

    Apache:

    Instalamos el apache2.

    ```bash
    sudo apt install apache2
    ```

    Ahora tenemos un servidor web apache2 en el puerto 80, hacemos un par de peticiones con el navegador a `http://10.11.48.142` en mi caso. IP de `ens33`.

    Ahora quitamos el apache, para no tener abiertos los puertos.

    ```bash
    sudo apt remove apache2 # sin --purge queremos que quedan los logs
    ```
    
    `"ADD DATA" -> "Monitor" -> "Files & Directories" -> ponemos "/var/log/apache2/access.log", "Continuously Monitor" y le damos a next -> next  hasta el final`

    journald:

    No podemos pasar todos los logs en binario de journald, entonces creamos un `.log` y lo cargamos siguiendo los pasos del apache, pero de tipo syslog.

    ```bash
    sudo su # vamos a root
    touch /var/log/journald.log # creamos un archivo vacío
    journalctl -b > /var/log/journald.log # sacamos los logs de journald al archivo
    ```

    Ahora cargamos el `journald.log`, de tipo syslog cuando nos pregunte.

3. Obtenga las IPs de los equipos que se han conectado a su servidor web (pruebe a generar algún tipo de gráfico de visualización), así como las IPs que se han conectado un determinado día de un determinado mes.

    Para este apartado podemos ir al access.log de apache y modificar las IP y horas para que nos salga un gráfico más realista.

    '"Search & Reporting" -> cambiamos last 24 hours por all time -> ponemos: '

    Las IP:

    ```sql
    source="/var/log/apache2/access.log" | rex field=_raw "(?<IP>\d+\.\d+\.\d+\.\d+)\s+." | dedup IP | table IP | iplocation IP 
    ```

    IP determinado día y mes:

    ```sql
    source="/var/log/apache2/access.log" | rex field=_raw "(?<IP>\d+.\d+.\d+.\d+)\s+." | dedup IP | table IP | iplocation IP date_month="october" date_mday="20"
    ```

4. Trate de obtener el país y región origen de las IPs que se han conectado a su servidor web y si es posible sus coordenadas geográficas.

    Nos marca en rojo los países con esa IP: (choropleth map)

    ```sql
    source="/var/log/apache2/access.log" | rex field=_raw "(?<IP>\d+.\d+.\d+.\d+)\s+." | dedup IP | table IP | iplocation IP | stats count by Country | geom geo_countries allFeatures=True featureIdField=Country
    ```

5. Obtenga los hosts origen, sources y sourcestypes.

    ```sql
    source=* host=* sourcetype=*
    ```

    También puedes tocar en una entrada y te lo dice.

6. ¿cómo podría hacer que Splunk haga de servidor de log de su cliente?

Usando un splunk universal forwarder, es una aplicación ligera y autónoma desarrollada por Splunk que se utiliza para enviar datos desde diversas fuentes a un servidor Splunk para su indexación y análisis. Funciona como un agente de recolección de datos que recopila, transforma y reenvía datos desde máquinas remotas o localidades geográficas distribuidas a un servidor central de Splunk, donde esos datos pueden ser buscados, analizados y visualizados.

# Anexo

## ps

El comando ps en Linux se utiliza para mostrar información sobre los procesos que están ejecutándose en el sistema.

```
ps -eaf  # muestra todos los procesos en ejecución en el sistema
```
Podemos buscar entre los procesos con la combinación de `grep`:

```
ps -eaf | grep name
```

Si queremos algo más visual tenemos:

```bash
pstree # Muestra los procesos del sistema en forma de árbol

alex@virtualdiva:~$ pstree
systemd─┬─agetty
        ├─dbus-daemon
        ├─rsyslogd───3*[{rsyslogd}]
        ├─sshd───sshd───sshd───bash───pstree
        ├─systemd───(sd-pam)
        ├─systemd-journal
        ├─systemd-logind
        ├─systemd-timesyn───{systemd-timesyn}
        └─systemd-udevd

```

## systemctl

Es una herramienta de línea de comandos en sistemas Linux que utilizan systemd como sistema de inicio y gestión de servicios. Permite administrar servicios, comprobar su estado, y realizar diversas tareas relacionadas con la gestión del sistema.

```
systemctl --all         # muestra todos los units
          status name   # muestra el estado de name
          start name    # inicia name
          stop name     # detiene name
          restart name  # reinicio name
          disable name  # quita el servicio del árbol de procesos
          enable name   # añade el servicio del árbol de procesos
          mask name     # evita que "algo" puede volver a lanzar un servicio
          preset name   # configura un servicio de acuerdo al ventor
          reboot        # reinicia la máquina
          shutdown      # apaga la máquina
          poweroff      # apaga la máquina
          cat name      # muestra el unit de name
```
Podemos ver todos los servicios de un tipo con:
```
systemctl list-unit-files --type=target
                          --type=service
                          --type=socket
```

## cat

Es un comando que se utiliza para mostrar el contenido de archivos en la terminal.

También se puede concatenar varios archivos o crear y redirigir contenido a un nuevo archivo.

```bash
cat archivo           # muestra el contenido del archivo

cat archivo archivo2  # concadena y muestra el contenido

cat > archivo         # texto manual a archivo
```

También puedes redirigir 2 archivos a uno:

```bash
cat archivo1 archivo2 > combinado
```

## apt

El comando apt (Advanced Package Tool) es una herramienta en sistemas basados en Debian, como Ubuntu, Linux Mint o el propio Debian que se utiliza para gestionar paquetes de software.

```bash

apt update  # actualizar la lista de paquetes disponibles

apt upgrade  # actualiza a la última versión los paquetes instalados

apt install paquete  # instalar un paquete

apt remove  # eliminar un paquete

apt remove --purge  # elimina un paquete y ADEMÁS sus configuraciones

apt clean  # borra la caché

apt dist-upgrade # actualiza los paquetes y además instala las dependencias que no tengas

apt full-upgrade # similar a dist-upgrade, es una versión más moderna y completa

apt list --installed # lista todos los paquetes instalados

sudo sudo apt autoremove 

# se utiliza para eliminar paquetes que fueron instalados automáticamente para satisfacer dependencias de otros paquetes y que ahora ya no son necesarios
```

`apt dist-upgrade` realiza una actualización más avanzada del sistema en comparación con `apt upgrade`. Además de actualizar los paquetes instalados a sus versiones más recientes, puede instalar o eliminar paquetes si es necesario para resolver dependencias y conflictos. Se usa por ejemplo para cambiar de una versión de debian a otra.

La lista de repositorios de apt se encuentra en `/etc/apt/sources.list`.Que es de donde apt descarga los paquetes y actualizaciones.

## dpkg

Es el sistema de gestión de paquetes de bajo nivel en Debian y sistemas basados en Debian, como Ubuntu. Es la herramienta principal para instalar, eliminar, consultar y manejar paquetes .deb. A diferencia de gestores de paquetes de alto nivel como apt, dpkg trabaja directamente con los archivos de paquetes y no resuelve dependencias automáticamente.

```bash
dpkg -i paquete.deb     # instalar un paquete
dpkg -r paquete         # desinstalar un paquete
dpkg -s paquete         # ver la información de un paquete
dpkg -l                 # lista todos los paquetes instalados
dpkg -L paquete         # ver todos los archivos instalados por un paquete
```

## nmap

```bash
sudo apt install nmap
```

## arp-scan

```bash
sudo apt install arp-scan
```

## tcpdump 

```bash
sudo apt install tcpdump
```

## lynx

Es un navegador para terminal en ASCII.

```bash
sudo apt install lynx
```

## dsniff

```bash
sudo apt install dsniff
```

## tmux

Es un multiplexado de terminales.

```bash
sudo apt install tmux
```

## arpon

Es una herramienta detección y protección del sniffing. Por ejemplo un MITM. 

```bash
sudo apt install arpon
```