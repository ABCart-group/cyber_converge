#!/bin/bash

# Cyber Converge - Email Alert Configuration Script
# Author: Md. Alif
# Description: Configure Postfix for email alerts via Gmail

set -e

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

if [[ $EUID -ne 0 ]]; then
   print_error "This script must be run as root"
   exit 1
fi

print_message "Email Alert Configuration for Cyber Converge"
echo ""

# Get email configuration
read -p "Enter your Gmail address: " GMAIL_ADDRESS
read -sp "Enter your Gmail App Password (16 characters): " GMAIL_APP_PASSWORD
echo ""
read -p "Enter recipient email for alerts: " ALERT_EMAIL

if [ -z "$GMAIL_ADDRESS" ] || [ -z "$GMAIL_APP_PASSWORD" ] || [ -z "$ALERT_EMAIL" ]; then
    print_error "All fields are required"
    exit 1
fi

# ============================================
# INSTALL POSTFIX
# ============================================

print_message "Installing Postfix..."
apt-get update -y
DEBIAN_FRONTEND=noninteractive apt-get install -y postfix mailutils

# ============================================
# CONFIGURE POSTFIX
# ============================================

print_message "Configuring Postfix for Gmail relay..."

# Backup original configuration
if [ -f /etc/postfix/main.cf ]; then
    cp /etc/postfix/main.cf /etc/postfix/main.cf.backup
fi

# Update main.cf
cat > /etc/postfix/main.cf << EOF
# Basic Configuration
smtpd_banner = \$myhostname ESMTP \$mail_name (Ubuntu)
biff = no
append_dot_mydomain = no
readme_directory = no

# TLS parameters
smtpd_tls_cert_file=/etc/ssl/certs/ssl-cert-snakeoil.pem
smtpd_tls_key_file=/etc/ssl/private/ssl-cert-snakeoil.key
smtpd_use_tls=yes
smtpd_tls_session_cache_database = btree:\${data_directory}/smtpd_scache
smtp_tls_session_cache_database = btree:\${data_directory}/smtp_scache

# Network settings
myhostname = $(hostname)
alias_maps = hash:/etc/aliases
alias_database = hash:/etc/aliases
mydestination = \$myhostname, localhost.\$mydomain, localhost
mynetworks = 127.0.0.0/8 [::ffff:127.0.0.0]/104 [::1]/128
mailbox_size_limit = 0
recipient_delimiter = +
inet_interfaces = loopback-only
inet_protocols = all

# Gmail SMTP Relay Configuration
relayhost = [smtp.gmail.com]:587
smtp_sasl_auth_enable = yes
smtp_sasl_password_maps = hash:/etc/postfix/sasl_passwd
smtp_sasl_security_options = noanonymous
smtp_tls_CAfile = /etc/ssl/certs/ca-certificates.crt
smtp_use_tls = yes

# Additional settings
local_recipient_maps =
message_size_limit = 10240000
EOF

# ============================================
# CONFIGURE SASL PASSWORD
# ============================================

print_message "Configuring SMTP credentials..."

echo "[smtp.gmail.com]:587 $GMAIL_ADDRESS:$GMAIL_APP_PASSWORD" > /etc/postfix/sasl_passwd

# Generate hash database
postmap /etc/postfix/sasl_passwd

# Secure the files
chmod 600 /etc/postfix/sasl_passwd /etc/postfix/sasl_passwd.db
chown root:root /etc/postfix/sasl_passwd /etc/postfix/sasl_passwd.db

# ============================================
# CONFIGURE WAZUH EMAIL ALERTS
# ============================================

print_message "Configuring Wazuh email alerts..."

# Check if Wazuh is installed
if [ ! -d /var/ossec ]; then
    print_warning "Wazuh not found. Email configuration for Postfix is complete."
    print_warning "Configure Wazuh email alerts manually in /var/ossec/etc/ossec.conf"
else
    # Backup Wazuh config
    cp /var/ossec/etc/ossec.conf /var/ossec/etc/ossec.conf.backup

    # Add email configuration to ossec.conf if not present
    if ! grep -q "<email_notification>" /var/ossec/etc/ossec.conf; then
        sed -i "/<\/global>/i \  <email_notification>yes</email_notification>" /var/ossec/etc/ossec.conf
        sed -i "/<\/global>/i \  <email_to>$ALERT_EMAIL</email_to>" /var/ossec/etc/ossec.conf
        sed -i "/<\/global>/i \  <smtp_server>localhost</smtp_server>" /var/ossec/etc/ossec.conf
        sed -i "/<\/global>/i \  <email_from>$GMAIL_ADDRESS</email_from>" /var/ossec/etc/ossec.conf
        sed -i "/<\/global>/i \  <email_maxperhour>12</email_maxperhour>" /var/ossec/etc/ossec.conf
        
        print_message "Email alerts configured in Wazuh"
    else
        print_warning "Email configuration already exists in ossec.conf"
    fi
fi

# ============================================
# RESTART SERVICES
# ============================================

print_message "Restarting services..."
systemctl restart postfix

if [ -d /var/ossec ]; then
    systemctl restart wazuh-manager 2>/dev/null || true
fi

# ============================================
# TEST EMAIL
# ============================================

print_message "Testing email configuration..."
echo "This is a test email from Cyber Converge system at $(hostname)" | mail -s "Cyber Converge - Test Alert" "$ALERT_EMAIL"

if [ $? -eq 0 ]; then
    print_message "Test email sent successfully!"
    echo "Check your inbox at $ALERT_EMAIL"
else
    print_warning "Email may have failed. Check logs with: journalctl -u postfix -f"
fi

# ============================================
# SAVE CONFIGURATION INFO
# ============================================

cat > /root/email-configuration.txt << EOF
Email Alert Configuration
=========================
Date: $(date)

Configuration:
- Gmail Account: $GMAIL_ADDRESS
- Alert Recipient: $ALERT_EMAIL
- SMTP Server: smtp.gmail.com:587
- Postfix Config: /etc/postfix/main.cf
- SASL Credentials: /etc/postfix/sasl_passwd

Wazuh Configuration:
- Config File: /var/ossec/etc/ossec.conf
- Email From: $GMAIL_ADDRESS
- Email To: $ALERT_EMAIL
- Max Per Hour: 12

Testing:
- Send test email: echo "Test" | mail -s "Test" $ALERT_EMAIL
- Check mail queue: mailq
- Check logs: journalctl -u postfix -f
- Check Wazuh logs: tail -f /var/ossec/logs/ossec.log

Important Notes:
- Gmail App Password is stored in /etc/postfix/sasl_passwd (secure file)
- Email alerts are triggered for level 12+ events
- Modify alert levels in /var/ossec/etc/ossec.conf if needed
EOF

print_message "Configuration saved to /root/email-configuration.txt"

echo ""
print_message "Email configuration complete!"
echo ""
print_warning "Important Notes:"
echo "1. Check $ALERT_EMAIL for test email"
echo "2. Gmail may delay first email (spam check)"
echo "3. Wazuh will send alerts for level 12+ events"
echo "4. Adjust alert levels in Wazuh custom rules as needed"
echo ""

exit 0
