```bash
dnf -y update
# nftables is required; the rest are my suggestions for installing and operating
dnf -y install nftables tar gzip bind-utils chrony curl rsync lsof nano
systemctl enable --now nftables chronyd
# only if you protect PowerStore over iSCSI (20.4+)
# dnf -y install iscsi-initiator-utils && systemctl enable --now iscsid
```

```bash
cat > /etc/sysctl.d/99-ppdm.conf <<'SYS'
vm.max_map_count=262144
net.ipv4.ip_forward=1
net.ipv4.conf.default.forwarding=1
SYS

sysctl --system
sysctl vm.max_map_count net.ipv4.ip_forward net.ipv4.conf.default.forwarding
```

```bash
groupadd -g 2000 ppdm -f
useradd -u 500 -g 2000 -m -s /bin/bash ppdmadmin
passwd ppdmadmin
# the install and ppdmadmin commands run via sudo; adjust to your policy
echo 'ppdmadmin ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/ppdmadmin
chmod 440 /etc/sudoers.d/ppdmadmin
```

```bash
sudo setenforce 0                                   # temporary, until reboot
sudo sed -i 's/^SELINUX=.*/SELINUX=permissive/' /etc/selinux/config   # persistent
getenforce
```
