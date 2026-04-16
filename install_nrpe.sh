#!/bin/bash
set -e

if [ "$EUID" -ne 0 ]; then
  echo "ERROR: This script must be run as root"
  exit 1
fi

apt update
apt install -y autoconf gcc libc6 libmcrypt-dev make libssl-dev wget bc gawk dc build-essential snmp libnet-snmp-perl gettext  automake
mkdir /opt/nagios && cd /opt/nagios
wget --no-check-certificate -O nagios-plugins.tar.gz https://github.com/nagios-plugins/nagios-plugins/archive/release-2.4.11.tar.gz
tar zxf nagios-plugins.tar.gz
cd nagios-plugins-release-2.4.11
./tools/setup
./configure
make
make install

cd /opt/nagios/
wget --no-check-certificate -O nrpe.tar.gz https://github.com/NagiosEnterprises/nrpe/archive/nrpe-4.1.3.tar.gz
tar xzf nrpe.tar.gz && cd nrpe-nrpe-4.1.3
./configure --enable-command-args --with-ssl-lib=/usr/lib/x86_64-linux-gnu/
make all
make install-groups-users
make install && make install-config
echo >> /etc/services
echo '# Nagios services' >> /etc/services
echo 'nrpe    5666/tcp' >> /etc/services
make install-init && systemctl enable nrpe.service
echo 'nagios ALL=(ALL) NOPASSWD: ALL' >> /etc/sudoers

> /usr/local/nagios/etc/nrpe.cfg

echo 'allowed_hosts=5.161.41.41

dont_blame_nrpe=1
allow_bash_command_substitution=0
command_timeout=60
connection_timeout=300
disable_syslog=0
nrpe_user=nagios
nrpe_group=nagios


command[check_users]=/usr/local/nagios/libexec/check_users -w 5 -c 10
command[check_load]=/usr/local/nagios/libexec/check_load -r -w 75,75,75 -c 90,85,85
command[check_/]=/usr/local/nagios/libexec/check_disk -w 20% -c 10% -p /
command[check_zombie_procs]=/usr/local/nagios/libexec/check_procs -w 5 -c 10 -s Z
command[check_memory]=/usr/local/nagios/libexec/check_mem.pl -u -w 80 -c 90
command[check_total_procs]=/usr/local/nagios/libexec/check_procs -w 900 -c 1000
## below check is for kuberneties proces##
command[check_kubelet_proc]=/usr/local/nagios/libexec/check_procs  -c 1:1  -C kubelet ' > /usr/local/nagios/etc/nrpe.cfg

systemctl start nrpe
systemctl status nrpe


cd /usr/local/nagios/libexec/
wget https://raw.githubusercontent.com/justintime/nagios-plugins/master/check_mem/check_mem.pl
chmod +x check_mem.pl
systemctl restart nrpe
