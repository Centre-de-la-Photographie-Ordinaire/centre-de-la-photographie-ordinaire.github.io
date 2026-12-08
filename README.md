# centre de la photographie ordinaire — site de production

**Source unique** du site https://www.centredelaphotographieordinaire.fr.

| | |
|---|---|
| ce dépôt | https://github.com/Centre-de-la-Photographie-Ordinaire/centre-de-la-photographie-ordinaire.github.io |
| sert sur | https://www.centredelaphotographieordinaire.fr/ (domaine custom attaché ici) |
| déploiement | push sur `main` → `.github/workflows/deploy.yml` |

Éditable directement. Il n'y a **plus de dépôt source en amont** : l'ancien
`website-draft`, qui servait de bac à sable et dont ce dépôt était recopié par
`tools/sync-staging.sh`, a été absorbé le 2026-12-08 (voir « historique »).
Le script de sync a été supprimé : ce qu'on écrit ici est ce qui est en ligne.

## construire

```sh
hugo build --minify --baseURL "https://www.centredelaphotographieordinaire.fr/"
hugo server            # dev, auto-reload, http://localhost:1313/
```

Hugo extended 0.159.0 (version utilisée par le workflow). `public/` est généré,
jamais versionné.

## ce qui est publié

Six pages, plus le diaporama à la racine : `objet`, `missions`, `agenda`,
`collection`, `expositions`, `contact`. La navbar (hamburger) ne propose que
celles-là. Le reste de `content/` (`residences`, `collecte`, `soutien`,
`fabrique`, `objet-archive`) existe mais n'est pas dans le menu.

La **racine** (`/`) est le diaporama vitrine : `static/index.html`, qui charge
`static/diaporama/`. Ce n'est pas une page Hugo ; `layouts/index.html` ne fait
que recopier le fichier statique pour éviter que Hugo écrive `public/index.html`.

## administration (Sveltia CMS)

Le contenu s'édite aussi depuis `/admin/` (Sveltia CMS, Git-based). Voir
`tools/sveltiacms/README-config.md` pour les chemins, la liste noire et le
comportement du premier enregistrement.

- `static/admin/config.yml` est la copie **servie** ; `tools/sveltiacms/config.yml`
  est la **référence**. Les deux doivent rester identiques :
  `cp -f tools/sveltiacms/config.yml static/admin/config.yml`.
- Éditable aujourd'hui : `expositions`. `agenda` est en lecture seule (son corps
  est du HTML avec panneaux `<dialog>`, `srcset` et ancres : à modéliser avant).
- **Ne pas sauvegarder sur `main` sans précaution** : un enregistrement commit
  puis déploie en production. Pour éprouver une modification, pointer la config
  sur une branche jetable (procédure dans `tools/sveltiacms/README-config.md`).

## fichiers générés (ne pas éditer à la main)

| quoi | par quel script |
|---|---|
| `data/collection.json` + `static/collection/` (3 779 fichiers) | `tools/import-collection.py` |
| `static/images/agenda/*.jpg` + `static/images/documents/agenda/*.pdf` | `tools/build-agenda.sh` |
| `static/diaporama/images/` | `tools/build-diaporama.sh` |

Les trois scripts lisent un répertoire de fichiers source **hors du dépôt**
(chemins absolus dans chaque script) et sont idempotents pour les deux derniers.
`hugo build` échoue volontairement si `data/collection.json` manque
(`layouts/partials/galerie.html`).

## déploiement

`main` → `.github/workflows/deploy.yml` : `hugo build` puis publication d'un
**artefact** Pages (`upload-pages-artifact` + `deploy-pages`). Il n'y a plus de
push force vers une branche `gh-pages`.

> historique. Le site a d'abord été servi depuis une branche `gh-pages` ; le
> workflow a été converti en artefact parce qu'un dépôt de ~120 Mo re-synchronisé
> à chaque commit restait bloqué en `syncing_files` (runs 42800936315 et
> 42804215437). La branche `gh-pages` de ce dépôt, devenue inutile, a été
> supprimée le 2026-12-08 après vérification (une sonde déployée par artefact est
> apparue sur le site alors que la branche n'avait pas bougé). Elle contenait une
> copie datée du site : ne pas s'y fier si elle réapparaît.

> ⚠️ L'API Pages de ce dépôt répond `status: errored` et `source: {branch:
> "gh-pages"}` alors que le déploiement réussit : ce sont des champs périmés,
> pas une panne. Se fier aux runs Actions et à l'environnement `github-pages`.
> Ne rien faire dépendre de `/pages/status`.

## historique

- **2026-12-08 — ce dépôt devient la source unique.** L'ancien `website-draft`
  (bac à sable, baseURL `/website-draft/`) alimentait ce dépôt via
  `tools/sync-staging.sh`, qui réécrivait `content/`, `layouts/`, `data/`,
  `static/` et `hugo.toml` à chaque passage. Absorbé ici : les trois scripts de
  génération, et la décision de ne pas reprendre les pages non publiées. Le dépôt
  `website-draft` est archivé ; sa page Pages a été dépubliée, donc
  `…/website-draft/` répond 404. Sa branche `gh-pages` n'est plus servie.
