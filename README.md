# Bug Bounty Automation

A modern automation repository for installing bug bounty tools on a fresh Debian/Ubuntu host. This project is designed to provision a new VM or VPS with essential bug bounty reconnaissance and scanning tools safely and reproducibly.

## What this repo contains

- `bug-bounty-automation-installer.sh` — a redesigned bug bounty automation installer script with improved structure, error handling, and modern Go tooling.
- `README.md` — documentation for usage and setup.
- `LICENSE` — MIT license.

## 🚀 Why this is different

This version is intentionally rewritten to be:

- modular and maintainable
- root-safe with explicit checks
- idempotent when possible
- designed for a fresh install environment
- visually clean with a professional banner and progress messages

## 💻 Usage

1. Review the script before running it.
2. Copy it to a fresh Debian/Ubuntu VM or new VPS.
3. Run as root:

```bash
sudo bash bug-bounty-automations-installer.sh
```

> Note: This script uses `apt-get`, `pip3`, and `go install`. It is tailored for clean systems and will not overwrite your existing tool setup.

## ⚙️ What it installs

- Base packages: `git`, `curl`, `wget`, `python3`, `pip3`, `build-essential`, `ruby-full`, `dnsutils`, and more.
- Go runtime and Go-based tooling.
- Python utilities via `pip3`.
- Security tools such as `naabu`, `subfinder`, `assetfinder`, `httpx`, `gau`, `dalfox`, and more.
- Cloned repositories for tools that require manual build or install steps.

## 🧠 Important notes

- Do not run this on a production machine.
- Use a fresh VM or disposable environment.
- Review every step before executing.
- Do not commit API keys or secrets.

## 📄 License

This project is licensed under the MIT License. See `LICENSE` for details.
