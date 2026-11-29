# Authentification SSH par certificats (CA interne)

## Problème

Avec des clés SSH classiques, chaque serveur doit lister les clés publiques autorisées dans `~/.ssh/authorized_keys`. Cela pose trois problèmes :

- une clé n'expire jamais, donc une clé volée reste valable indéfiniment ;
- révoquer un accès oblige à nettoyer chaque serveur à la main ;
- les journaux ne disent pas *qui* s'est connecté, seulement quelle clé a été utilisée.

## Choix : une autorité de certification SSH (CA)

Au lieu de faire confiance à chaque clé, le serveur fait confiance à **une seule CA**. La CA signe les clés des utilisateurs avec une identité, une durée de validité et des restrictions.

| Clé statique | Certificat SSH |
|---|---|
| Valable indéfiniment | Expire automatiquement |
| Un `authorized_keys` par serveur | Une ligne de confiance par serveur |
| Pas d'identité dans les logs | Identité (`-I`) tracée dans les logs |
| Droits complets | Droits restreints (`-O`) |

## Mise en place

1. Création de la CA (clé ED25519 protégée par passphrase, stockée hors dépôt) :
   `ssh-keygen -t ed25519 -f ~/ssh-ca/ca_user_key`
2. Signature de la clé utilisateur :
   `ssh-keygen -s ~/ssh-ca/ca_user_key -I "bara-nuc" -n bara -V +1h ~/.ssh/id_ed25519.pub`
3. Confiance côté serveur, `/etc/ssh/sshd_config.d/10-ssh-ca.conf` :
   `TrustedUserCAKeys /etc/ssh/ca_user_key.pub`
4. Déploiement reproductible avec Ansible (`playbooks/ssh-ca.yml`) : seule la clé **publique** de la CA est versionnée. Résultat du second passage : `changed=0` (idempotence).

## Preuves

**Clé simple refusée, même clé certifiée acceptée** (journal `sshd`) :

```
Failed publickey for bara ... ED25519 SHA256:ebYAMe...
Accepted certificate ID "bara-nuc" (serial 0) signed by ED25519 CA SHA256:0GOx5u... via /etc/ssh/ca_user_key.pub
Accepted publickey for bara ... ED25519-CERT ... ID bara-nuc
```

**Expiration automatique** : un certificat dont la validité est passée est refusé alors que sa signature est correcte :

```
error: Certificate invalid: expired
Failed publickey for bara ... ED25519-CERT ... ID bara-nuc (serial 0)
```

**Moindre privilège** : certificat limité au terminal, utilisable seulement depuis le LAN et Tailscale :

```
ssh-keygen -s ~/ssh-ca/ca_user_key -I "bara-pc" -n bara -V +1h \
  -O clear -O permit-pty \
  -O source-address=192.168.1.0/24,100.64.0.0/10 ~/.ssh/id_ed25519.pub
```

Utilisé depuis `localhost` (hors des plages autorisées), ce certificat est refusé.

## Ce que j'ai appris

- `ssh-keygen` recule le début de validité d'environ une minute pour tolérer les décalages d'horloge.
- Un certificat `-O clear -O permit-pty` interdit tunnels, agent forwarding et X11 ; il faut ajouter `-O permit-port-forwarding` si besoin.
- La clé privée de la CA ne doit jamais entrer dans le dépôt : elle permet de créer des accès à tout le parc.
- L'heure des serveurs doit être cohérente (fuseau, NTP) pour que les validités et les journaux soient fiables.

## Limites et suite

- La signature est manuelle : prochaine étape, `step-ca` pour émettre des certificats via SSO.
- Pas encore de liste de révocation (KRL) ni de certificats d'hôte (`@cert-authority`).
