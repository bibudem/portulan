<picture>
  <source media="(prefers-color-scheme: dark)" srcset="logo/png/portulan-banniere-accueil-transparente-sombre.png">
  <img alt="Portulan : guidez vos notes, pilotez vos projets" src="logo/png/portulan-banniere-accueil-transparente.png">
</picture>

# Sécurité

## Signaler une faille

Signalez une faille de façon privée : onglet **Security** de ce répertoire, puis **Report a vulnerability**. Ne la décrivez pas dans un ticket public.

Indiquez la version de Portulan, le système (Windows ou macOS) et les étapes qui reproduisent le problème.

## Versions prises en charge

Seule la dernière version reçoit des corrections.

## Mesures en place

- **Versions signées** (depuis 2026.12.4) : la mise à jour depuis Obsidian vérifie d'abord la signature du manifeste de la version, faite avec une clé gardée dans la Secure Enclave des Mac du responsable du projet, puis l'empreinte du paquet. Un compte GitHub volé ne suffit pas à faire installer une version.
- **Versions immuables** : une version publiée ne peut plus être modifiée. GitHub en produit une attestation, vérifiable avec `gh release verify`.
- **Branche protégée** : la branche principale ne peut être ni supprimée ni réécrite.
- **Détection des secrets** : un envoi qui contient un mot de passe ou une clé est refusé.
- **Données d'équipe absentes** : les données de suivi sont dans le répertoire commun de chaque équipe, privé. Le contenu des notes de duo et des projets partagés y est chiffré.
