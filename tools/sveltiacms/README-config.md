# config Sveltia — référence et justifications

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

## état des collections

| collection | état | suite |
|---|---|---|
| `expositions` | éditable | — |
| `agenda` | **lecture seule** | ouvrir après cpo-092 (sortir les données vers `data/agenda.json`) |

`agenda` est en lecture seule parce que le corps est du HTML avec des panneaux
`<dialog>` dupliqués, des `srcset` et des ancres `#agenda-panneau-<slug>`. Éditer
ça depuis une UI casserait la page ; il faut d'abord sortir les données (cpo-092).
