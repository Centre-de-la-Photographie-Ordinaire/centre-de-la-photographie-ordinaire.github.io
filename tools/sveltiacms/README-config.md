# config Sveltia — référence et justifications

> Doc destinée au client : `GUIDE-EDITEUR.md`, dans le même dossier.
> Authentification (décision, jetons, retrait d'un utilisateur) : `AUTH.md`.

`config.yml` ici est la **référence**. La copie **servie** est `static/admin/config.yml`,
et les deux doivent rester identiques :

```sh
cp -f tools/sveltiacms/config.yml static/admin/config.yml
```

Validée contre le schéma officiel (`unpkg.com/@sveltia/cms/schema/sveltia-cms.json`) :
0 erreur. Et vérifiée contre le contenu réel : les 23 expositions, champs
`nom`/`date`/`lieu`/`image`, toutes présentes dans la config, aucune clé inconnue.

## piège : les `summary` ne calculent rien

Une erreur signalée par le CMS au chargement (`The summary option refers to
expos.length, but no such field is defined`) : le `summary` d'une **collection**
n'accepte que des **valeurs de champ** (`{{title}}`, `{{date}}`, `{{dirname}}`…),
jamais d'expression. `{{expos.length}}` n'existe pas et n'existera jamais.
Le summary de collection a donc été retiré (le défaut, `title`, suffit) ; seul le
summary d'un **item de liste** est conservé, avec la syntaxe `{{fields.date}}`.

## les 4 décisions qui comptent

| décision | valeur | pourquoi |
|---|---|---|
| `repo` | **ce dépôt** (`.github.io`) | c'est la source de production, custom domain attaché ici (cpo-ckw) |
| `media_folder` | `/static/images` | **jamais `/static`** : `static/collection` compte 3 779 fichiers, `static/diaporama` 231 ; ils deviendraient des dossiers explorables et « All Assets » les parcourrait (cpo-rg1) |
| `public_folder` | `/images` | les chemins du contenu sont déjà `images/expositions/…`, servis depuis `/images/…` |
| `date` (expositions) | `widget: string` | le front matter contient `"2025"` **quoté** et `layouts/expositions/single.html` trie avec `sort . "date" "asc"`. Un `datetime` ou un `number` casserait le tri (cpo-nhf) |

Sortie : YAML, `indent_size: 2`, `indent_sequences: true`, `quote: double` —
c'est la forme des fichiers existants. Relire ce point avant de changer quoi que
ce soit : Sveltia réécrit le fichier entier à l'enregistrement, et une sortie
différente produirait un diff géant au premier save.

## ce qui n'est PAS dans le CMS, et pourquoi

- **collection** (3 779 fichiers) et `data/collection.json` (514 Ko, 92 % du
  contenu chargé au démarrage) : générés par `tools/import-collection.py`.
- **diaporama** : `static/index.html` + `static/diaporama/`, écrits par script.
  La racine du site est ce fichier ; aucune collection ne doit pouvoir l'écraser.
- **style.css, layouts/, hugo.toml, tools/** : code.

## liste noire — vérifiée dans l'UI (2026-12-08)

Ces points ne sont pas des intentions : ils ont été testés dans `/admin/` avec une
session authentifiée sur le vrai dépôt.

| à exclure | comment c'est garanti | vérifié |
|---|---|---|
| `static/collection` (3 779 fichiers) | hors `media_folder` | ✅ absent de l'asset library ; « All Assets » = 41 fichiers |
| `static/diaporama` (231) | idem | ✅ absent |
| `data/collection.json` | pas déclaré comme contenu | ✅ jamais listé |
| `static/style.css` | hors `media_folder` | ✅ recherche « style.css » → « No files found. » |
| `hugo.toml`, `layouts/`, `tools/` | idem | ✅ inatteignables |
| `content/agenda/index.md` | champ `body` en `readonly: true` | ✅ aucun bouton Save |

Chronométrage : l'asset library charge en **4 122 ms** pour 41 fichiers (localhost).
C'est le repère : si un jour ce nombre approche 3 800, c'est que la collection est
revenue dans le périmètre.

⚠️ Ne jamais élargir `media_folder` à `/static` : cela ferait passer 4 010 fichiers
supplémentaires dans le périmètre du CMS, pour un service rendu nul (le script
`tools/import-collection.py` doit rester le seul à écrire la collection).

## état des collections

| collection | état | suite |
|---|---|---|
| `expositions` | éditable | — |
| `agenda` | **lecture seule** (vérifié : pas de bouton Save) | ouvrir après cpo-092 (sortir les données vers `data/agenda.json`) |

`agenda` est en lecture seule parce que le corps est du HTML avec des panneaux
`<dialog>` dupliqués, des `srcset` et des ancres `#agenda-panneau-<slug>`. Éditer
ça depuis une UI casserait la page ; il faut d'abord sortir les données (cpo-092).

## authentification : jeton seul, aucune infrastructure

Voir `AUTH.md`. Décision : **personal access token (PAT) fine-grained**, émis par le
compte **`@alx`** et limité au seul dépôt
`Centre-de-la-Photographie-Ordinaire/centre-de-la-photographie-ordinaire.github.io`.
**Aucune** dépendance à Cloudflare, à un Worker ou à une GitHub App — c'est un choix
explicite, motivé par le refus d'ajouter un hébergement tiers à un site statique.

Conséquences assumées : un jeton `Contents: write` de longue durée, **partagé** par
les personnes qui éditent (les commits apparaissent sous `@alx`, pas sous l'auteur
réel). La révocation n'est pas un sujet : un seul jeton à remplacer (`AUTH.md` §6).
Le dépôt doit tout de même porter un ruleset anti-force-push sur `main`.

∅ Le bloc `backend:` de `config.yml` ne doit contenir **que** `name`, `repo`,
`branch`. Aucun `auth_type`, `base_url`. Vérifié.

⚠️ `static/admin/index.html` charge Sveltia **épinglé à une version**
(`@sveltia/cms@5.6.7`) : sans numéro, unpkg sert la dernière release à chaque
chargement, soit une mise à jour non maîtrisée d'un composant qui écrit dans le
dépôt. Pour monter de version : changer le numéro, rebuild, retester `/admin/`.
Voir `AUTH.md` §4.4.

## comportement du premier enregistrement (mesuré)

Un aller-retour réel (édition d'un champ `lieu`, save, commit `c58babac`) donne ce diff :

```diff
-title: Expositions
+title: "Expositions"                    # quote ajouté par output.yaml
-    lieu: "Lectoure (Gers)"
+    lieu: "Lectoure (Gers) — …"         # la modification
 ---                                     # ligne vide finale retirée
```

Rien d'autre : pas de réécriture, pas de réindentation, les 23 items et l'ordre des
clés sont conservés, `date: "2025"` reste une chaîne (tri intact), accents et
apostrophes préservés. Rebuild Hugo sur le fichier exact produit : succès.

Les deux écarts sont cosmétiques et acceptés. `quote: none` les supprimerait mais
dé-quoterait tous les champs existants au premier save — même bruit, autre endroit.

## test de bout en bout (procédure)

Ne jamais éprouver une sauvegarde sur `main` : elle partirait en production.
```sh
git checkout -b test/sveltia && sed -i 's/branch: main/branch: test\/sveltia/' static/admin/config.yml
git commit -am "test" && git push -u origin test/sveltia
# éditer dans /admin/, puis relire :
git fetch -q origin && git diff origin/main..origin/test/sveltia -- content/
# puis SUPPRIMER la branche et remettre branch: main
```

## chaîne de déploiement (mesurée)

Du commit à la visibilité sur https://www.centredelaphotographieordinaire.fr : **2 min 36 s**
(mesuré le 2026-12-08 par une sonde écrite dans `data/agenda.json`, puis retirée —
1 min 32 s pour le retrait). Détail : run Actions 42-50 s, deployment `github-pages`
créé 2 min après le commit, puis propagation du CDN. Le navigateur peut garder la
version précédente jusqu'à 10 minutes (`cache-control: max-age=600`).

Chaque push crée un deployment GitHub (`environment: github-pages`) avec une status
`success` et un `environment_url` : c'est ce que Sveltia lit pour afficher l'état,
sans configuration (`preview_context` par défaut = `backend`).

HTTPS est forcé sur le domaine depuis le 2026-12-08 (`https_enforced: true`) : `http://`
répond 301 vers `https://`. Sans cela, l'API annonçait une URL canonique en `http://`, et
le bouton « voir le site » du CMS pouvait donc pointer en clair.
