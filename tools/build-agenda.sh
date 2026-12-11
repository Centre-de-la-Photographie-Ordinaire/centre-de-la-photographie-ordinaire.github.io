#!/usr/bin/env bash
# build-agenda.sh — prépare les affiches de la page /agenda/
#
#   usage : tools/build-agenda.sh [DOSSIER_SOURCE]
#           tools/build-agenda.sh --sans-pdf
#           tools/build-agenda.sh --sans-pdf [DOSSIER_SOURCE]
#
# Sans argument : régénère les trois affiches A2 de la page (avec leur PDF
# téléchargeable), comme avant.
#
# --sans-pdf : régénère les IMAGES SEULES des entrées qui n'ont pas d'affiche
# téléchargeable — les archives (affiches d'anciennes expositions) et les
# expositions 2026-2027. Aucun PDF n'est lu ni écrit : le mode ne touche pas
# à static/images/documents/agenda/.
#
# Le mode par défaut prépare aussi les ATELIERS (cpo-7zx.3) : leurs deux PDF
# sont copiés tels quels dans static/images/documents/agenda/ et leur première
# page est rendue en vignette/affiche 600 et 1000 px.
#
# Les visuels d'atelier sont rendus par GHOSTSCRIPT, pas par convert : la
# première page d'un flyer contient des images CMJN à masque 1 bit, et le
# décodeur PDF d'ImageMagick les empile en un voile noir (atelier-gratuit
# sortait à 28 % de pixels noirs, 87 % sur la ligne médiane — cpo-rog.1).
# gs -sDEVICE=png16m rend la page correctement ; convert ne fait plus que
# redimensionner et compresser le PNG intermédiaire.
#
# Pour chaque affiche on produit deux JPEG :
#   static/images/agenda/<slug>-600.jpg    vignette (rangée et repliée)
#   static/images/agenda/<slug>-1000.jpg   affiche du panneau modal
#
# Les sources pèsent 2,5 à 41 Mo et les PDF jusqu'à ~3 Mo : rien de tout ça ne
# part tel quel dans une page. Cible : vignette < 150 ko, panneau < 400 ko.
#
# Les deux tables ci-dessous sont la seule liste des entrées. Une source
# absente fait échouer le script : il ne faut pas qu'une image manquante passe
# silencieusement (page vide, alt sans image).
set -euo pipefail

MODE=avec-pdf
if [ "${1:-}" = "--sans-pdf" ]; then
  MODE=sans-pdf
  shift
fi

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
IMG="$ROOT/static/images/agenda"
DOC="$ROOT/static/images/documents/agenda"

FICHIERS="/home/alx/org/projects/professional/commundesmortels/fichiers"
SRC_A2="${1:-/home/alx/org/projects/professional/commundesmortels/page agenda}"
# Les visuels/jpg des affiches A2 ont été archivés hors du dossier « page agenda »
# (seuls y restent des .txt) : sans argument, ce dossier n'est pas une source.
# On garde la valeur pour le message, mais [ -d ] tranche : absente ou sans les
# affiches attendues, l'étape A2 est sautée (cpo-rog.1) au lieu de faire échouer
# tout le script, ateliers compris.
a2_disponible() {
  [ -d "$SRC_A2" ] || return 1
  local spec slug jpg pdf
  for spec in "${AFFICHES[@]}"; do
    IFS='|' read -r slug jpg pdf <<<"$spec"
    [ -f "$SRC_A2/$jpg" ] || return 1
  done
  return 0
}
SRC_ARCHIVES="$FICHIERS/archives affiches"
SRC_EXPOS="$FICHIERS/6 affiches"
SRC_MEUBLE="/home/alx/Downloads"
SRC_ATELIERS="$FICHIERS/pdf_expo"
# flyer corrigé de l'atelier gratuit, posé à la racine de $FICHIERS (cpo-rog.1)
SRC_FLYER_OK="$FICHIERS"

# slug | fichier image source | fichier pdf source  (affiches A2 de la page)
# ("C'est une femme" 2026 est terminée : sortie de l'agenda le 14/11/2026,
#  cpo-7zx.2 — son affiche vit dans les archives, slug archives-cest-une-femme)
AFFICHES=(
  "maison-et-jardin|affiche maison et jardin.jpg|affiche maison et jardin.pdf"
  "chien-et-chat|affiche chien et chat.jpg|affiche chien et chat.pdf"
)

# dossier | slug | fichier pdf source  (ateliers : pdf copié + page 1 en images)
ATELIERS=(
  # flyer_ok_atelier.pdf : version corrigée fournie le 2026-12-10, à la racine
  # de $FICHIERS et non dans pdf_expo (l'ancien atelier.pdf donnait un visuel
  # noir, cpo-rog.1)
  "$SRC_FLYER_OK|atelier-gratuit|flyer_ok_atelier.pdf"
  "$SRC_ATELIERS|atelier-bicentenaire|atelier bicentenaire gratuit.pdf"
)

# dossier | slug | fichier image source  (images seules, pas de PDF)
SANS_PDF=(
  "$SRC_MEUBLE|meuble-de-tri|meuble de tri agenda.jpg"
  # --- archives : les affiches des expositions passées, atelier Galerie Kloug
  "$SRC_ARCHIVES|archives-la-berlue|la berlue.jpg"
  "$SRC_ARCHIVES|archives-cest-une-femme|c'est une femme.jpg"
  "$SRC_ARCHIVES|archives-coloriage-photographique|coloriage photographique.jpg"
  "$SRC_ARCHIVES|archives-expo-canine|expo canine.jpg"
  "$SRC_ARCHIVES|archives-ici-l-ombre|ici l'ombre.jpg"
  "$SRC_ARCHIVES|archives-photo-maton|photo maton.jpg"
  "$SRC_ARCHIVES|archives-point-de-rencontre|point de rencontre.jpg"
  # --- expositions 2026-2027 : affiche_1..3 sont déjà en ligne sous d'autres
  #     noms (affiche_1 = « C'est une femme »), seules 4, 5 et 6 sont nouvelles
  "$SRC_EXPOS|a-pied-ou-a-cheval|affiche_4.jpg"
  "$SRC_EXPOS|dommage|affiche_5.jpg"
  "$SRC_EXPOS|le-tour-du-monde-en-sous-marin|affiche_6.jpg"
)

JPEG_Q=82
# 1000 px suffit pour le panneau : il fait 26 rem de large au maximum.
LARGEURS=(600 1000)

mkdir -p "$IMG" "$DOC"

# convertit une source dans les deux largeurs et affiche le poids obtenu
#
# La vérification de la source est faite AVANT tout rm : sinon une source
# absente (machine sans le dossier « page agenda ») effacerait les fichiers
# déjà en ligne. Constaté en écrivant ce script.
verifier() {
  local slug="$1" fichier="$2" src="$3"
  [ -f "$src/$fichier" ] || { echo "image manquante : $src/$fichier" >&2; exit 1; }
}

effacer() {
  local slug="$1"
  rm -f "$IMG/${slug}-600.jpg" "$IMG/${slug}-1000.jpg" "$DOC/${slug}.pdf"
}

ecrire() {
  local slug="$1" fichier="$2" src="$3"
  for w in "${LARGEURS[@]}"; do
    # -colorspace sRGB : plusieurs archives sont en CMJN (affiches imprimées).
    # En CMJN le JPEG garde 4 plans et un sous-échantillonnage 2x2,1x1,1x1,1x1
    # que le décodeur de Hugo refuse au build (« unsupported JPEG feature:
    # luma/chroma subsampling ratio »). La conversion en sRGB règle les deux :
    # image web correcte ET build qui passe.
    convert "$src/$fichier" -auto-orient -strip -colorspace sRGB \
      -resize "${w}x>" \
      -sampling-factor 4:2:0 -quality "$JPEG_Q" -interlace Plane \
      "$IMG/${slug}-${w}.jpg"
  done
  printf '  %-34s %-32s vignette %6s  panneau %6s\n' \
    "$slug" "$fichier" \
    "$(du -h "$IMG/${slug}-600.jpg" | cut -f1)" \
    "$(du -h "$IMG/${slug}-1000.jpg" | cut -f1)"
}

if [ "$MODE" = avec-pdf ]; then
  # 1. toutes les sources d'abord : aucune suppression avant d'être sûr
  if a2_disponible; then
    for spec in "${AFFICHES[@]}"; do
      IFS='|' read -r slug jpg pdf <<<"$spec"
      verifier "$slug" "$jpg" "$SRC_A2"
      [ -f "$SRC_A2/$pdf" ] || { echo "pdf manquant : $SRC_A2/$pdf" >&2; exit 1; }
    done
  else
    echo "!! affiches A2 introuvables dans « $SRC_A2 » : étape A2 sautée, visuels et PDF existants conservés" >&2
  fi
  # 2. puis le nettoyage, explicite, fichier par fichier : un glob effacerait
  #    des PDF dont la source n'est pas sur cette machine.
  if a2_disponible; then
  for spec in "${AFFICHES[@]}"; do
    IFS='|' read -r slug _ _ <<<"$spec"
    effacer "$slug"
  done
  fi
  echo "== affiches A2 (avec PDF)"
  if a2_disponible; then
  for spec in "${AFFICHES[@]}"; do
    IFS='|' read -r slug jpg pdf <<<"$spec"
    ecrire "$slug" "$jpg" "$SRC_A2"
    cp "$SRC_A2/$pdf" "$DOC/${slug}.pdf"
    printf '  %-34s pdf %s\n' "$slug" "$(du -h "$DOC/${slug}.pdf" | cut -f1)"
  done
  fi
  # ateliers : le pdf est l'œuvre (copié tel quel) ; la première page sert de
  # visuel (vignette et affiche du panneau), rendue par ghostscript (voir
  # l'entête : convert seul sortait un visuel noir).
  echo "== ateliers (pdf + visuels page 1)"
  for spec in "${ATELIERS[@]}"; do
    IFS='|' read -r slug pdf <<<"$spec"
    IFS='|' read -r d slug pdf <<<"$spec"
    [ -f "$d/$pdf" ] || { echo "pdf manquant : $d/$pdf" >&2; exit 1; }
  done
  for spec in "${ATELIERS[@]}"; do
    IFS='|' read -r d slug pdf <<<"$spec"
    rm -f "$IMG/${slug}-600.jpg" "$IMG/${slug}-1000.jpg" "$DOC/${slug}.pdf"
    page1="$(mktemp -d)/${slug}-page1.png"
    gs -q -dNOPAUSE -dBATCH -dSAFER -sDEVICE=png16m -r150 \
      -dFirstPage=1 -dLastPage=1 -sOutputFile="$page1" "$d/$pdf"
    for w in "${LARGEURS[@]}"; do
      convert "$page1" -auto-orient -strip -colorspace sRGB -resize "${w}x>" \
        -sampling-factor 4:2:0 -quality "$JPEG_Q" -interlace Plane \
        "$IMG/${slug}-${w}.jpg"
    done
    rm -rf "$(dirname "$page1")"
    cp "$d/$pdf" "$DOC/${slug}.pdf"
    printf '  %-34s %-32s vignette %6s  panneau %6s  pdf %s\n' \
      "$slug" "$pdf" \
      "$(du -h "$IMG/${slug}-600.jpg" | cut -f1)" \
      "$(du -h "$IMG/${slug}-1000.jpg" | cut -f1)" \
      "$(du -h "$DOC/${slug}.pdf" | cut -f1)"
  done
  echo "== documents : $DOC ($(du -sh "$DOC" | cut -f1))"
else
  echo "== images seules (sans PDF) — les PDF existants ne sont pas touchés"
  for spec in "${SANS_PDF[@]}"; do
    IFS='|' read -r src slug jpg <<<"$spec"
    verifier "$slug" "$jpg" "$src"
    ecrire "$slug" "$jpg" "$src"
  done
fi

echo "== images : $IMG ($(du -sh "$IMG" | cut -f1))"
