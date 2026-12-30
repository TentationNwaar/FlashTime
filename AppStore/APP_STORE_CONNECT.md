# FlashTime — tout ce qu'il faut saisir dans App Store Connect

Ce document suit l'ordre des menus d'App Store Connect (colonne de gauche de
la fiche de l'app). Chaque valeur est prête à copier-coller. Les limites de
caractères d'Apple sont respectées et vérifiées.

Fichiers visuels : dossier `AppStore/` du projet (détail à la section 8).

---

## 1. Informations sur l'app (Général › Informations sur l'app)

| Champ | Valeur |
|---|---|
| Nom (par langue) | voir section 7 |
| Sous-titre (par langue) | voir section 7 |
| Identifiant de bundle | Maxence-Weyermann.FlashTime |
| SKU | flashtime-001 |
| Catégorie principale | Photo et vidéo |
| Catégorie secondaire | Style de vie |
| Droits relatifs au contenu | « Non, cette app ne contient pas, n'affiche pas et n'accède pas à du contenu tiers » |
| Contrat de licence | Contrat type de licence utilisateur final d'Apple (ne rien changer) |
| Documents sur le chiffrement | Rien à charger : la clé `ITSAppUsesNonExemptEncryption = NO` est dans le projet |

**Classification par âge** — bouton « Modifier », répondre :

| Question | Réponse |
|---|---|
| Contenus (violence, peur, sexualité, langage, drogues, jeux d'argent, horreur, médical…) | Aucun / Non à chaque ligne |
| Accès web non restreint | Non |
| Contenu généré par les utilisateurs | Non |
| Messagerie et chat | Non |
| Publicité | Non |
| Contrôles parentaux / vérification de l'âge | Non |
| Concours, loot boxes | Non |

Résultat attendu : **4+**.

---

## 2. Confidentialité de l'app (Confiance et sécurité)

| Champ | Valeur |
|---|---|
| URL de la politique de confidentialité | https://tentationnwaar.github.io/FlashTime/privacy.html |
| URL des choix de confidentialité | (laisser vide) |
| Collectez-vous des données ? | **Non** → « Données non collectées » |
| Suivi (tracking) | Non |

Puis cliquer **Publier** en haut à droite si le bouton est actif.

---

## 3. Accessibilité de l'app (facultatif)

Ne déclarer que ce qui a été vérifié sur l'appareil :

| Fonction | Réponse conseillée |
|---|---|
| Interface sombre | Oui (l'app est sombre par défaut) |
| VoiceOver | Oui seulement après un test complet ; sinon ne pas cocher |
| Texte plus grand | Non (tailles de police fixes) |
| Contraste suffisant, différenciation sans couleur, réduction des animations | Ne pas cocher sans test |
| Sous-titres, audiodescription | Non applicable |

---

## 4. Tarifs et disponibilité (Monétisation)

| Champ | Valeur |
|---|---|
| Prix de l'app | Gratuit |
| Disponibilité | Tous les pays et régions (175) |
| Pays de base | Suisse (déjà réglé) |

---

## 5. Achats intégrés (Monétisation › Achats intégrés)

| Réf. | Identifiant | Type | Prix (base France) |
|---|---|---|---|
| Premium (achat unique) | flashtime.premium.unlock | Non consommable | 2,99 € |
| Petit pourboire | flashtime.tip.small | Consommable | 0,99 € |
| Moyen pourboire | flashtime.tip.medium | Consommable | 2,99 € |
| Grand pourboire | flashtime.tip.large | Consommable | 4,99 € |

Pour chacun : disponibilité tous pays, nom + description dans les 4 langues
(tableau ci-dessous), image `AppStore/InAppPurchases/IAP_*_1024.png`,
capture de revue `AppStore/InAppPurchases/Review_premium_1206x2622.png`.

| Produit | Langue | Nom affiché (30) | Description (45) |
|---|---|---|---|
| premium.unlock | EN | FlashTime Premium | Widget styles, favourites, themes and videos. |
| | FR | FlashTime Premium | Styles, favoris, thèmes et vidéos. |
| | IT | FlashTime Premium | Stili, preferiti, temi e video. |
| | DE | FlashTime Premium | Stile, Favoriten, Themen und Videos. |
| tip.small | EN | Small thanks | A small tip to support FlashTime. |
| | FR | Petit merci | Un petit pourboire pour soutenir FlashTime. |
| | IT | Piccolo grazie | Una piccola mancia per sostenere FlashTime. |
| | DE | Kleines Danke | Ein kleines Trinkgeld für FlashTime. |
| tip.medium | EN | Big thanks | A tip to support FlashTime. |
| | FR | Grand merci | Un pourboire pour soutenir FlashTime. |
| | IT | Grande grazie | Una mancia per sostenere FlashTime. |
| | DE | Großes Danke | Ein Trinkgeld für FlashTime. |
| tip.large | EN | Huge thanks | A generous tip to support FlashTime. |
| | FR | Immense merci | Un pourboire généreux pour FlashTime. |
| | IT | Enorme grazie | Una mancia generosa per FlashTime. |
| | DE | Riesiges Danke | Ein großzügiges Trinkgeld für FlashTime. |

Remarques pour la revue (premium) :
```
FlashTime Premium is a one-time, non-consumable purchase (no subscription).
It unlocks: alternative Home Screen widget styles, favourite photos (shown
twice as often in the widget), three colour themes, and videos / Live Photos
in the app. How to find it: Settings (top-right icon) > Discover Premium.
"Restore purchases" is on the same screen and in Settings.
```
Remarques pour la revue (pourboires) :
```
Optional tip (consumable) to support the independent developer. It does not
unlock any content or feature. Location: Settings > Discover Premium, then
scroll to "Support FlashTime".
```

---

## 6. Version iOS 1.0 — champs communs à toutes les langues

| Champ | Valeur |
|---|---|
| URL de l'assistance | https://tentationnwaar.github.io/FlashTime/ |
| URL marketing | https://tentationnwaar.github.io/FlashTime/ (facultatif) |
| Version | 1.0 |
| Copyright | 2026 BubbleBlack |
| Build | le build 3 (ou le plus récent) une fois traité |
| Achats intégrés et abonnements | cocher les 4 produits |
| Game Center | non coché |
| Connexion requise | non coché |
| Coordonnées | déjà remplies (nom, téléphone, e-mail) : ne rien changer |
| Publication | « Publier cette version manuellement » (conseillé pour choisir le jour) |

**Remarques pour la revue de l'app** (à coller en anglais) :
```
FlashTime shows the photos from the user's library that were taken on the
same calendar day in previous years, in the app and in a Home Screen widget.

- No account or login is required.
- Photo access is requested after the onboarding ("Continue" button).
- If the review device has no photo taken on today's date in a previous year,
  the app shows the most recent memories before that date, with a banner
  explaining it. The arrows under the title browse other days.
- Full screen: pinch or double-tap to zoom. The photo icon opens the Photos
  app (iOS does not allow opening a specific photo in Photos).
- Full screen, trash button: deletes the displayed photo only when the user
  taps it. iOS asks for confirmation, then moves the photo to Recently Deleted.
- Widget: long-press the Home Screen > Edit > Add Widget > FlashTime. The
  arrows on the widget switch between the memories of the day.
- In-app purchases: FlashTime Premium (non-consumable, one-time) and three
  optional tips (consumables). Settings (top-right icon) > Discover Premium.
  "Restore purchases" is on the same screen and in Settings.
- All processing happens on device. No data is collected or transmitted.
```

---

## 7. Textes de la fiche, par langue

Changer de langue avec le menu en haut à droite de la page de la version.
Le **nom** se saisit dans « Informations sur l'app » (il est commun à toutes
les versions) ; le reste sur la page de la version 1.0.

Nouveauté de cette version : non demandé pour une première version.


### English (U.S.) — langue principale

**Nom** (25/30)
```
FlashTime: Photo Memories
```

**Sous-titre** (25/30)
```
Your photos from this day
```

**Texte promotionnel** (122/170)
```
Relive the photos you took on this very day, years ago — on your Home Screen, in a widget that changes throughout the day.
```

**Mots-clés** (99/100 octets)
```
memories,on this day,widget,flashback,throwback,anniversary,nostalgia,years ago,past photos,gallery
```

**Description** (1388/4000)
```
FlashTime brings back the photos you took on this very day in previous years.

Every morning, your library offers you a small trip back in time: the birthday from five years ago, last summer's holiday, a forgotten moment from a decade ago. No need to search or scroll — the FlashTime widget shows a different memory throughout the day, right on your Home Screen.

FEATURES
• Memories of the day, grouped by age: "1 year ago", "10 years ago"…
• Home Screen widget in four sizes, with arrows to browse the memories of the day
• Nothing on today's date? FlashTime shows your latest memories and tells you so
• Full screen: swipe between photos, pinch or double-tap to zoom, share in one tap
• Open the Photos app in one tap
• Browse any other day with the arrows or the calendar
• Hide from the widget the photos you'd rather not see
• Choose the time window (up to 50 years) and exclude screenshots
• Available in English, French, Italian and German

FLASHTIME PREMIUM
FlashTime is free. FlashTime Premium, a one-time purchase with no subscription, adds:
• Widget styles: instant print, photo only, fine frame
• Favourites, shown twice as often in the widget
• Colour themes: cream, pure black, midnight blue
• Videos of the day with sound, and animated Live Photos

PRIVATE BY DESIGN
Your photos never leave your device. FlashTime has no account, no server, no advertising and no tracking.
```


### Français

**Nom** (29/30)
```
FlashTime – Souvenirs du jour
```

**Sous-titre** (24/30)
```
Vos photos de ce jour-là
```

**Texte promotionnel** (133/170)
```
Revivez les photos prises ce même jour, il y a des années, sur votre écran d'accueil, dans un widget qui change au fil de la journée.
```

**Mots-clés** (98/100 octets)
```
souvenirs,ce jour-là,widget,photos,rétrospective,anniversaire,nostalgie,il y a,galerie,flashback
```

**Description** (1572/4000)
```
FlashTime fait ressurgir les photos que vous avez prises ce même jour, les années précédentes.

Chaque matin, votre photothèque vous offre un petit voyage dans le temps : l'anniversaire d'il y a cinq ans, les vacances de l'été dernier, un instant oublié d'il y a dix ans. Inutile de chercher ou de faire défiler : le widget FlashTime affiche un souvenir différent au fil de la journée, sur votre écran d'accueil.

FONCTIONNALITÉS
• Les souvenirs du jour, regroupés par ancienneté : « Il y a 1 an », « Il y a 10 ans »…
• Widget d'écran d'accueil en quatre tailles, avec des flèches pour parcourir les souvenirs du jour
• Rien à cette date ? FlashTime affiche vos derniers souvenirs et le précise
• Plein écran : balayez d'une photo à l'autre, pincez ou touchez deux fois pour zoomer, partagez d'un geste
• Ouvrez l'app Photos d'un toucher
• Parcourez n'importe quel autre jour avec les flèches ou le calendrier
• Écartez du widget les photos que vous préférez ne pas revoir
• Choisissez la période (jusqu'à 50 ans) et excluez les captures d'écran
• Disponible en français, anglais, italien et allemand

FLASHTIME PREMIUM
FlashTime est gratuit. FlashTime Premium, un achat unique sans abonnement, ajoute :
• Des styles de widget : tirage instantané, photo seule, filet fin
• Les favoris, affichés deux fois plus souvent dans le widget
• Des thèmes de couleur : crème, noir pur, bleu nuit
• Les vidéos du jour avec le son, et les Live Photos animées

CONFIDENTIALITÉ
Vos photos ne quittent jamais votre appareil. FlashTime n'a ni compte, ni serveur, ni publicité, ni pistage.
```


### Italiano

**Nom** (30/30)
```
FlashTime – Ricordi del giorno
```

**Sous-titre** (28/30)
```
Le tue foto di questo giorno
```

**Texte promotionnel** (124/170)
```
Rivivi le foto scattate in questo stesso giorno, anni fa: nella schermata Home, in un widget che cambia durante la giornata.
```

**Mots-clés** (91/100 octets)
```
ricordi,questo giorno,widget,foto,anniversario,nostalgia,anni fa,galleria,flashback,passato
```

**Description** (1457/4000)
```
FlashTime ti riporta le foto scattate in questo stesso giorno negli anni precedenti.

Ogni mattina la tua libreria ti offre un piccolo viaggio nel tempo: il compleanno di cinque anni fa, le vacanze dell'estate scorsa, un momento dimenticato di dieci anni fa. Non serve cercare né scorrere: il widget FlashTime mostra un ricordo diverso durante la giornata, nella schermata Home.

FUNZIONI
• I ricordi del giorno, raggruppati per anno: «1 anno fa», «10 anni fa»…
• Widget per la schermata Home in quattro dimensioni, con frecce per sfogliare i ricordi del giorno
• Nulla in questa data? FlashTime mostra i tuoi ultimi ricordi e lo segnala
• Schermo intero: scorri tra le foto, pizzica o tocca due volte per ingrandire, condividi con un tocco
• Apri l'app Foto con un tocco
• Sfoglia qualsiasi altro giorno con le frecce o il calendario
• Nascondi dal widget le foto che preferisci non rivedere
• Scegli il periodo (fino a 50 anni) ed escludi gli screenshot
• Disponibile in italiano, inglese, francese e tedesco

FLASHTIME PREMIUM
FlashTime è gratuita. FlashTime Premium, un acquisto unico senza abbonamento, aggiunge:
• Stili del widget: stampa istantanea, solo foto, cornice sottile
• Preferiti, mostrati il doppio delle volte nel widget
• Temi di colore: crema, nero puro, blu notte
• I video del giorno con l'audio e le Live Photo animate

PRIVACY
Le tue foto non lasciano mai il dispositivo. FlashTime non ha account, server, pubblicità né tracciamento.
```


### Deutsch

**Nom** (24/30)
```
FlashTime – Erinnerungen
```

**Sous-titre** (20/30)
```
Fotos von diesem Tag
```

**Texte promotionnel** (134/170)
```
Erleben Sie die Fotos von genau diesem Tag vor Jahren neu – auf dem Home-Bildschirm, in einem Widget, das sich im Tagesverlauf ändert.
```

**Mots-clés** (99/100 octets)
```
Erinnerungen,an diesem Tag,Widget,Fotos,Rückblick,Jahrestag,Nostalgie,vor Jahren,Galerie,Flashback
```

**Description** (1522/4000)
```
FlashTime holt die Fotos zurück, die Sie in früheren Jahren an genau diesem Tag aufgenommen haben.

Jeden Morgen schenkt Ihnen Ihre Mediathek eine kleine Zeitreise: der Geburtstag vor fünf Jahren, der Urlaub im letzten Sommer, ein vergessener Moment von vor zehn Jahren. Kein Suchen, kein Scrollen – das FlashTime-Widget zeigt im Laufe des Tages wechselnde Erinnerungen auf Ihrem Home-Bildschirm.

FUNKTIONEN
• Die Erinnerungen des Tages, nach Alter geordnet: „Vor 1 Jahr“, „Vor 10 Jahren“ …
• Widget für den Home-Bildschirm in vier Größen, mit Pfeilen zum Blättern durch die Erinnerungen des Tages
• Nichts an diesem Datum? FlashTime zeigt Ihre letzten Erinnerungen und weist darauf hin
• Vollbild: zwischen Fotos wischen, mit zwei Fingern oder Doppeltippen zoomen, mit einem Tipp teilen
• Die Fotos-App mit einem Tipp öffnen
• Mit den Pfeilen oder dem Kalender durch beliebige andere Tage blättern
• Fotos, die Sie nicht wiedersehen möchten, im Widget ausblenden
• Zeitraum wählen (bis zu 50 Jahre) und Bildschirmfotos ausschließen
• Verfügbar auf Deutsch, Englisch, Französisch und Italienisch

FLASHTIME PREMIUM
FlashTime ist kostenlos. FlashTime Premium, ein einmaliger Kauf ohne Abo, bietet:
• Widget-Stile: Sofortbild, nur Foto, feiner Rahmen
• Favoriten, die im Widget doppelt so oft erscheinen
• Farbthemen: Creme, Tiefschwarz, Nachtblau
• Videos des Tages mit Ton und animierte Live Photos

DATENSCHUTZ
Ihre Fotos verlassen nie Ihr Gerät. FlashTime hat kein Konto, keinen Server, keine Werbung und kein Tracking.
```


Si un nom est refusé (déjà pris), essayer dans l'ordre : « FlashTime: Daily
Memories », « FlashTime – On This Day » (anglais) ; « FlashTime – Vos
souvenirs » (français) ; « FlashTime – I tuoi ricordi » (italien) ;
« FlashTime: Tagesrückblick » (allemand).

---

## 8. Ressources créatives (page de la version › Informations de la page produit)

### En-tête et résultats de recherche

| Emplacement | Format | Fichier (remplacer `xx` par en / fr / it / de) |
|---|---|---|
| En-tête | 3840 × 1646 PNG | `AppStore/Header/FlashTime_header_xx_3840x1646.png` |
| Résultats de recherche | 3840 × 2560 PNG | `AppStore/SearchResults/FlashTime_search_xx_3840x2560.png` |

### Aperçus d'app et captures d'écran

| Appareil (onglet) | Aperçu vidéo | Captures (dans l'ordre 1 à 5) |
|---|---|---|
| iPhone avec Dynamic Island (écran moyen) | `AppStore/AppPreview/FlashTime_preview_xx_886x1920.mp4` | `AppStore/Screenshots/xx/iPhone-6.3_1…5.png` |
| iPhone grand écran (6,9 pouces), s'il est demandé | même vidéo | `AppStore/Screenshots/xx/iPhone-6.9_1…5.png` |
| iPad 13 pouces | (aucun, facultatif) | `AppStore/Screenshots/xx/iPad-13_1…5.png` |
| iPhone Duo | facultatif : Apple réutilise les autres tailles | — |

Aperçu vidéo : 19,6 s, 886 × 1920, 30 images/s, H.264, piste audio
silencieuse. Image d'aperçu (poster frame) conseillée : 00:01 (le widget).

---

## 9. Ordre conseillé

1. Sections 1 à 5 (une seule fois).
2. Envoyer le build depuis Xcode (numéro de build 3), attendre l'e-mail.
3. Page de la version : textes des 4 langues (section 7), ressources (section 8).
4. Rattacher le build et cocher les 4 achats intégrés (section 6).
5. **Ajouter pour vérification** › **Soumettre pour vérification**.

## 10. Photos utilisées dans les visuels

Portraits gratuits issus d'Unsplash (licence Unsplash : utilisation
commerciale autorisée, sans attribution obligatoire) : Jake Nackos, Jurica
Koletić, Good Faces, Štefan Štefančík, Jimmy Fermin, Philip Martin, Albert
Dera, Ayo Ogunseinde, Aiony Haust, Lucas Gouvêa.
