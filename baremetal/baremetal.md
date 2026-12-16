```bash
sudo bash <<'EOF'
set -euo pipefail
dnf -y update
# nftables is required; the rest are my suggestions for installing and operating
dnf -y install nftables tar gzip bind-utils chrony curl rsync lsof nano
systemctl enable --now nftables chronyd
# only if you protect PowerStore over iSCSI (20.4+)
# dnf -y install iscsi-initiator-utils && systemctl enable --now iscsid
EOF
```

```bash
sudo bash <<'EOF'
set -euo pipefail
groupadd -g 2000 ppdm
useradd -u 500 -g 2000 -m -s /bin/bash ppdmadmin
passwd ppdmadmin
# the install and ppdmadmin commands run via sudo; adjust to your policy
echo 'ppdmadmin ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/ppdmadmin
chmod 440 /etc/sudoers.d/ppdmadmin
EOF
```
