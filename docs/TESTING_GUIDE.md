# Testing Guide - Cyber Converge

This guide explains how to test the IDS-SIEM system and verify all components are working correctly.

## Pre-Test Checklist

- [ ] Wazuh Manager is running
- [ ] Wazuh Agent is connected and active
- [ ] Suricata is running on monitored host
- [ ] Email alerts are configured
- [ ] Active response is deployed

## Test Scenarios

### Test 1: Port Scan Detection

**Objective**: Verify Suricata detects port scanning

**Steps**:
```bash
# From another machine (or kali/parrot VM):
nmap -p 1-1000 <monitored_host_ip>

# Or more aggressive:
nmap -sS -p- <monitored_host_ip>
```

**Expected Results**:
- Alerts appear in `/var/log/suricata/eve.json`
- Alerts visible in Wazuh dashboard
- Rule IDs 1000001, 1000002, or 1000003 triggered
- Severity level 10 (RECON)

**Verification**:
```bash
# On monitored host:
sudo tail -f /var/log/suricata/eve.json | grep "alert"

# Check Wazuh dashboard:
# Filter: rule.id:(1000001 OR 1000002 OR 1000003)
```

---

### Test 2: SSH Brute Force Detection

**Objective**: Detect repeated SSH login attempts

**Steps**:
```bash
# Install hydra (if not installed)
sudo apt-get install hydra

# Run brute force (will fail, that's the point)
hydra -l testuser -P /usr/share/wordlists/rockyou.txt.gz ssh://<monitored_host_ip>
```

**Expected Results**:
- Rule ID 1000101 triggered
- Severity level 15 (CRITICAL)
- Email alert sent
- IP potentially blocked after threshold

**Verification**:
```bash
# Check for alerts
sudo grep "1000101" /var/ossec/logs/alerts/alerts.json

# Check if IP was blocked
sudo iptables -L INPUT -n | grep <attacker_ip>
```

---

### Test 3: Web Attack Detection (SQL Injection)

**Objective**: Detect SQL injection attempts

**Steps**:
```bash
# If you have a web server running on monitored host
curl "http://<monitored_host_ip>/page.php?id=1' OR '1'='1"
curl "http://<monitored_host_ip>/search?q=admin' UNION SELECT * FROM users--"
```

**Expected Results**:
- Rule IDs 1000201, 1000202, or 1000203 triggered
- Severity level 14 (HIGH)
- Alerts in dashboard under web_attack group

---

### Test 4: DNS Tunneling Detection

**Objective**: Detect suspicious DNS queries

**Steps**:
```bash
# Generate long DNS query (simulates tunneling)
dig aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa.example.com @8.8.8.8

# Or use dnscat2 for realistic test
```

**Expected Results**:
- Rule ID 1000401 triggered
- Severity level 12 (DATA EXFILTRATION)

---

### Test 5: Email Alert System

**Objective**: Verify email notifications work

**Steps**:
1. Trigger a critical alert (SSH brute force or DoS)
2. Wait up to 2 minutes
3. Check recipient email inbox

**Expected Results**:
- Email received with alert details
- Subject line contains alert severity
- Body includes: Source IP, Rule ID, Timestamp

**Manual Test**:
```bash
# Send test email directly
echo "Test from Cyber Converge" | mail -s "Test Alert" your-email@example.com
```

---

### Test 6: Active Response (IP Blocking)

**Objective**: Verify automatic IP blocking

**Steps**:
```bash
# From attacker machine, generate 3+ port scans in 60 seconds
for i in {1..5}; do nmap -p 80 <monitored_host_ip>; sleep 5; done
```

**Expected Results**:
- Rule 110300 triggered (repeated port scan)
- IP automatically blocked
- Entry in `/var/ossec/logs/active-responses.log`

**Verification**:
```bash
# On monitored host:
sudo tail -f /var/ossec/logs/active-responses.log

# Check iptables
sudo iptables -L INPUT -n -v

# You should see DROP rule for attacker IP
```

**Cleanup**:
```bash
# Unblock IP after testing
sudo iptables -D INPUT -s <attacker_ip> -j DROP
```

---

### Test 7: Malware Detection

**Objective**: Detect malicious file downloads

**Steps**:
```bash
# Download EICAR test file (harmless test malware)
wget http://www.eicar.org/download/eicar.com
```

**Expected Results**:
- Rule 1000301 may trigger (depends on Suricata rules)
- Alert for suspicious executable download

---

### Test 8: Dashboard Functionality

**Objective**: Verify Wazuh dashboard works

**Steps**:
1. Access `https://<manager_ip>`
2. Login with admin credentials
3. Navigate to Security Events
4. Apply filters: `data.suricata.eve.alert.signature:*`
5. Check various time ranges
6. Export alerts to CSV

**Expected Results**:
- All triggered alerts visible
- Filtering works correctly
- Charts and visualizations display data
- Export functionality works

---

### Test 9: Log Collection

**Objective**: Verify logs are being collected

**Steps**:
```bash
# Check Suricata logs
ls -lh /var/log/suricata/eve.json

# Check Wazuh agent logs
sudo tail /var/ossec/logs/ossec.log

# Check manager received logs
# In dashboard: filter by agent name
```

**Expected Results**:
- eve.json file is growing
- Agent shows as "Active" in dashboard
- Recent events visible in dashboard

---

## Performance Testing

### Load Test: Sustained Traffic

**Steps**:
```bash
# Generate continuous traffic
hping3 -S -p 80 --flood <monitored_host_ip>

# Or use Metasploit auxiliary scanner
```

**Monitor**:
```bash
# CPU usage
top

# Suricata performance
sudo suricatasc -c "dump-counters"

# Alert rate
watch -n 1 'tail -5 /var/log/suricata/fast.log'
```

---

## Automated Testing Script

Create `test-all.sh`:

```bash
#!/bin/bash

TARGET="MONITORED_HOST_IP"
echo "Running comprehensive tests against $TARGET"

echo "[1] Port scan test..."
nmap -p 1-100 $TARGET > /dev/null 2>&1
sleep 2

echo "[2] Stealth SYN scan..."
sudo nmap -sS -p 80,443 $TARGET > /dev/null 2>&1
sleep 2

echo "[3] NULL scan..."
sudo nmap -sN -p 22 $TARGET > /dev/null 2>&1
sleep 2

echo "[4] SQL injection test..."
curl "http://$TARGET/?id=1' OR '1'='1" > /dev/null 2>&1
sleep 2

echo "[5] XSS test..."
curl "http://$TARGET/?q=<script>alert(1)</script>" > /dev/null 2>&1
sleep 2

echo "Tests complete! Check Wazuh dashboard for alerts."
```

---

## Test Results Documentation

For each test, document:

| Test | Date | Result | Alert ID | Severity | Notes |
|------|------|--------|----------|----------|-------|
| Port Scan | 2025-02-02 | ✅ Pass | 1000001 | Level 10 | Detected in <1sec |
| SSH Brute Force | 2025-02-02 | ✅ Pass | 1000101 | Level 15 | Email received |
| SQL Injection | 2025-02-02 | ✅ Pass | 1000201 | Level 14 | Multiple variants |
| Active Response | 2025-02-02 | ✅ Pass | 110300 | Level 10 | IP blocked after 3 scans |

---

## Troubleshooting Failed Tests

### No Alerts Generated

**Possible Causes**:
1. Suricata not running
2. Rules not loaded
3. Network interface misconfigured

**Solutions**:
```bash
sudo systemctl status suricata
sudo suricata -T -c /etc/suricata/suricata.yaml
sudo tail -f /var/log/suricata/suricata.log
```

### Alerts Not in Wazuh

**Possible Causes**:
1. Agent not forwarding logs
2. Decoder issues
3. Rules not active

**Solutions**:
```bash
sudo systemctl status wazuh-agent
sudo /var/ossec/bin/wazuh-logtest  # Test decoder
sudo grep "suricata" /var/ossec/logs/ossec.log
```

### Email Not Received

**Check**:
```bash
# Postfix logs
sudo journalctl -u postfix -f

# Mail queue
mailq

# Wazuh email settings
sudo grep -A 10 "email_notification" /var/ossec/etc/ossec.conf
```

---

## Continuous Testing

Set up cron job for periodic testing:

```bash
# Add to crontab
0 */6 * * * /path/to/test-all.sh > /var/log/ids-test.log 2>&1
```

---

## Next Steps

After successful testing:
1. Document baseline performance
2. Tune detection thresholds
3. Add custom rules for your environment
4. Set up monitoring dashboards
5. Establish incident response procedures

---

**Remember**: Always test in a controlled environment before deploying to production!
