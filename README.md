# Cyber Converge: SIEM Integration with IDS

[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Wazuh](https://img.shields.io/badge/Wazuh-4.x-blue)](https://wazuh.com)
[![Suricata](https://img.shields.io/badge/Suricata-7.0.3-orange)](https://suricata.io)

> **Comprehensive Security Monitoring System** combining Network-based Intrusion Detection (NIDS) and Security Information and Event Management (SIEM) for real-time threat detection and automated response.

## 📋 Project Overview

**Cyber Converge** is an integrated intrusion detection and security monitoring system that combines:
- **Suricata** (Network Intrusion Detection System - NIDS)
- **Wazuh** (Security Information and Event Management - SIEM & Host-based IDS)

This project demonstrates a practical, cost-effective approach to cybersecurity monitoring using entirely open-source tools, suitable for small organizations, academic institutions, and security researchers.

### Key Features

- ✅ **Real-time Network Traffic Monitoring** via Suricata
- ✅ **Host-based Intrusion Detection** via Wazuh Agent
- ✅ **Centralized Log Collection & Correlation**
- ✅ **85 Custom Suricata Detection Rules** covering:
  - Port scanning (Aggressive, Stealth, NULL, FIN, XMAS, ACK scans)
  - Brute force attacks (SSH, FTP, RDP, HTTP, SMTP, MySQL, VNC)
  - Web application attacks (SQL injection, XSS, directory traversal, LFI/RFI)
  - Malware and botnet detection
  - Data exfiltration attempts
  - Network anomalies and DoS attacks
- ✅ **Automated Email Alerts** for critical security events
- ✅ **Active Response Mechanism** with automatic IP blocking
- ✅ **Web Dashboard** for visualization and analysis

## 🏗️ Architecture

```
┌─────────────────┐
│  Network Layer  │  ← Malicious/Benign Traffic
└────────┬────────┘
         │
┌────────▼────────┐
│    Suricata     │  ← Detection Layer (NIDS)
│   (7.0.3)       │
└────────┬────────┘
         │ EVE JSON Logs
┌────────▼────────┐
│  Wazuh Agent    │  ← Collection Layer
└────────┬────────┘
         │
┌────────▼────────┐
│ Wazuh Manager   │  ← Correlation & Analysis
│  + Indexer      │
└────────┬────────┘
         │
    ┌────┴────┐
    │         │
┌───▼───┐ ┌──▼────────┐
│Dashboard│ │Email Alerts│
└────────┘ └──┬────────┘
              │
         ┌────▼─────┐
         │ Firewall │  ← Active Response
         │ (iptables)│
         └──────────┘
```

## 🛠️ Technology Stack

| Component | Technology | Version |
|-----------|------------|---------|
| **Operating System** | Ubuntu | 24.04 |
| **NIDS** | Suricata | 7.0.3 |
| **SIEM/HIDS** | Wazuh | 4.x |
| **Email Server** | Postfix | Latest |
| **Firewall** | iptables | Built-in |

## 📦 Installation

### Prerequisites

- Ubuntu 24.04 (or compatible Linux distribution)
- Minimum 4GB RAM, 2 CPU cores
- Network interface for packet capture
- SMTP server access (e.g., Gmail) for email alerts

### Quick Start

```bash
# 1. Clone the repository
git clone https://github.com/ABCart-group/cyber-converge.git
cd cyber-converge

# 2. Install Wazuh Manager (on server)
sudo bash scripts/setup/install-wazuh.sh

# 3. Install Wazuh Agent + Suricata (on monitored host)
sudo bash scripts/setup/install-suricata.sh

# 4. Configure email alerts
sudo bash scripts/setup/configure-email.sh

# 5. Deploy custom rules
sudo cp configs/suricata/custom-rules.rules /etc/suricata/rules/
sudo cp configs/wazuh/custom-rules.xml /var/ossec/etc/rules/
sudo systemctl restart wazuh-manager
sudo systemctl restart suricata
```


## 🔍 Detection Capabilities

### Port Scanning Detection
- Horizontal and vertical port scans
- Stealth scans (SYN, NULL, FIN, XMAS, ACK)
- Aggressive reconnaissance

### Attack Detection
- **Brute Force**: SSH, FTP, RDP, HTTP Auth, SMTP, MySQL, VNC
- **Web Attacks**: SQL injection, XSS, directory traversal, LFI/RFI, XXE, SSTI
- **Malware**: Executable downloads, known malware signatures, backdoor beacons
- **Data Exfiltration**: DNS tunneling, large uploads, ICMP tunneling

### Network Anomalies
- ICMP/SYN/UDP flood attacks
- Fragmented packet floods
- Protocol violations
- Non-standard port usage

## 📊 Testing Results

The system was evaluated through comprehensive testing:

- ✅ **Functional Testing**: All core features operational
- ✅ **Detection Accuracy**: Successfully identified port scans, brute force, and web attacks
- ✅ **Email Alerts**: Delivered within seconds of critical events
- ✅ **Active Response**: Automatically blocked malicious IPs
- ✅ **Performance**: Stable under moderate traffic loads

## 🎯 Use Cases

1. **Educational Institutions**: Cost-effective security monitoring for campus networks
2. **Small Organizations**: Enterprise-grade security without licensing costs
3. **Security Research**: Testbed for intrusion detection research
4. **Cybersecurity Training**: Hands-on experience with IDS/SIEM systems

## 📖 Documentation

For detailed information, please refer to:
- [Full Project Report](docs/Final_Project_Report.pdf)
- [Architecture Documentation](docs/architecture/)
- [Configuration Guide](docs/configuration-guide.md)
- [Testing Documentation](docs/testing/)

## 🚀 Future Enhancements

- [ ] Integration with threat intelligence feeds (AlienVault OTX, AbuseIPDB)
- [ ] Machine learning-based anomaly detection
- [ ] High availability clustering for Wazuh Manager
- [ ] Cloud and container monitoring support
- [ ] Advanced dashboard customization
- [ ] Mobile application for alert management

##  Author

- **Md. Alif** 

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

## 🙏 Acknowledgments

- Wazuh Community for excellent documentation
- Suricata Project for powerful NIDS capabilities
- Our supervisor and department for guidance and support

## 📧 Contact

For questions or collaboration:
- Email: [alif1998.md@.com]
- Project Link: [https://github.com/ABCart-group/cyber-converge.git]

---

**⭐ If you find this project useful, please consider giving it a star!**
