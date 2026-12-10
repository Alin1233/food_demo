# Roadmap Jowka

## Bilan : ce qui est fait

- App Flutter + Riverpod, connexion Google (Firebase Auth), session persistante.
- Détection d'ingrédients par photo (caméra ou galerie) via Gemini 2.5-flash, réponse JSON contrainte par schéma, seuil de confiance 0,25.
- Correction manuelle de la liste détectée (ajout, édition, suppression), **en mémoire seulement**.
- Recettes via Spoonacular (recherche par ingrédients + détail), rotation de clés API.
- Favoris par utilisateur dans Firestore.
- Thème global, visionneuse de logs de debug.
- Trois services IA expérimentaux non branchés (Clarifai, HuggingFace, ML Kit).

## Écarts avec le cahier des charges

- **Pas de back-end** : le CDC impose FastAPI + PostgreSQL hébergés dans le cloud. L'app appelle Gemini et Spoonacular directement.
- **Clés API embarquées dans l'APK** (`.env` déclaré en asset dans `pubspec.yaml`), donc récupérables par n'importe qui.
- Pas d'inventaire persistant (CRUD), pas de lecteur code-barres/QR, pas de profil ni de préférences/allergies.
- Aucun modèle IA entraîné et aucune mesure de précision ou de latence (livrables année 2).
- RGPD absent : pas d'export des données ni de suppression de compte. Sur iOS, `NSCameraUsageDescription` manque, ce qui fait planter l'app à l'ouverture de la caméra.
- Charte non respectée : le CDC demande Roboto, bleu clair #76CCD6 et le nom « Jowka ». L'app utilise rouge/orange, Playfair/Lato, s'appelle « Ingredient Detector » et son interface est en anglais.
- Aucun test réel (`widget_test.dart` est le test compteur par défaut et ne passe pas), pas de CI/CD, pas de monitoring, release signée avec la clé debug sous `com.example.food_demo`.

---

## Checkpoint 1 : fondations back-end et sécurité

*But : un back-end déployé qui porte la logique et les secrets.*

1. Trancher l'authentification : garder Firebase Auth (Google) et vérifier l'ID token (un JWT) côté FastAPI (recommandé), ou développer une auth maison JWT + bcrypt. *(Alin, Alexis)*
2. Initialiser le projet FastAPI : structure, configuration, gestion d'erreurs, documentation OpenAPI. *(Alin)*
3. Modéliser PostgreSQL (utilisateurs, préférences, inventaire, produits, recettes, favoris) et mettre en place les migrations (Alembic). *(Mathys)*
4. Environnement local Docker Compose (API + Postgres) et doc d'installation. *(Thanina)*
5. Faire passer les appels Gemini et Spoonacular par le serveur, retirer `.env` des assets Flutter, régénérer les clés exposées. *(Alin, Louis)*
6. Couche client API dans Flutter : client HTTP authentifié, erreurs réseau, mode hors ligne minimal. *(Louis)*
7. CI (lint et tests Flutter + Python) et déploiement cloud HTTPS sur un environnement de staging. *(Chris, Alexis)*
8. Migrer les favoris de Firestore vers PostgreSQL. *(Mathys)*

**Sortie** : l'app de staging fonctionne sans aucune clé dans le binaire.

## Checkpoint 2 : inventaire, profil et recommandation (MVP année 1)

*But : livrer le MVP du CDC : saisie texte → inventaire → recettes.*

1. Inventaire CRUD : endpoints et écrans (catégories, quantité, date de péremption), saisie texte avec autocomplétion. *(Mathys, Louis)*
2. Brancher la détection photo sur l'inventaire : la liste détectée devient un panier que l'utilisateur valide puis enregistre. *(Louis)*
3. Lecteur code-barres/QR (ex. `mobile_scanner`) et fiche produit via Open Food Facts. *(Louis, Mathys)*
4. Profil : régimes, allergies, préférences ; écran de réglages. *(Louis, Alin)*
5. Source de recettes : base propre (import et normalisation) ou cache Spoonacular ; peuplement de la base. *(Romain, Mathys)*
6. Algorithme de croisement : score de couverture moins pénalité pour les ingrédients manquants, filtre strict sur régimes et allergies, filtre de temps (< 30 min), endpoint dédié. *(Alin)*
7. Normalisation des noms d'ingrédients : FR/EN, synonymes, singulier. *(Romain)*
8. Tests utilisateurs sur la pertinence des recettes. *(équipe)*

**Sortie** : un inventaire saisi et sauvegardé produit au moins 3 recettes pertinentes qui respectent les filtres.

## Checkpoint 3 : IA vision et parcours photo (année 2)

*But : remplacer la dépendance Gemini par un modèle maîtrisé, en moins de 3 s.*

1. Constituer le dataset (Food-101, Open Images, photos de frigo annotées) et définir le protocole d'annotation. *(Romain)*
2. Entraîner et comparer des modèles de détection (YOLOv8 ou équivalent), benchmark contre Gemini sur un même jeu de test. *(Romain)*
3. API de prédiction FastAPI : envoi de l'image, inférence, suppression immédiate de l'image (traitement éphémère), repli sur Gemini. *(Alin, Romain)*
4. Côté app : compression de l'image, écran de validation rapide (suppression d'un geste, suggestions), états de chargement. *(Louis)*
5. Optimiser la latence de bout en bout sous 3 s (taille d'image, modèle quantifié, cache). *(Romain, Alexis)*
6. Instrumentation : temps d'inférence, taux de correction manuelle, précision réelle. *(Yadine)*
7. Ranger les services IA expérimentaux : interface commune ou suppression. *(Louis)*
8. *(Optionnel)* prototype ESP32-CAM, prévu dans la liste du matériel. *(Romain)*

**Sortie** : une photo donne les ingrédients en moins de 3 s, avec une précision d'au moins 85 % sur le jeu de test.

## Checkpoint 4 : qualité, conformité et livraison

*But : un produit livrable, conforme et mesuré.*

1. RGPD : consentement caméra, export des données (JSON), suppression définitive du compte, politique de confidentialité. *(Mathys, Louis)*
2. Sécurité : protection des endpoints, limitation de débit, pare-feu, secrets de production. *(Alexis)*
3. Charte : Roboto, palette #76CCD6, logo et nom Jowka, icônes de catégories, interface en français. *(Louis)*
4. Impact anti-gaspi : produits sauvés, économies estimées, alertes de péremption. *(Louis, Alin)*
5. Tests unitaires (providers, services, algorithme), widgets, intégration, tests de charge de l'API. *(Chris, Yadine)*
6. Monitoring et logs en production : taux de crash < 1 %, démarrage < 2 s, sauvegardes de la base. *(Yadine, Chris)*
7. Builds de release : applicationId définitif, signature Android, .apk et .ipa, permissions iOS. *(Chris)*
8. Documentation (README, `architecture.md` à jour) et rapport technique IA (précision, temps d'inférence). *(Thanina, Romain)*
9. Préparation de la soutenance. *(équipe)*

**Sortie** : app signée Android/iOS, conforme au RGPD et à la charte, rapport IA livré.

> Les points 1, 3 et 7 du CP4 sont peu coûteux et peuvent démarrer en parallèle dès le CP1.
