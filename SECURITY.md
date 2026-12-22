# Security Policy

**Owner / Security Contact:** Naman Harshwal — Developer & Manager (`@namanharshwal`)  
**Email:** `ethicalrobotics@gmail.com`  
**Copyright:** © 2026 Naman Harshwal, Developer & Manager. All rights reserved.

## Supported Versions

| Version | Security Updates |
|---|---|
| `2.1.x` (latest) | ✅ Supported |
| `< 2.1.0` | ❌ Upgrade to latest release |

## Reporting a Vulnerability (Private Disclosure)

Please **do not** open a public GitHub issue for security vulnerabilities,
credential leaks, or exploit reports.

Report privately via:
1. **GitHub Private Vulnerability Reporting** (Security tab → *Report a vulnerability*) on the repository, or
2. **Email:** `ethicalrobotics@gmail.com` with subject `[SECURITY] nammy-cli: <short summary>`.

Include:
- Affected version (`nammy-cli --version`), OS, and Node.js version
- Steps to reproduce or minimal proof of concept
- Potential impact (secret exposure, command injection, safety-gate bypass, tamper, etc.)

The maintainer aims to acknowledge reports promptly and coordinate a fix before public disclosure.

## Verifying Release Integrity

Always install only from the official release channel (`https://github.com/namanharshwal/nammy-cli-releases`) and verify checksums before extracting archives manually:

```bash
# Linux / macOS
sha256sum -c SHA256SUMS.txt

# Windows PowerShell
Get-FileHash .\nammy-cli-dist.zip -Algorithm SHA256
```

Each built bundle also ships with `integrity.sig` (SHA-256 build manifest).

## Built-In Security Architecture

- **Local-first credentials:** API keys are read from environment variables or stored locally in `~/.nammy-cli/auth.json` with restrictive permissions (`0600`). Keys are never committed, transmitted to nammy-cli servers, or logged in audit trails.
- **No silent remote telemetry:** Conversations, tool logs, and workspace snapshots stay locally under `~/.nammy-cli/`.
- **Command & Desktop Safety Gates:** Destructive shell commands request confirmation outside explicit `/auto` mode; Skydive desktop control enforces a hard Safety Gate (passwords, payments, secrets, risky hotkeys), a 45 px mouse-move takeover auto-pause, and redacted audit logging.
- **CI Security Scan:** Automated checks scan source files for hardcoded secret patterns and enforce presence of `LICENSE`, `NOTICE`, `SECURITY.md`, and `CITATION.cff` on every push.
- **Code Ownership:** Protected by `.github/CODEOWNERS` (`* @namanharshwal`).

## Intellectual Property & Abuse Reports

To report unauthorized mirrors, stolen forks, tampered binaries, or copyright infringement, contact **Naman Harshwal, Developer & Manager** at `ethicalrobotics@gmail.com` with links and evidence.
