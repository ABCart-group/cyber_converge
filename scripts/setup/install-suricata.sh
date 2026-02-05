#!/bin/bash

# Cyber Converge - Suricata & Wazuh Agent Installation Script
# Author: Md. Alif
# Description: Automated installation of Suricata NIDS and Wazuh Agent

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_message() {
    echo -e "${GREEN}[+]${NC} $1"
}

print_error() {
    echo -e "${RED}[!]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[*]${NC} $1"
}

# Check if running as root
if [[ $EUID -ne 0 ]]; then
   print_error "This script must be run as root (use sudo)"
   exit 1
fi

# Get Wazuh Manager IP
echo ""
read -p "Enter Wazuh Manager IP address: " MANAGER_IP

if [ -z "$MANAGER_IP" ]; then
    print_error "Manager IP cannot be empty"
    exit 1
fi

print_message "Starting installation on monitored host..."

# ============================================
# INSTALL SURICATA
# ============================================

print_message "Installing Suricata NIDS..."
apt-get update -y
apt-get install -y software-properties-common
add-apt-repository ppa:oisf/suricata-stable -y
apt-get update -y
apt-get install -y suricata

# Verify Suricata installation
if ! command -v suricata &> /dev/null; then
    print_error "Suricata installation failed"
    exit 1
fi

print_message "Suricata $(suricata --version | head -n1) installed successfully"

# ============================================
# CONFIGURE SURICATA
# ============================================

print_message "Configuring Suricata..."

# Detect network interface
INTERFACE=$(ip route | grep default | awk '{print $5}' | head -n1)
if [ -z "$INTERFACE" ]; then
    INTERFACE="eth0"
    print_warning "Could not detect interface, using default: eth0"
else
    print_message "Detected network interface: $INTERFACE"
fi

# Backup original configuration
cp /etc/suricata/suricata.yaml /etc/suricata/suricata.yaml.backup

# Update interface in suricata.yaml
sed -i "s/interface: eth0/interface: $INTERFACE/g" /etc/suricata/suricata.yaml

# Enable EVE JSON logging
if ! grep -q "eve-log:" /etc/suricata/suricata.yaml; then
    print_warning "EVE logging configuration not found, please configure manually"
fi

# Update Suricata rules
print_message "Updating Suricata rule sets..."
suricata-update

# ============================================
# INSTALL WAZUH AGENT
# ============================================

print_message "Installing Wazuh Agent..."

# Add Wazuh repository
curl -s https://packages.wazuh.com/key/GPG-KEY-WAZUH | gpg --no-default-keyring --keyring gnupg-ring:/usr/share/keyrings/wazuh.gpg --import
chmod 644 /usr/share/keyrings/wazuh.gpg
echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" | tee /etc/apt/sources.list.d/wazuh.list

apt-get update -y

# Install agent with manager IP
WAZUH_MANAGER="$MANAGER_IP" apt-get install -y wazuh-agent

# Verify agent installation
if [ ! -f /var/ossec/bin/wazuh-control ]; then
    print_error "Wazuh Agent installation failed"
    exit 1
fi

print_message "Wazuh Agent installed successfully"

# ============================================
# CONFIGURE WAZUH AGENT
# ============================================

print_message "Configuring Wazuh Agent..."

# Configure log monitoring for Suricata
cat >> /var/ossec/etc/ossec.conf << 'EOF'

  <!-- Suricata EVE JSON Log Monitoring -->
  <localfile>
    <log_format>json</log_format>
    <location>/var/log/suricata/eve.json</location>
  </localfile>

EOF

# Enable and start Wazuh Agent
systemctl daemon-reload
systemctl enable wazuh-agent
systemctl start wazuh-agent

# Wait for agent to connect
print_message "Waiting for agent to connect to manager..."
sleep 5

# Check agent status
if systemctl is-active --quiet wazuh-agent; then
    print_message "Wazuh Agent is running"
else
    print_warning "Wazuh Agent may not be running properly"
fi

# ============================================
# START SURICATA
# ============================================

print_message "Starting Suricata..."

# Set network interface in systemd service
mkdir -p /etc/systemd/system/suricata.service.d
cat > /etc/systemd/system/suricata.service.d/override.conf << EOF
[Service]
Environment="OPTIONS=-i $INTERFACE"
EOF

systemctl daemon-reload
systemctl enable suricata
systemctl start suricata

# Wait for Suricata to start
sleep 5

# Check Suricata status
if systemctl is-active --quiet suricata; then
    print_message "Suricata is running on interface $INTERFACE"
else
    print_warning "Suricata may not be running properly"
fi

# ============================================
# VERIFY INSTALLATION
# ============================================

print_message "Verifying installation..."

echo ""
echo "Service Status:"
echo "==============="
systemctl status suricata --no-pager | grep "Active"
systemctl status wazuh-agent --no-pager | grep "Active"

# Check if eve.json is being created
if [ -f /var/log/suricata/eve.json ]; then
    print_message "Suricata EVE log file exists"
    LOG_SIZE=$(du -h /var/log/suricata/eve.json | cut -f1)
    echo "  Log size: $LOG_SIZE"
else
    print_warning "EVE log file not yet created"
fi

# ============================================
# POST-INSTALLATION INFO
# ============================================

cat > /root/agent-installation-info.txt << EOF
Cyber Converge - Agent Installation Information
================================================
Installation Date: $(date)
Wazuh Manager IP: $MANAGER_IP
Network Interface: $INTERFACE
Hostname: $(hostname)

Installed Components:
- Suricata NIDS: $(suricata --version | head -n1)
- Wazuh Agent: $(cat /var/ossec/etc/client.keys | wc -l) agent(s) configured

Configuration Files:
- Suricata: /etc/suricata/suricata.yaml
- Wazuh Agent: /var/ossec/etc/ossec.conf
- Custom Rules: /etc/suricata/rules/custom-rules.rules

Log Files:
- Suricata EVE: /var/log/suricata/eve.json
- Suricata Fast: /var/log/suricata/fast.log
- Wazuh Agent: /var/ossec/logs/ossec.log

Next Steps:
1. Deploy custom Suricata rules to /etc/suricata/rules/
2. Update suricata.yaml to include custom-rules.rules
3. Restart Suricata: systemctl restart suricata
4. Check agent status on manager dashboard
5. Test detection with port scan: nmap -p- <this_host_ip>

Useful Commands:
- Check Suricata: systemctl status suricata
- Check Agent: systemctl status wazuh-agent
- View live logs: tail -f /var/log/suricata/eve.json
- Restart Suricata: systemctl restart suricata
- Test Suricata config: suricata -T -c /etc/suricata/suricata.yaml
EOF

echo ""
print_message "Installation complete!"
echo ""
echo "Installation info saved to: /root/agent-installation-info.txt"
echo ""
print_warning "Next Steps:"
echo "1. Deploy custom Suricata rules from the configs/suricata/ directory"
echo "2. Verify agent appears in Wazuh Manager dashboard"
echo "3. Test with: nmap -p 1-100 $(hostname -I | awk '{print $1}')"
echo ""

exit 0
