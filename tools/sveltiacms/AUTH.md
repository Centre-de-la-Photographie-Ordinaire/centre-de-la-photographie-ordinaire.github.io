# authentification de `/admin/` — décision et procédure

> Doc pour l'agence et pour le client. Guide utilisateur : `GUIDE-EDITEUR.md`.
> Config de référence : `config.yml`. Contexte : cpo-cka, epic cpo-io9.

## 1. la décision : jeton d'accès (PAT), et rien d'autre

**Le Centre remet à chaque personne qui doit éditer un *personal access token*
GitHub. Cette personne le colle dans `/admin/` une fois ; son navigateur le
retient. Il n'y a aucun serveur d'authentification, aucun Worker, aucun compte
tiers, aucune application OAuth.**

Ce choix est volontairement le plus simple possible, et il faut assumer en
contrepartie deux conséquences, qui sont traitées plus bas et non cachées :

1. **le jeton est un secret à durée longue** → §4 (portée) et §6 (retrait) ;
2. **une machine doit créer le jeton** → §3 (qui, concrètement, le fabrique).

Toutes les autres méthodes de Sveltia ont été écartées, pour mémoire :

| méthode écartée | pourquoi |
|---|---|
| Sveltia CMS Additions | exige un Worker Cloudflare + une GitHub App : une dépendance d'hébergement de plus pour un site statique |
| GitHub App + Sveltia CMS Authenticator | idem (Worker Cloudflare), et exige un compte GitHub pour l'utilisateur |
| PKCE / code d'autorisation | PKCE non implémenté (GitHub a gelé le projet) ; le code d'autorisation exige un serveur OAuth |

Ce qui **n'existe pas** dans ce dépôt, et ne doit pas y apparaître : `auth_type`,
`base_url`, `sites:` dans le bloc `backend:` de `config.yml`. Vérifié : aucune de
ces clés n'est présente. `backend:` ne contient que `name`, `repo`, `branch`.

## 2. ce que l'utilisateur fait, en tout et pour tout

1. Ouvrir `https://www.centredelaphotographieordinaire.fr/admin/`.
2. Cliquer sur **Sign In with Token** (le libellé exact de Sveltia est
   « Sign In Using Access Token »).
3. Coller le jeton reçu. **Une seule fois.**

Le jeton est stocké dans le `localStorage` du navigateur et réutilisé ensuite.
Il n'y a **pas d'expiration côté navigateur** : ni déconnexion automatique, ni
« mot de passe oublié ». C'est la raison pour laquelle le §6 existe.

⚠️ Le jeton ne fonctionne que pour **ce dépôt**. Il ne donne accès à aucun autre
projet, et il ne permet pas de se connecter à GitHub en tant que la personne.

## 3. le jeton — décision : compte `@alx`, portée limitée à ce seul dépôt

**Décision (2026-12-08)** : le jeton est émis par le compte GitHub **`@alx`**, et il
est limité au dépôt
`Centre-de-la-Photographie-Ordinaire/centre-de-la-photographie-ordinaire.github.io`.
C'est l'option A ci-dessous. La révocation n'est pas un sujet (voir §6).

Pourquoi ce choix est cohérent ici : le Centre n'a pas de compte GitHub et n'en
veut pas ; un compte « machine » (option B) ou un compte par personne (option C)
auraient chacun ajouté une charge d'administration dont personne n'a besoin pour
un site édité par une poignée de gens connus.

Ce qu'il faut assumer, et qui reste vrai : **toutes les personnes qui éditent
partagent ce jeton**. L'historique GitHub montre donc les commits sous `@alx`, et
non sous le nom de la personne qui a cliqué sur *Save*. Si un jour il faut un audit
nominatif, c'est l'option C qu'il faudra, pas un réglage.

Les deux autres schémas sont conservés ci-dessous pour mémoire — ils ne sont pas
retenus, mais la comparaison explique la décision.

### option A — RETENUE : jeton émis par `@alx`

Le jeton est créé depuis le compte `@alx`, avec **accès à ce seul dépôt**, et
transmis par un canal sûr (gestionnaire de mots de passe partagé, remise en main
propre — jamais par courriel en clair).

- ✅ zéro compte à créer pour le Centre ;
- ✅ une seule révocation à gérer, et elle est triviale (§6) ;
- ❌ l'audit GitHub montre les actions de `@alx`, et toutes les personnes
  partagent le même jeton : impossible de savoir qui a fait quoi.

### option B — écartée : un compte GitHub « machine » du Centre

Un compte neutre (`cpo-editeur`), émis depuis le Centre.
✅ le jeton appartient au Centre ; ❌ un compte de plus à administrer, et la 2FA
partagée à organiser — pour un gain qui ne se matérialise qu'au moment où
l'agence disparaît du projet.

### option C — écartée : un compte GitHub par personne

✅ audit nominatif et révocation individuelle ; ❌ des comptes GitHub imposés aux
gens du Centre, exactement ce que la tâche voulait éviter.

### procédure exacte (identique pour A, B, C)

1. GitHub → **Settings → Developer settings → Personal access tokens →
   Fine-grained tokens → Generate new token**.
2. **Resource owner** : `@alx` (le compte qui émet le jeton, cf. §3).
3. **Repository access** : *Only select repositories* → **uniquement**
   `centre-de-la-photographie-ordinaire.github.io`.
   Jamais *All repositories*.
4. **Repository permissions** — le minimum, vérifié contre la doc Sveltia :
   | permission | accès | pourquoi |
   |---|---|---|
   | **Contents** | Read and write | lire et commiter les entrées et les médias |
   | **Metadata** | Read-only | ajouté automatiquement, obligatoire |
   | **Pull requests** | Read and write | **seulement** si le workflow éditorial est adopté |
   Rien d'autre. Pas de `Workflows`, pas de `Actions`, pas de `Administration`.
5. **Expiration** : la plus courte tenable (90 jours est un bon compromis).
   ⚠️ Un jeton expiré = écran de connexion en boucle, sans message clair. Noter la
   date d'expiration quelque part : c'est la panne la plus probable.

## 4. portée du jeton — ce qu'il permet, et ce qu'il ne permet pas

Positif :
- lire et modifier le contenu de **ce dépôt** (entrées + images sous `static/images`) ;
- donc publier en production, puisque `main` déclenche le déploiement.

Limité par la configuration du CMS, pas par le jeton :
- `media_folder: /static/images` → les 3 779 fichiers de `static/collection` et le
  diaporama restent hors de portée du CMS (cpo-rg1 / cpo-a83) ;
- `agenda` est en lecture seule, `body` en `readonly: true` ;
- `style.css`, `layouts/`, `hugo.toml` : inatteignables depuis l'UI (vérifié, cf.
  `README-config.md`).

⚠️ **Ce que le jeton permet au-delà du CMS** : `Contents: write` sur le dépôt vaut
aussi pour l'API GitHub. Quelqu'un qui obtient le jeton peut écrire n'importe quel
fichier du dépôt par `curl`, y compris `.github/workflows/deploy.yml` — le jeton
n'est pas limité à ce que l'interface propose. C'est le prix du choix, et cela
justifie le ruleset du §5.

## 5. à poser sur le dépôt avant l'ouverture au client

Un jeton `Contents: write` peut commiter ce qu'il veut. Deux garde-fous GitHub,
indépendants de tout service tiers :

1. **Ruleset sur `main`** : bloquer les push forcés et les suppressions de branche.
2. **Secrets de déploiement** : le workflow `deploy.yml` n'utilise aucun secret
   applicatif — il s'authentifie par OIDC Pages (`id-token: write`). Il n'y a donc
   rien à exfiltrer aujourd'hui. **À revérifier à chaque ajout de secret** : un
   jeton CMS volé ne doit pas pouvoir atteindre un secret de déploiement.

## 6. retrait d'un jeton

**La révocation est un non-sujet** (décision 2026-12-08) : il n'y a qu'un seul jeton,
émis par `@alx`, et le révoquer coûte une minute. Ce qui suit est la procédure à
suivre *si* elle devient nécessaire — un départ, un doute, un appareil perdu.

### 6.1 révoquer et remplacer

1. **Révoquer** : GitHub → Settings → Developer settings → Personal access tokens
   → le jeton → **Delete**. Immédiat : l'édition s'arrête pour tout le monde.
2. **Émettre un nouveau jeton** (§3, procédure exacte) et le transmettre aux seules
   personnes qui doivent encore éditer.
3. Vérifier ce qui a été poussé récemment : `git log` sur le dépôt, et l'audit du
   compte `@alx`.

### 6.2 départ d'une personne

1. Changer le mot de passe du gestionnaire de mots de passe partagé s'il y a eu
   accès partagé, puis révoquer et réémettre (§6.1) si le jeton y figurait.
2. Changer aussi le mot de passe **de Gandi/OVH** ou du registrar, du compte
   Formspree, du calendrier — tout ce qui figurait dans le même coffre.
3. **Ne pas** révoquer au cas par cas : ce n'est pas possible avec un jeton unique.
   On passe par une rotation, et c'est indolore parce qu'il n'y a qu'un jeton à
   remplacer.

### 6.3 appareil perdu ou poste partagé

Le jeton vit dans le `localStorage` du navigateur. Effacer le navigateur **ne
protège pas** un jeton qui a pu être copié : **révoquer** (§6.1). Sur un poste
partagé, se déconnecter (réglages du CMS) après usage.

### 6.4 ce qu'il n'y a PAS à faire

Rien à supprimer dans Cloudflare, aucun Worker à déprovisionner, aucune
installation d'application à retirer, aucun utilisateur à désactiver dans un
annuaire : il n'existe aucune infrastructure d'authentification. C'est l'avantage
direct du choix.

## 7. boîte noire : qui détient quoi

**Décision** : le compte émetteur est `@alx`. Il n'y a que **deux** objets.

| objet | ce qui arrive si on le perd | qui le détient |
|---|---|---|
| **jeton fine-grained** | plus d'accès à `/admin/` ; il suffit d'en régénérer un | celui qui édite. Se recrée en 2 minutes, sans perte de contenu |
| **compte GitHub `@alx`** | plus personne ne peut émettre ni révoquer de jeton — les jetons déjà distribués continuent de fonctionner jusqu'à expiration | `@alx` |

**Ce que cela implique, dit franchement** : le contrôle de l'accès au site reste chez
l'agence. Ce n'est pas une dépendance technique (aucun Worker, aucun service tiers),
c'est une dépendance humaine — et elle est assumée. Elle se matérialise le jour où
le contrat s'arrête : il faut alors soit transférer le dépôt et émettre un dernier
jeton, soit passer à un compte émetteur détenu par le Centre. **À prévoir dans la
restitution**, pas à découvrir ce jour-là.

**Le vrai risque de ce modèle n'est pas l'infrastructure, c'est la mémoire** : un
jeton de longue durée qui circule dans des courriels et des messages. D'où les deux
règles non négociables : transmission par gestionnaire de mots de passe, et **date
d'expiration notée** (c'est la panne la plus probable — écran de connexion en boucle,
sans message clair).

## 8. état de cette tâche

| élément | état |
|---|---|
| décision : jeton seul, sans Cloudflare ni Worker | ✅ §1 |
| aucune clé d'auth externe dans `config.yml` | ✅ vérifié |
| compte émetteur : `@alx`, portée = ce dépôt seul | ✅ **décidé** (§3) |
| révocation | ✅ **non-sujet** (§6) ; procédure écrite au cas où |
| procédure de création du jeton (portée, permissions, expiration) | ✅ §3 |
| boîte noire et propriétaire du compte émetteur | ✅ §7 |
| tests en navigateur de la connexion par jeton | ✅ déjà fait (cpo-lp3 : 23 expositions listées, agenda en lecture seule, asset library à 41 fichiers) |
| ruleset anti-force-push sur `main` | ⏸ à poser sur GitHub, hors dépôt |
| expiration du jeton suivie quelque part | ⏸ à faire à l'émission |
| épinglage de la version de Sveltia dans `index.html` | ✅ **fait** : `@sveltia/cms@5.6.7` |

Le critère de fin de la tâche — « se connecte, édite, ne voit jamais GitHub » — est
atteint **sauf sur un point** : la personne qui édite ne crée pas le jeton (il est
émis par `@alx`), mais elle doit le coller dans un champ qui parle de *token*. C'est
la limite honnête de ce choix, et elle est explicitée dans `GUIDE-EDITEUR.md`.

## sources

- Doc Sveltia, backend GitHub, section *Access Token (Quick Start)* : « If you or a
  small team of developers are the only users of your CMS instance, you can use a
  personal access token (PAT) ». Permissions `Contents: Read and write`,
  `Metadata` (auto), `Pull requests` seulement pour le workflow éditorial.
- Même page, *PKCE Authorization* : « Unimplemented… GitHub has put the project on
  hold ».
- `git status` + inspection de `config.yml` : aucune clé `auth_type` / `base_url`.
