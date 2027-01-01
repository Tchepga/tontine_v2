# Thoua : dossier de soumission aux stores

Mis à jour le 28 décembre 2026.

## Ordre des étapes

- [ ] Confirmer le type de compte (voir « Risque principal »)
- [x] Masquer les prêts dans l'application (`kLoansEnabled` dans `lib/src/config/feature_flags.dart`)
- [ ] `flutter analyze` et `flutter test` sans erreur
- [ ] Déployer l'API **avant** l'application
- [ ] Mettre en ligne `site/thoua/` sur `https://devcoorp.net/thoua/`
- [x] Réparer les sanctions dans le code de l'API et de l'application (à déployer)
- [ ] Tester sur téléphone : profil, mot de passe, suppression d'un compte de test
- [ ] Créer un compte de démonstration avec une tontine remplie
- [x] Captures d'écran, voir « Captures »
- [ ] Play : test fermé, 12 testeurs pendant 14 jours d'affilée
- [ ] TestFlight, puis envoi à Apple
- [x] Mettre l'identifiant App Store dans `assets/env/.env.production`

## Risque principal : compte personnel et prêts

Google demande un compte **organisation** pour les services financiers. Apple veut que ces services soient publiés par une entité légale. Thoua ne fait que noter des montants. Les écrans de prêt, qui pouvaient la faire classer comme application de prêt, sont masqués dans cette version. Ne pas les réactiver sans revoir ce point, la fiche et la déclaration des données. L'API garde ses routes de prêt.

## Fiche store

**Nom** : Thoua – Gestion de tontine

**Sous-titre Apple** : Cotisations et membres

**Description courte Play** : Suivez les cotisations, les membres et les réunions de votre tontine.

**Mots-clés Apple** : tontine,cotisation,épargne,association,groupe,membres,réunion,caisse,njangi,trésorier

**Description** :

Thoua remplace le cahier de votre tontine. Chaque membre voit où en est le groupe, et le bureau garde des comptes clairs.

- Notez les cotisations et suivez la caisse
- Gérez les membres et leurs rôles : président, trésorier, secrétaire
- Organisez l'ordre de passage
- Planifiez les réunions et partagez les rapports
- Clôturez un cycle et gardez son récapitulatif

Thoua est un outil de suivi. L'application ne transfère pas d'argent, ne prête pas et ne demande ni carte ni compte bancaire.

**Adresses**

- Confidentialité : https://devcoorp.net/thoua/confidentialite.html
- Suppression de compte : https://devcoorp.net/thoua/suppression-compte.html
- Assistance : https://devcoorp.net

## Captures

Dans `captures/<appareil>/<langue>`, sans transparence, avec des données fictives :

| Dossier | Taille | Où |
|---|---|---|
| `iphone` | 1320 × 2868 | iPhone, grand écran |
| `iphone-moyen` | 1206 × 2622 | iPhone, écran moyen |
| `ipad` | 2064 × 2752 | iPad 13 pouces |
| `android` | 1080 × 1920 | Google Play, téléphone |

Pour les refaire : `STORE_DIR=<dossier> FONT_DIR=<polices Flutter> flutter test test/home_screen_test.dart --name "^store "`, puis retirer la transparence. Les vrais écrans de l'application sont dessinés par un test ; la barre d'état est ajoutée.

`icone-play-512.png` est l'icône de la fiche Google Play.

`entete-play-fr.png` et `entete-play-en.png` (1024 × 500) sont les images de présentation Google Play.

Pour l'App Store : `apple-entete-3840x1646-*.png` (case « En-tête ») et `apple-recherche-3840x2560-*.png` (case « Résultats de recherche »). Garder la calebasse et le texte au centre : Apple coupe les bords.

## Déclaration des données

À reporter dans « Confidentialité de l'app » (Apple) et « Sécurité des données » (Google).

| Donnée | Obligatoire | Usage |
|---|---|---|
| Nom | Oui | Fonctionnement |
| Téléphone | Oui | Fonctionnement |
| Pays | Oui | Fonctionnement |
| E-mail | Non | Fonctionnement |
| Identifiant utilisateur | Oui | Fonctionnement |
| Autres informations financières (cotisations, prêts déjà enregistrés) | Oui | Fonctionnement |
| Autres contenus (rapports, pièces jointes, événements) | Non | Fonctionnement |
| Plantages et performances (Sentry) | Oui | Fonctionnement |

Le pays est choisi par l'utilisateur, sans géolocalisation. Aucune des deux consoles n'a de case « pays » : le déclarer dans « Autres données » (Apple) et « Autres informations personnelles » (Google), pas dans « Position ».

Toutes sont liées à l'utilisateur. Aucune ne sert au suivi publicitaire. Elles sont chiffrées pendant le transfert, et l'utilisateur peut demander leur suppression.

Si les notifications push sont activées plus tard, ajouter l'identifiant de l'appareil ici, dans `PrivacyInfo.xcprivacy` et dans la politique de confidentialité.

## Note pour l'équipe de validation

> Thoua is a record-keeping tool for tontines (rotating savings groups between people who already know each other). It does not process payments, hold funds, provide loans or connect to any bank. Amounts are typed in by members as a shared ledger; any money changes hands outside the app.
>
> Demo account: see the sign-in fields. It is the president of a sample group.
> Account deletion: Compte > Supprimer mon compte.
> Reporting: open an event or a meeting report, then Signaler. Blocking: Masquer les contenus de ce membre (undo in Compte > Membres masqués). Contact: Compte > Aide et contact.
> The app is in French and English.
