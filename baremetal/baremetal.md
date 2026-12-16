#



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
