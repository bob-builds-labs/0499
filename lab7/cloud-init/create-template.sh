#!/bin/bash
# General configuration file for PPDM proxy cloud-init deployment
# This file contains common settings for all deployments
# VM-specific settings (VMID, VMNAME, IP, etc.) should be in a separate VM config file

# Rocky Linux Cloud Image
# Path to the qcow2 file in Proxmox ISO storage import folder
# Upload the qcow2 to the Proxmox storage import folder first
# Using LVM version for easier disk expansion
CLOUD_IMAGE_PATH="import/Rocky-9-GenericCloud-LVM.latest.x86_64.qcow2"
CLOUD_IMAGE_STORAGE="nfs"

# Rocky Linux download URL (auto-download if image not found locally)
ROCKY_IMAGE_URL="https://dl.rockylinux.org/pub/rocky/9/images/x86_64/Rocky-9-GenericCloud-LVM.latest.x86_64.qcow2"

# Disk format for VM disks (qcow2, raw, vmdk, etc.)
# Default: qcow2 (recommended for most use cases)
# Use raw for LVM storage backend
DISK_FORMAT="qcow2"

# Proxmox Storage Configuration
# Actual path to the Proxmox storage (varies by installation)
STORAGE_PATH="/mnt/pve/nfs"
STORAGE="nfs"

# Template Configuration
# Template VM for cloning (created once, then reused)
TEMPLATE_VMID=9000
TEMPLATE_NAME="rocky-9-template"

# SSH Public Key for rocky user
SSH_PUBLIC_KEY="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGT1fHMK7PugX/j8jUligGrc3d7EYnFFHXlSUpDeBQ16"

# Password for rocky user (optional, for password-based authentication)
# Leave empty to use SSH key authentication only
CIPASSWORD="Password123!"

# Hashed password for cloud-init (SHA-512)
CIPASSWORD_HASH="$6$hr0LYpmq7fYx1GCV$PZUjs6lAA7Xv/oxpfhcJ5mDsOBFmSXnhd0RMVp8UKQ0ggXn5IpDYL2UXcg7RqhhND5YFAXfvXmBE6ZzUGopj20"

# PPDM Package Configuration
# Download method: http, nfs, scp, or local
PPDM_PACKAGE_METHOD="nfs"

# PPDM package filename (used in all paths below)
PPDM_PACKAGE_FILE="emc-vProxy-SPP-20.4.0.0-3-pack.tar.gz"

# HTTP/HTTPS method
PPDM_PACKAGE_URL="http://your-web-server/${PPDM_PACKAGE_FILE}"
PPDM_PACKAGE_HTTP_USERNAME="admin"
PPDM_PACKAGE_HTTP_PASSWORD="Changeme1@95880ddd"

# NFS method
PPDM_PACKAGE_NFS_SERVER="nas.demo.local"
PPDM_PACKAGE_NFS_EXPORT="/datastore/shared"
PPDM_PACKAGE_NFS_FILEPATH="artifacts/ppdm"
PPDM_PACKAGE_NFS_FILE="${PPDM_PACKAGE_FILE}"

# SCP/SFTP method
PPDM_PACKAGE_SCP_SERVER="192.168.1.200"
PPDM_PACKAGE_SCP_USER="username"
PPDM_PACKAGE_SCP_PATH="/path/to/ppdm/packages/${PPDM_PACKAGE_FILE}"
PPDM_PACKAGE_SSH_KEY="ssh-rsa AAAAB..."  # SSH private key for authentication

# Local method (package uploaded to Proxmox storage)
PPDM_PACKAGE_LOCAL_PATH="/var/lib/vz/images/${PPDM_PACKAGE_FILE}"

# Proxmox Inventory Configuration
PROXMOX_IP="proxmox1.demo.local"

# PPDM Admin Password (optional)
# If set, will be used automatically in setup-ppdm.sh
# If not set, user will be prompted interactively
PPDM_PASSWORD=""

# Cloud-init Configuration
CLOUD_INIT_DIR="/home/cloud-init"

# Log file for unattended scripts
LOG_FILE="/var/log/ppdm-proxy-install.log"
