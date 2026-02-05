# Contributing to Cyber Converge

Thank you for your interest in contributing to Cyber Converge! This document provides guidelines for contributing to this cybersecurity project.

## How to Contribute

### Reporting Issues

If you find a bug or have a suggestion:

1. **Check existing issues** to avoid duplicates
2. **Create a new issue** with:
   - Clear title and description
   - Steps to reproduce (for bugs)
   - Expected vs actual behavior
   - System information (OS, versions)
   - Relevant logs or screenshots

### Suggesting Enhancements

We welcome suggestions for:
- New detection rules
- Performance improvements
- Additional features
- Documentation improvements
- Testing scenarios

### Code Contributions

#### Getting Started

1. **Fork the repository**
2. **Clone your fork**:
   ```bash
   git clone https://github.com/ABCart-group/cyber-converge.git
   cd cyber-converge
   ```


#### Development Guidelines

**For Suricata Rules:**
- Follow Suricata rule syntax
- Test rules before submitting
- Provide clear rule descriptions
- Document false positive scenarios
- Include test cases

**For Wazuh Rules:**
- Use appropriate severity levels
- Follow Wazuh XML syntax
- Test correlation logic
- Document rule behavior
- Include test cases

**For Scripts:**
- Use clear variable names
- Add comments for complex logic
- Include error handling
- Test in isolated environment
- Follow bash best practices

**For Documentation:**
- Use clear, concise language
- Include code examples where helpful
- Add screenshots for UI changes
- Update table of contents
- Check for typos and formatting

#### Testing Your Changes

Before submitting:
1. Test in a lab environment
2. Verify no breaking changes
3. Check for false positives
4. Update documentation
5. Add/update test cases



Categories:
- `[Feature]` - New functionality
- `[Fix]` - Bug fixes
- `[Docs]` - Documentation changes
- `[Rules]` - Detection rule updates
- `[Config]` - Configuration changes
- `[Test]` - Testing additions/changes

#### Submitting Pull Requests

1. **Update your fork**:
   ```bash
   git fetch upstream
   git rebase upstream/main
   ```

2. **Push your changes**:
   ```bash
   git push origin feature/your-feature-name
   ```

3. **Create Pull Request** with:
   - Clear title and description
   - Link to related issues
   - Summary of changes
   - Testing performed
   - Screenshots (if applicable)

### Code Review Process

- Maintainers will review your PR
- Address feedback and questions
- Make requested changes
- Once approved, PR will be merged

## Development Setup

### Testing Environment

Set up a testing environment:
```bash
# Use VirtualBox or VMware
# Create 2 VMs:
# 1. Wazuh Manager
# 2. Monitored Host (Agent + Suricata)

# Snapshot VMs before testing
# Test changes in isolation
# Verify functionality
```

### Useful Commands

```bash
# Test Suricata rules
sudo suricata -T -c /etc/suricata/suricata.yaml

# Test Wazuh rules
sudo /var/ossec/bin/wazuh-logtest

# Check agent status
sudo /var/ossec/bin/agent_control -l

# View real-time logs
sudo tail -f /var/log/suricata/eve.json
sudo tail -f /var/ossec/logs/alerts/alerts.json
```

## Areas for Contribution

### High Priority
- [ ] Additional detection rules for emerging threats
- [ ] Performance optimization
- [ ] Enhanced documentation
- [ ] More test cases

### Medium Priority
- [ ] Dashboard customization templates
- [ ] Integration with threat intelligence feeds
- [ ] Automated testing scripts
- [ ] Installation automation improvements

### Low Priority
- [ ] UI/UX improvements
- [ ] Additional language support
- [ ] Plugin system development
- [ ] Mobile app development

## Recognition

Contributors will be:
- Listed in CONTRIBUTORS.md
- Acknowledged in release notes
- Credited in project documentation

## Questions?

- Open a GitHub issue
- Email the maintainers
- Join discussions

## Code of Conduct

### Our Standards

- Be respectful and inclusive
- Welcome diverse perspectives
- Focus on constructive feedback
- Maintain professional communication
- Prioritize project goals

### Unacceptable Behavior

- Harassment or discrimination
- Trolling or inflammatory comments
- Personal attacks
- Publishing private information
- Unethical security testing

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

Thank you for contributing to Cyber Converge! Your efforts help make cybersecurity more accessible to everyone.
