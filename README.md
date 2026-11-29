# homelab

Homelab DevSecOps sur mini PC (Debian 13).

## Architecture
- Accès distant par VPN mesh (Tailscale), aucun port ouvert sur la box
- SSH durci, pare-feu `ufw`, `fail2ban`, mises à jour automatiques
- Audit Lynis : 65 → 68 (en cours d'amélioration)

## Infrastructure as Code
- `infra/github` : le dépôt GitHub décrit avec OpenTofu

## Prochaines étapes
Ansible, Docker + reverse proxy, supervision, pipeline CI/CD avec scans de sécurité.
