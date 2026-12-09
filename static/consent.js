/*
  consent.js — consentement à la mesure d'audience (Google Tag Manager).

  Chargé par les DEUX familles de pages du site :
    - layouts/baseof.html        → toutes les pages rendues par Hugo
    - static/index.html          → la page d'accueil (diaporama, hors Hugo)

  Un seul fichier, sinon les deux copies divergent.

  MÉCANISME : Consent Mode v2. Les stockages sont refusés PAR DÉFAUT, le
  conteneur GTM peut donc tourner sans rien écrire ; un `consent update` les
  autorise au clic. C'est la recommandation de Google et le seul dispositif qui
  laisse le site fonctionner sans bannière plein écran.

  ORDRE IMPÉRATIF : ce fichier déclare le refus AVANT que gtm.js ne soit
  chargé. Les pages appellent cpoConsent.init() en premier dans le <head>, et
  le chargement de GTM a lieu dans cpoConsent.chargerGTM(), appelé ensuite.

  LE BOUTON n'apparaît que sur la page d'accueil (attribut data-consent-bouton
  posé par static/index.html). Les autres pages n'affichent rien : c'est le
  choix du client (2026-12-09), la page d'accueil étant la porte d'entrée.
  Le consentement, lui, vaut pour tout le site : il est stocké par origine.

  FICHIER GÉNÉRÉ ? Non. static/index.html est écrit à la main ; si un jour
  tools/build-diaporama.sh le régénère, il devra reprendre ces balises.
*/
(function () {
  'use strict';

  var CLE = 'cpo-consentement';           // 'granted' | 'denied'
  var GTM_ID = 'GTM-MWHB49TH';

  window.dataLayer = window.dataLayer || [];
  function gtag() { window.dataLayer.push(arguments); }
  window.gtag = window.gtag || gtag;

  /* --- 1. refus par défaut, AVANT GTM ------------------------------------
     wait_for_update : laisse 500 ms à l'update éventuel, pour éviter qu'un
     visiteur déjà consentant ne génère un hit « refusé » au chargement. */
  gtag('consent', 'default', {
    ad_storage: 'denied',
    ad_user_data: 'denied',
    ad_personalization: 'denied',
    analytics_storage: 'denied',
    functionality_storage: 'granted',      // nécessaire au site, pas à la mesure
    security_storage: 'granted',
    wait_for_update: 500
  });

  function choixStocke() {
    try { return window.localStorage.getItem(CLE); } catch (e) { return null; }
  }

  function enregistrer(valeur) {
    try { window.localStorage.setItem(CLE, valeur); } catch (e) { /* mode privé */ }
  }

  /* --- 2. GTM ------------------------------------------------------------
     Chargé dans tous les cas : le conteneur ne dépose rien tant que le
     consentement est refusé (GA4 reçoit un hit « cookieless » sans identifiant
     persistant). Si le client préfère ne rien charger du tout avant
     acceptation, remplacer l'appel dans init() par un appel dans accepter().

     gtm.start est OBLIGATOIRE, et poussé AVANT que gtm.js ne soit chargé :
     c'est ainsi que le snippet officiel de GTM fonctionne. Vérifié à la main
     le 2026-12-09 — sans cet événement, le conteneur GTM-MWHB49TH ne déclenche
     PAS sa balise GA4 (aucun hit /g/collect, malgré un conteneur valide qui
     marche par ailleurs). Le symptôme est silencieux : rien dans la console. */
  var gtmCharge = false;
  function chargerGTM() {
    if (gtmCharge) return;
    gtmCharge = true;
    window.dataLayer.push({
      'gtm.start': new Date().getTime(),
      event: 'gtm.js'
    });
    var s = document.createElement('script');
    s.async = true;
    s.src = 'https://www.googletagmanager.com/gtm.js?id=' + GTM_ID;
    document.head.appendChild(s);
  }

  /* --- 3. le bouton ------------------------------------------------------ */
  function appliquer(valeur) {
    gtag('consent', 'update', {
      ad_storage: valeur,
      ad_user_data: valeur,
      ad_personalization: valeur,
      analytics_storage: valeur
    });
    enregistrer(valeur);
  }

  function retirerBouton() {
    /* deux cibles : la boîte construite (.consent-boite) et la balise
       marqueur vide (data-consent-bouton). Oublier la première laissait le
       panneau à l'écran après le clic. */
    ['[data-consent-bouton]', '.consent-boite'].forEach(function (sel) {
      Array.prototype.forEach.call(document.querySelectorAll(sel), function (el) {
        if (el.parentNode) el.parentNode.removeChild(el);
      });
    });
  }

  function construireBouton() {
    if (!document.querySelector('[data-consent-bouton]')) return null;

    var boite = document.createElement('div');
    boite.className = 'consent-boite';
    boite.setAttribute('role', 'dialog');
    boite.setAttribute('aria-label', 'mesure d’audience');

    var texte = document.createElement('p');
    texte.className = 'consent-texte';
    /* texte court : la version longue est sur /contact/ (section légale) */
    texte.innerHTML = 'Ce site mesure son audience (Google Analytics) pour ' +
      'savoir quelles pages servent. Aucun cookie de mesure n’est posé avant ' +
      'votre accord. <a href="/contact/">en savoir plus</a>';

    var actions = document.createElement('div');
    actions.className = 'consent-actions';

    var refuser = document.createElement('button');
    refuser.type = 'button';
    refuser.className = 'consent-refuser';
    refuser.textContent = 'refuser';

    var accepter = document.createElement('button');
    accepter.type = 'button';
    accepter.className = 'consent-accepter';
    accepter.textContent = 'accepter';

    accepter.addEventListener('click', function () {
      appliquer('granted');
      retirerBouton();
    });
    refuser.addEventListener('click', function () {
      appliquer('denied');
      retirerBouton();
    });

    actions.appendChild(refuser);
    actions.appendChild(accepter);
    boite.appendChild(texte);
    boite.appendChild(actions);

    /* posé à la fin du <body> pour ne pas dépendre de l'ordre des nœuds */
    document.body.appendChild(boite);
    accepter.focus();
    return boite;
  }

  /* --- 4. démarrage ------------------------------------------------------ */
  function init() {
    var choix = choixStocke();
    if (choix === 'granted' || choix === 'denied') {
      appliquer(choix);                     // rejoue le choix au chargement
      chargerGTM();
      retirerBouton();
      return;
    }
    chargerGTM();                           // refus par défaut déjà poussé
    if (document.readyState === 'loading') {
      document.addEventListener('DOMContentLoaded', construireBouton);
    } else {
      construireBouton();
    }
  }

  window.cpoConsent = { init: init, chargerGTM: chargerGTM, appliquer: appliquer };
})();
