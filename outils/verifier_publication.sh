#!/bin/bash
# Vérifie l'attestation d'une version publiée de Portulan (2026-12-15).
#
# Usage, à la racine du projet :   outils/verifier_publication.sh 2026.12.18
# Sans argument, la version est celle de outils/derniere_version.txt.
#
# GitHub produit l'attestation d'une version immuable peu après sa création : gh release verify, lancé aussitôt, a
# répondu « no attestations for tag » pour la 2026.12.16, puis réussi deux minutes plus tard. Ce script relance la
# vérification toutes les 10 secondes, 3 minutes au plus, tant que l'attestation manque; toute autre erreur l'arrête.
# Il ne modifie rien.

ici="$(cd "$(dirname "$0")" && pwd)"
version="${1:-$(cat "$ici/derniere_version.txt")}"
etiquette="v$version"
for essai in $(seq 1 18); do
  if sortie="$(gh release verify "$etiquette" --repo bibudem/portulan 2>&1)"; then
    echo "$sortie"
    echo "Attestation vérifiée : $etiquette (essai $essai)."
    exit 0
  fi
  if ! printf '%s' "$sortie" | grep -qi "no attestations"; then
    echo "$sortie"
    echo "Vérification impossible : voir le message de gh ci-dessus."
    exit 1
  fi
  echo "Essai $essai : attestation pas encore prête. Nouvel essai dans 10 secondes."
  sleep 10
done
echo "$sortie"
echo "Attestation introuvable après 3 minutes : vérifiez la version $etiquette sur GitHub."
exit 1
