# Cyber Converge - Project Structure

```
cyber-converge/
│
├── README.md                           # Main project documentation
├── LICENSE                             # MIT License
├── .gitignore                          # Git ignore rules
├── CONTRIBUTING.md                     # Contribution guidelines
├── QUICK_START.md                      # Quick installation guide
│
├── docs/                               # Documentation
│   ├── Final_Project_Report.docx      # Complete project report
│   ├── SETUP_GUIDE.md                 # Detailed setup instructions
│   ├── TESTING_GUIDE.md               # Testing procedures
│   └── architecture/                  # Architecture diagrams (add your diagrams here)
│
├── configs/                            # Configuration files
│   ├── wazuh/
│   │   ├── custom-rules.xml           # 85 Suricata detection rules mapped to severity levels
│   │   └── ossec.conf.example         # Wazuh Agent configuration template
│   │
│   ├── suricata/
│   │   ├── custom-rules.rules         # 85 custom Suricata detection rules
│   │   └── suricata.yaml.example      # Suricata configuration template
│   │
│   └── postfix/
│       └── main.cf.example            # Email server configuration
│
├── scripts/                            # Automation scripts
│   ├── setup/
│   │   ├── install-wazuh.sh          # Automated Wazuh Manager installation
│   │   ├── install-suricata.sh       # Automated Suricata + Agent installation
│   │   └── configure-email.sh        # Email alert configuration
│   │
│   └── active-response/
│       └── ip-block.sh                # Automatic IP blocking script
│
└── screenshots/                        # Project screenshots (add yours here)
    ├── dashboard.png
    ├── alerts.png
    └── testing-results.png
```

## File Descriptions

### Root Files

- **README.md**: Main project overview, features, and quick links
- **LICENSE**: MIT open-source license
- **.gitignore**: Prevents sensitive files from being committed
- **CONTRIBUTING.md**: Guidelines for contributing to the project
- **QUICK_START.md**: Fast installation guide (5 steps)

### Documentation (docs/)

- **Final_Project_Report.docx**: Your complete academic report
- **SETUP_GUIDE.md**: Step-by-step installation and configuration
- **TESTING_GUIDE.md**: Comprehensive testing procedures
- **architecture/**: Directory for system diagrams and visuals

### Configurations (configs/)

#### Wazuh
- **custom-rules.xml**: Severity classification rules (Level 1-15)
- **ossec.conf.example**: Agent configuration template

#### Suricata
- **custom-rules.rules**: All 85 detection rules organized by category:
  - Port scan detection (7 rules)
  - Brute force attacks (7 rules)
  - Web application attacks (22 rules)
  - Malware & botnet detection (8 rules)
  - Data exfiltration (7 rules)
  - Network anomalies (6 rules)
  - Protocol anomalies (6 rules)
  - Policy violations (6 rules)
  - Advanced threats (10 rules)
  - Reconnaissance (5 rules)
  - Demo rule (1 rule)

- **suricata.yaml.example**: Complete Suricata configuration

#### Postfix
- **main.cf.example**: Email server configuration for Gmail relay

### Scripts (scripts/)

#### Setup Scripts
- **install-wazuh.sh**: Fully automated Wazuh Manager installation
- **install-suricata.sh**: Automated Suricata and Wazuh Agent setup
- **configure-email.sh**: Interactive email configuration wizard

#### Active Response
- **ip-block.sh**: Automatically blocks malicious IPs using iptables

### Screenshots (screenshots/)

Add your own screenshots here:
- Dashboard views
- Alert examples
- Test results
- System architecture diagrams

## Usage

### For Developers
```bash
git clone https://github.com/ABCart-group/cyber-converge.git
cd cyber-converge
```

### For Quick Deployment
```bash
# On Wazuh Manager
sudo bash scripts/setup/install-wazuh.sh

# On Monitored Host
sudo bash scripts/setup/install-suricata.sh
```

### For Customization
1. Edit `configs/suricata/custom-rules.rules` for detection rules
2. Edit `configs/wazuh/custom-rules.xml` for severity mapping
3. Restart services: `sudo systemctl restart suricata wazuh-manager`

## Adding Your Own Content

### Screenshots
1. Take screenshots of your implementation
2. Add to `screenshots/` directory
3. Reference in README.md

### Architecture Diagrams
1. Create diagrams showing your system architecture
2. Add to `docs/architecture/`
3. Update README.md with diagram links

### Additional Documentation
Add any custom documentation to the `docs/` directory.

## File Permissions

Ensure scripts are executable:
```bash
chmod +x scripts/setup/*.sh
chmod +x scripts/active-response/*.sh
```

## Security Notes

- Never commit sensitive data (passwords, keys)
- Use `.example` files for configurations
- Keep `.gitignore` updated
- Review all files before pushing to public repository

## Maintenance

Keep your repository updated:
```bash
git add .
git commit -m "Description of changes"
git push origin main
```

---

**Total Files**: ~25 files
**Total Rules**: 85 custom Suricata detection rules
**Scripts**: 4 automation scripts
**Documentation**: 4 comprehensive guides
