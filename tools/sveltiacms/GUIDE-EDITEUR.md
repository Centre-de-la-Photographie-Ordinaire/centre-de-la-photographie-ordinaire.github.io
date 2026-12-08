# Guide de l'éditeur — centre de la photographie ordinaire

Ce guide s'adresse à la personne qui met le site à jour. Aucune connaissance
technique n'est nécessaire : tout se fait dans une page web.

Adresse de l'administration : **https://www.centredelaphotographieordinaire.fr/admin/**

---

## 1. se connecter

1. Ouvrir l'adresse ci-dessus.
2. Cliquer sur **Sign In with Token**.
3. Coller le jeton qui vous a été remis, puis valider.

C'est fait une seule fois : votre navigateur le retient ensuite.

⚠️ Ce jeton est un **mot de passe** : ne pas le partager, ne pas le mettre dans un
courriel. Sur un ordinateur partagé, déconnectez-vous après usage.

⚠️ **Le jeton expire** à la date annoncée quand il vous a été remis. Passé cette
date, l'écran de connexion refuse sans expliquer pourquoi : demandez-en un nouveau,
c'est l'incident le plus courant.

Le site fonctionne aussi depuis un téléphone ou une tablette.

## 2. ce qui peut être modifié aujourd'hui

| Section | État |
|---|---|
| **Expositions** | ✅ modifiable — c'est ici que se fait l'essentiel |
| Agenda | 🔒 en lecture seule (sera ouvert plus tard) |
| Collection, diaporama, mise en page | ❌ non modifiables (générés automatiquement) |

### modifier une exposition

1. **Expositions** dans la colonne de gauche, puis la ligne « Expositions ».
2. La page s'ouvre avec la liste des expositions, du plus récent au plus ancien.
3. Déplier l'exposition voulue et corriger le champ : **Nom**, **Année**,
   **Lieu**, **Visuel**. Le visuel est facultatif : sans image, la ligne
   s'affiche simplement sans vignette.
4. **Save** en haut à droite.

### ajouter une exposition

Bouton **New**, puis remplir les quatre champs. Pour l'image, utilisez
**Choose an image** et envoyez un fichier depuis votre ordinateur.

### retirer une exposition

Sur la ligne de l'exposition, menu **⋯** (ou la case à cocher puis **Delete**).

## 3. les trois pièges

### ⚠️ l'année doit rester du texte

Le champ **Année** attend une année simple : `2026`, pas `2026-03-01`. Il est
volontairement du texte et non une date, parce que certaines expositions n'ont
qu'une année. C'est ce qui permet de les classer correctement sur la page.

### ⚠️ ne pas renommer une image qu'on remplace

Si vous remplacez une affiche ou un visuel, gardez **le même nom de fichier**.
Le site garde les anciennes versions en mémoire quelques minutes : si vous
changez le nom, vous verrez l'ancienne image pendant un moment et croirez que
l'envoi a échoué.

### ⚠️ ne pas coller de mise en forme

Les champs sont du texte simple. Évitez de coller du texte depuis Word : les
couleurs, tailles et polices seront perdus, et peuvent abîmer la mise en page de
la page.

## 4. combien de temps avant que ce soit en ligne ?

1. Vous cliquez sur **Save** → la modification est enregistrée (quelques secondes).
2. Le site se reconstruit automatiquement : **deux à trois minutes** (mesuré :
   2 min 36 s du clic à la publication, le 8 décembre 2026).
3. Votre navigateur peut garder l'ancienne version jusqu'à **10 minutes**.

Donc : si vous ne voyez rien changer tout de suite, attendez trois bonnes
minutes, puis rechargez la page en forçant (`Ctrl` + `F5` ou `Cmd` +
`Shift` + `R`). Ce n'est pas une erreur.

## 5. si quelque chose ne va pas

**« J'ai enregistré et rien ne change. »**
Attendez 10 minutes et rechargez en forçant. Passé ce délai, signalez-le.

**« Mon image ne s'affiche pas. »**
L'envoi est peut-être encore en cours : vérifiez que le nom du fichier apparaît
dans le champ, puis sauvegardez à nouveau.

**« J'ai supprimé quelque chose par erreur. »**
Ne sauvegardez plus rien et appelez : l'historique permet de revenir en arrière.
Toute modification est conservée, rien n'est jamais perdu définitivement.

**« Je ne peux pas modifier l'agenda. »**
C'est normal pour l'instant : cette page est encore en lecture seule en attendant
d'être remaniée.

## 6. ce qu'il ne faut pas faire

- Ne pas modifier la page **Agenda** en forçant.
- Ne pas toucher aux réglages dans la partie haute (icône engrenage) sans
  consigne : ce sont les réglages de connexion du site.
- Ne pas utiliser **Delete** sur une exposition que vous voulez seulement
  masquer temporairement : demandez, il y a d'autres moyens.

---

*Un doute sur une modification ? Faites-la, regardez le résultat, et si ce n'est
pas bon, dites-le : tout est réversible.*
