# Security Policy

BioQuest is an educational mobile app. We take security seriously because learners and educators deserve safe software.

## Reporting a Vulnerability

Please **do not** report security vulnerabilities through public GitHub issues, discussions, or pull requests.

Instead, report privately using one of the following:

1. **Email:** [INSERT SECURITY EMAIL]  
2. **GitHub Security Advisories / Private Vulnerability Reporting (preferred when enabled):** Use the repository’s **Security** tab.

Include as much detail as possible:
- Vulnerability type and impact
- Affected versions/branches/commit hashes
- Steps to reproduce (PoC if available)
- Any relevant logs, screenshots, or configuration notes

## Response Targets

We aim to:
- **Acknowledge** within **72 hours**
- Provide a **triage update** within **7 days**
- Provide a **fix/mitigation plan** within **30 days** (severity-dependent)

## Supported Versions

We provide security updates for:
- The latest release on the default branch, and
- The most recent tagged release line (if applicable)

Older versions may not receive fixes.

## Coordinated Disclosure

We follow coordinated disclosure:
- Please give us time to investigate and patch before public disclosure.
- If you need a deadline for public disclosure, tell us upfront so we can coordinate.

## Security Hardening Notes (Recommended)

If BioQuest later includes online accounts/cloud sync:
- Enforce TLS (HTTPS) and certificate validation
- Avoid embedding secrets in the client
- Use short-lived tokens, rotate keys, and least-privilege access
- Validate all server-side inputs and authorization

