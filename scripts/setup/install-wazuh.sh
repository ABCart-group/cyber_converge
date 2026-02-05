#!/bin/bash

# Cyber Converge - Wazuh Manager Installation Script
# Author: Md. Alif
# Description: Automated installation of Wazuh Manager, Indexer, and Dashboard

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored messages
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

print_message "Starting Wazuh Manager Installation..."

# Update system
print_message "Updating system packages..."
apt-get update -y
apt-get upgrade -y

# Install required dependencies
print_message "Installing dependencies..."
apt-get install -y curl apt-transport-https lsb-release gnupg

# Download Wazuh installation script
print_message "Downloading Wazuh installation script..."
curl -sO https://packages.wazuh.com/4.x/wazuh-install.sh

# Make it executable
chmod +x wazuh-install.sh

# Install Wazuh (all-in-one: Manager + Indexer + Dashboard)
print_message "Installing Wazuh Manager, Indexer, and Dashboard..."
print_warning "This may take several minutes..."
./wazuh-install.sh --all-in-one

# Extract and save credentials
print_message "Saving Wazuh credentials..."
if [ -f wazuh-install-files.tar ]; then
    tar -xf wazuh-install-files.tar wazuh-install-files/wazuh-passwords.txt
    ADMIN_PASSWORD=$(grep "admin" wazuh-install-files/wazuh-passwords.txt | awk '{print $4}')
    
    echo "================================"
    echo "WAZUH INSTALLATION COMPLETE!"
    echo "================================"
    echo ""
    echo "Dashboard URL: https://$(hostname -I | awk '{print $1}')"
    echo "Username: admin"
    echo "Password: $ADMIN_PASSWORD"
    echo ""
    echo "IMPORTANT: Save these credentials securely!"
    echo "Full credentials saved in: wazuh-install-files/wazuh-passwords.txt"
    echo ""
else
    print_warning "Could not find credentials file. Check /var/log/ for installation logs."
fi

# Enable and start services
print_message "Ensuring all services are running..."
systemctl enable wazuh-manager
systemctl enable wazuh-indexer
systemctl enable wazuh-dashboard
systemctl start wazuh-manager
systemctl start wazuh-indexer
systemctl start wazuh-dashboard

# Wait for services to stabilize
print_message "Waiting for services to stabilize..."
sleep 10

# Check service status
print_message "Checking service status..."
systemctl status wazuh-manager --no-pager | grep "Active"
systemctl status wazuh-indexer --no-pager | grep "Active"
systemctl status wazuh-dashboard --no-pager | grep "Active"

# Configure firewall if UFW is active
if command -v ufw &> /dev/null && ufw status | grep -q "Status: active"; then
    print_message "Configuring firewall rules..."
    ufw allow 1514/tcp  # Wazuh agent communication
    ufw allow 1515/tcp  # Wazuh agent enrollment
    ufw allow 55000/tcp # Wazuh API
    ufw allow 443/tcp   # Wazuh Dashboard
    ufw reload
    print_message "Firewall rules configured"
fi

# Display next steps
echo ""
print_message "Installation complete! Next steps:"
echo "1. Access the dashboard at: https://$(hostname -I | awk '{print $1}')"
echo "2. Log in with username 'admin' and the password shown above"
echo "3. Install Wazuh Agent on monitored hosts"
echo "4. Configure custom rules and decoders"
echo ""
print_warning "Note: You may need to accept the self-signed certificate in your browser"

# Save installation info
cat > /root/wazuh-installation-info.txt << EOF
Wazuh Installation Information
================================
Installation Date: $(date)
Dashboard URL: https://$(hostname -I | awk '{print $1}')
Username: admin
Password: Check wazuh-install-files/wazuh-passwords.txt

Services:
- Wazuh Manager: Port 1514, 1515, 55000
- Wazuh Indexer: Port 9200
- Wazuh Dashboard: Port 443

Configuration Files:
- Manager: /var/ossec/etc/ossec.conf
- API: /var/ossec/api/configuration/api.yaml
- Dashboard: /etc/wazuh-dashboard/opensearch_dashboards.yml

Logs:
- Manager: /var/ossec/logs/ossec.log
- API: /var/ossec/logs/api.log
- Dashboard: /var/log/wazuh-dashboard/

Next Steps:
1. Deploy custom rules to /var/ossec/etc/rules/
2. Configure email alerts in ossec.conf
3. Install agents on monitored systems
EOF

print_message "Installation info saved to /root/wazuh-installation-info.txt"

exit 0
