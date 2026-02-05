# Cyber Converge - Setup Guide

## Table of Contents
1. [System Requirements](#system-requirements)
2. [Pre-installation Checklist](#pre-installation-checklist)
3. [Installation Steps](#installation-steps)
4. [Configuration](#configuration)
5. [Verification](#verification)
6. [Troubleshooting](#troubleshooting)

## System Requirements

### Wazuh Manager Server
- **OS**: Ubuntu 24.04 LTS or compatible
- **RAM**: Minimum 4GB (8GB recommended)
- **CPU**: 2 cores minimum (4 cores recommended)
- **Disk**: 50GB minimum (100GB+ for production)
- **Network**: Static IP address

### Monitored Host (Wazuh Agent + Suricata)
- **OS**: Ubuntu 24.04 LTS
- **RAM**: Minimum 2GB (4GB recommended for Suricata)
- **CPU**: 2 cores minimum
- **Disk**: 20GB minimum
- **Network**: Interface for packet capture

## Pre-installation Checklist

- [ ] Root or sudo access on all systems
- [ ] Network connectivity between manager and agents
- [ ] Firewall rules configured:
  - Wazuh Manager: TCP 1514, 1515, 55000
  - Dashboard: TCP 443
- [ ] SMTP credentials for email alerts (Gmail app password recommended)
- [ ] Time synchronization (NTP) configured
- [ ] Updated package repositories: `sudo apt update`

## Installation Steps

### Step 1: Install Wazuh Manager

```bash
# On the Wazuh Manager server

# Download installation script
curl -sO https://packages.wazuh.com/4.x/wazuh-install.sh

# Install all-in-one (Manager + Indexer + Dashboard)
sudo bash wazuh-install.sh --all-in-one

# Save the generated admin password!
# Access dashboard at: https://YOUR_SERVER_IP
```

### Step 2: Install Wazuh Agent

```bash
# On the monitored host

# Download Wazuh agent package
wget https://packages.wazuh.com/4.x/apt/pool/main/w/wazuh-agent/wazuh-agent_4.x.x-1_amd64.deb

# Install agent
sudo dpkg -i wazuh-agent_4.x.x-1_amd64.deb

# Configure manager IP
sudo nano /var/ossec/etc/ossec.conf
# Update <address> to your Wazuh Manager IP

# Start agent
sudo systemctl start wazuh-agent
sudo systemctl enable wazuh-agent
```

### Step 3: Install Suricata

```bash
# On the monitored host

# Install Suricata
sudo apt-get update
sudo apt-get install suricata -y

# Verify installation
suricata --version

# Update rule sets
sudo suricata-update

# Configure network interface
sudo nano /etc/suricata/suricata.yaml
# Update 'af-packet' interface to your network interface (e.g., eth0)

# Enable EVE JSON output
# In suricata.yaml, ensure these settings:
outputs:
  - eve-log:
      enabled: yes
      filetype: regular
      filename: eve.json

# Start Suricata
sudo systemctl start suricata
sudo systemctl enable suricata
```

### Step 4: Configure Email Alerts

```bash
# Install Postfix
sudo apt-get install postfix mailutils -y
# Choose "Internet Site" during installation

# Configure Gmail relay
sudo nano /etc/postfix/main.cf

# Add these lines:
relayhost = [smtp.gmail.com]:587
smtp_sasl_auth_enable = yes
smtp_sasl_password_maps = hash:/etc/postfix/sasl_passwd
smtp_sasl_security_options = noanonymous
smtp_tls_CAfile = /etc/ssl/certs/ca-certificates.crt
smtp_use_tls = yes

# Create password file
sudo sh -c 'echo "[smtp.gmail.com]:587 YOUR_EMAIL:YOUR_APP_PASSWORD" > /etc/postfix/sasl_passwd'
sudo postmap /etc/postfix/sasl_passwd
sudo chmod 600 /etc/postfix/sasl_passwd /etc/postfix/sasl_passwd.db

# Restart Postfix
sudo systemctl restart postfix

# Test email
echo "Test email from Cyber Converge" | mail -s "Test" your-email@example.com
```

## Configuration

### Deploy Custom Suricata Rules

```bash
# Copy custom rules to Suricata directory
sudo cp configs/suricata/custom-rules.rules /etc/suricata/rules/

# Update suricata.yaml to include custom rules
sudo nano /etc/suricata/suricata.yaml

# Add under rule-files:
rule-files:
  - custom-rules.rules

# Test configuration
sudo suricata -T -c /etc/suricata/suricata.yaml

# Restart Suricata
sudo systemctl restart suricata
```

### Configure Wazuh to Monitor Suricata Logs

```bash
# Edit Wazuh Agent configuration
sudo nano /var/ossec/etc/ossec.conf

# Add this section:
<localfile>
  <log_format>json</log_format>
  <location>/var/log/suricata/eve.json</location>
</localfile>

# Restart agent
sudo systemctl restart wazuh-agent
```

### Deploy Custom Wazuh Rules

```bash
# On Wazuh Manager
sudo cp configs/wazuh/custom-rules.xml /var/ossec/etc/rules/

# Verify rules syntax
sudo /var/ossec/bin/wazuh-logtest

# Restart manager
sudo systemctl restart wazuh-manager
```

### Configure Active Response

```bash
# Copy active response script
sudo cp scripts/active-response/ip-block.sh /var/ossec/active-response/bin/
sudo chmod 750 /var/ossec/active-response/bin/ip-block.sh
sudo chown root:wazuh /var/ossec/active-response/bin/ip-block.sh

# Configure in ossec.conf (already included in custom configs)
# Restart manager
sudo systemctl restart wazuh-manager
```

## Verification

### Check Wazuh Agent Connection

```bash
# On Wazuh Manager
sudo /var/ossec/bin/agent_control -l

# Should show agent as "Active"
```

### Verify Suricata is Capturing Traffic

```bash
# Check Suricata logs
sudo tail -f /var/log/suricata/eve.json

# Generate test traffic (port scan from another machine)
# You should see alerts in eve.json
```

### Check Wazuh Dashboard

1. Access dashboard: `https://YOUR_MANAGER_IP`
2. Login with credentials
3. Navigate to "Security Events"
4. Filter for Suricata alerts: `data.suricata.eve.alert.signature`

### Test Email Alerts

```bash
# Trigger a critical alert (simulate port scan from another machine)
nmap -p- TARGET_IP

# Check email inbox for alert notification
```

### Test Active Response

```bash
# Generate repeated alerts from same IP
# After threshold is reached, check if IP is blocked:
sudo iptables -L -n | grep BLOCKED_IP
```

## Troubleshooting

### Wazuh Agent Not Connecting

```bash
# Check agent status
sudo systemctl status wazuh-agent

# Check logs
sudo tail -f /var/ossec/logs/ossec.log

# Verify manager IP in config
sudo cat /var/ossec/etc/ossec.conf | grep address

# Check firewall
sudo ufw status
```

### Suricata Not Generating Alerts

```bash
# Check Suricata status
sudo systemctl status suricata

# Check errors
sudo journalctl -u suricata -f

# Verify interface
sudo suricata --list-runmodes

# Test rules
sudo suricata -T -c /etc/suricata/suricata.yaml
```

### Email Alerts Not Working

```bash
# Test Postfix
sudo journalctl -u postfix -f

# Check mail queue
mailq

# Test SMTP connection
telnet smtp.gmail.com 587

# Verify credentials
sudo cat /etc/postfix/sasl_passwd
```

### Active Response Not Blocking IPs

```bash
# Check Wazuh logs for active response execution
sudo tail -f /var/ossec/logs/active-responses.log

# Verify script permissions
ls -la /var/ossec/active-response/bin/ip-block.sh

# Test script manually
sudo /var/ossec/active-response/bin/ip-block.sh add - 192.168.1.100 - -
```

## Additional Resources

- [Wazuh Documentation](https://documentation.wazuh.com/)
- [Suricata Documentation](https://suricata.readthedocs.io/)
- [Project Report](docs/Final_Project_Report.pdf)

## Support

For issues or questions:
- Check troubleshooting section above
- Review project documentation
- Open an issue on GitHub
- Contact project authors

---
**Last Updated**: February 2026
