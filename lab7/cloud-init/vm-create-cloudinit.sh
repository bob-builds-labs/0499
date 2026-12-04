#!/bin/bash
# Create PPDM proxy VM by cloning from template
# This script clones from a Rocky Linux template VM and applies cloud-init configuration

# Enable debug mode (set DEBUG=1 to enable)
if [ "${DEBUG:-0}" = "1" ]; then
    set -x
fi

# Load configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Accept config file arguments or use defaults
GENERAL_CONFIG="${1:-${SCRIPT_DIR}/general.conf}"
VM_CONFIG="${2:-${SCRIPT_DIR}/vm-config.conf}"

# Validate and source general configuration
if [ ! -f "$GENERAL_CONFIG" ]; then
    echo "Error: General configuration file not found: $GENERAL_CONFIG"
    exit 1
fi

source "$GENERAL_CONFIG"

# Validate and source VM-specific configuration
if [ ! -f "$VM_CONFIG" ]; then
    echo "Error: VM-specific configuration file not found: $VM_CONFIG"
    exit 1
fi

source "$VM_CONFIG"

# Set CLOUD_INIT_DIR to script directory if not set
CLOUD_INIT_DIR="${CLOUD_INIT_DIR:-${SCRIPT_DIR}}"

if [ ! -f "${CLOUD_INIT_DIR}/user-data" ] || [ ! -f "${CLOUD_INIT_DIR}/meta-data" ]; then
    echo "Error: Cloud-init files not found in ${CLOUD_INIT_DIR}"
    exit 1
fi

echo "Creating PPDM Proxy VM..."
echo "VM ID: ${VMID}"
echo "VM Name: ${VMNAME}"
echo "FQDN: ${VMNAME}.${DOMAIN}"
echo "Storage: ${STORAGE}"
echo "Memory: ${MEMORY} MB"
echo "Cores: ${CORES}"
echo "OS Disk: ${OS_DISK_SIZE} GB"
if [ "${USE_DHCP}" = "true" ]; then
    echo "Network: DHCP"
else
    echo "Static IP: ${STATIC_IP}"
fi
echo "Template VMID: ${TEMPLATE_VMID}"
echo ""

# Check if VM already exists
if qm status ${VMID} &>/dev/null; then
    echo "Error: VM ${VMID} already exists"
    exit 1
fi

# Check if template exists
if ! qm status ${TEMPLATE_VMID} &>/dev/null; then
    echo "Error: Template VM ${TEMPLATE_VMID} not found."
    echo ""
    echo "Please create the template first by running:"
    echo "  ./create-template.sh"
    echo ""
    exit 1
fi

# Clone from template
echo "Cloning VM from template ${TEMPLATE_VMID}..."
qm clone ${TEMPLATE_VMID} ${VMID} --name "${VMNAME}" --full

# Update VM configuration
qm set ${VMID} \
  --memory ${MEMORY} \
  --cores ${CORES} \
  --sockets 1 \
  --net0 virtio,bridge=${BRIDGE},firewall=0 \
  --agent enabled=1 \
  --onboot 1

# Resize OS disk if needed
qm resize ${VMID} scsi0 ${OS_DISK_SIZE}G

# Import ISO to Proxmox storage and attach to ide2
echo "Importing cloud-init ISO to Proxmox storage..."
IMPORT_OUTPUT=$(qm importdisk ${VMID} "${CLOUD_INIT_DIR}/cloud-init-${VMID}.iso" ${STORAGE} 2>&1)
echo "$IMPORT_OUTPUT"

# Extract the disk name from import output
ISO_DISK_NAME=$(echo "$IMPORT_OUTPUT" | grep -oP "imported disk '\K[^']+" || echo "${STORAGE}:vm-${VMID}-cloudinit")

# Attach the ISO to ide2
qm set ${VMID} \
  --ide2 ${ISO_DISK_NAME},media=cdrom

# Update boot order
qm set ${VMID} \
  --boot order=scsi0\;net0

# Start VM
echo "Starting VM..."
qm start ${VMID}

echo ""
echo "VM created successfully!"
echo ""
echo "The VM will boot and cloud-init will automatically:"
echo "- Configure network settings"
echo "- Install all prerequisites (Erlang, RabbitMQ, etc.)"
echo "- Configure firewall, SSH hardening, and kernel parameters"
echo "- Download PPDM package"
echo ""
if [ "${USE_DHCP}" = "true" ]; then
    echo "Network: DHCP (IP will be assigned automatically)"
else
    echo "Static IP: ${STATIC_IP}"
fi
echo ""
echo "Next steps:"
echo "1. Wait for the VM to boot and cloud-init to complete (approximately 3-5 minutes)"
if [ "${USE_DHCP}" = "true" ]; then
    echo "2. Check the VM console or DHCP server for the assigned IP"
    echo "3. SSH into the VM: ssh rocky@<ASSIGNED_IP> or ssh admin@<ASSIGNED_IP>"
else
    echo "2. SSH into the VM: ssh rocky@${STATIC_IP} or ssh admin@${STATIC_IP}"
fi
echo "4. Run the PPDM installer setup script:"
echo "   /home/admin/setup-ppdm.sh"
echo ""
echo "To monitor the VM console:"
echo "  qm terminal ${VMID}"
echo ""
echo "To check VM status:"
echo "  qm status ${VMID}"
echo ""
echo "To check the installation log:"
echo "  ssh rocky@<IP> 'sudo cat ${LOG_FILE}'"
