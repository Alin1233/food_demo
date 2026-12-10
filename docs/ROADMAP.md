# Roadmap Jowka

## Bilan

**Fait** : app Flutter + Riverpod, connexion Google (Firebase), détection d'ingrédients par photo via Gemini 2.5-flash, correction manuelle de la liste (en mémoire seulement), recettes Spoonacular avec rotation de clés, favoris Firestore, thème global.

**Manque par rapport au CDC** : back-end FastAPI + PostgreSQL, inventaire persistant, lecteur code-barres/QR, profil et allergies, modèle IA entraîné, RGPD, charte (Roboto, #76CCD6, nom Jowka, interface FR), tests, CI/CD, monitoring, builds signés. Les clés API sont embarquées dans l'APK (`.env` en asset) et l'autorisation caméra iOS manque.

## Organisation

Trois checkpoints, huit pistes thématiques menées en parallèle. Chaque piste n'attend les autres qu'aux **points de synchro** indiqués ; entre deux points, elle avance seule, sur des maquettes (mocks) si besoin.

---

## Checkpoint 1 : socle technique

**Synchro de départ** : choisir l'auth (recommandé : garder Firebase et faire vérifier son token par FastAPI), figer le contrat d'API v1 (OpenAPI) et le schéma de données v1.

| Piste | Tâches |
|---|---|
| **Back-end** | • Squelette FastAPI (structure, config, erreurs)<br>• Vérification du token Firebase<br>• Proxy Gemini et Spoonacular<br>• Endpoints favoris |
| **Base de données** | • Schéma PostgreSQL v1 et migrations Alembic<br>• Données de seed<br>• Script de migration des favoris Firestore |
| **Mobile** | • Couche client API + dépôts mockables<br>• Retrait du `.env` des assets<br>• Charte Jowka (Roboto, #76CCD6, logo, icônes)<br>• Interface FR, permissions iOS |
| **IA & Data** | • Dataset (Food-101, Open Images, photos de frigo) et protocole d'annotation<br>• Jeu de test de référence<br>• Mesure de base de Gemini (précision, latence) |
| **Cloud & sécurité** | • Choix de l'hébergeur et architecture<br>• Staging (API + Postgres managé) en HTTPS<br>• Gestion des secrets, régénération des clés exposées |
| **DevOps** | • CI : lint et tests Flutter + Python<br>• Déploiement automatique sur staging<br>• Réparation de `widget_test.dart` |
| **Environnement & docs** | • Docker Compose local (API + Postgres + seed)<br>• Guide d'installation, README |
| **Monitoring** | • Logs structurés, endpoint de santé<br>• Choix des outils de monitoring et de crash reporting<br>• Tableau de bord staging |

**Sortie** : l'app actuelle tourne contre le staging sans clé dans le binaire ; jeu de test IA et mesure de base disponibles.

---

## Checkpoint 2 : MVP année 1

**Synchro de départ** : contrat d'API v2 (inventaire, profil, recommandation, RGPD) et format d'export du modèle IA (ex. ONNX).

| Piste | Tâches |
|---|---|
| **Back-end** | • Endpoints inventaire et profil<br>• Algorithme de recommandation : couverture des ingrédients, filtre strict régimes et allergies, temps < 30 min<br>• Endpoints RGPD (export, suppression de compte) |
| **Base de données** | • Import et normalisation de la base de recettes<br>• Référentiel d'ingrédients FR/EN avec synonymes<br>• Index et requêtes de croisement |
| **Mobile** | • Écrans inventaire (CRUD, catégories, péremption, autocomplétion)<br>• Photo → panier à valider → inventaire<br>• Écrans profil/allergies et RGPD (consentement, export, suppression)<br>• Lecteur code-barres/QR + fiche produit Open Food Facts |
| **IA & Data** | • Entraînement et comparaison de modèles (YOLOv8…)<br>• Benchmark contre Gemini<br>• Correspondance labels → référentiel d'ingrédients |
| **Cloud & sécurité** | • Environnement de prod séparé<br>• Limitation de débit, CORS, contrôle d'accès, pare-feu |
| **DevOps** | • Tests back (pytest) dans la CI<br>• Build Android signé, applicationId définitif<br>• Sauvegardes automatiques de la base |
| **Environnement & docs** | • Documentation API publiée, `architecture.md` à jour<br>• Politique de confidentialité<br>• Environnement conteneurisé d'entraînement du modèle |
| **Monitoring** | • Tests de charge de la recommandation<br>• Alertes<br>• Métriques produit : recettes consultées/sauvegardées, taux de correction manuelle |

**Fin de checkpoint** : tests utilisateurs sur la pertinence des recettes.

**Sortie** : un inventaire saisi par texte, photo ou code-barres donne au moins 3 recettes pertinentes qui respectent les filtres ; premier modèle entraîné et mesuré.

---

## Checkpoint 3 : IA intégrée et livraison

**Synchro de départ** : modèle retenu et son format d'export ; budget de latence réparti entre l'app, le réseau et l'inférence (total < 3 s).

| Piste | Tâches |
|---|---|
| **Back-end** | • API de prédiction : réception de l'image, inférence, suppression immédiate de l'image, repli sur Gemini<br>• Cache des résultats |
| **Base de données** | • Historique et statistiques anti-gaspi<br>• Optimisation des requêtes et index pour la prod |
| **Mobile** | • Parcours photo branché sur l'API de prédiction, compression de l'image<br>• Écran de validation rapide (suppression d'un geste, suggestions)<br>• Indicateurs anti-gaspi, alertes de péremption<br>• Nettoyage des services IA expérimentaux (Clarifai, HF, ML Kit) |
| **IA & Data** | • Optimisation (quantification, taille d'entrée) pour passer sous 3 s<br>• Itérations sur le dataset selon le taux de correction<br>• Rapport technique IA (précision, temps d'inférence) |
| **Cloud & sécurité** | • Dimensionnement de l'inférence (CPU/GPU, autoscaling)<br>• Audit de sécurité final |
| **DevOps** | • Conteneur du modèle en prod<br>• Pipeline de release, builds .apk et .ipa |
| **Environnement & docs** | • Documentation d'exploitation<br>• Guide utilisateur |
| **Monitoring** | • Tests de charge de la prédiction<br>• Suivi crash < 1 % et démarrage < 2 s<br>• Tableau de bord des KPI pour la soutenance |

**Fin de checkpoint** : tests finaux et préparation de la soutenance. Le prototype ESP32-CAM, prévu dans la liste du matériel, reste optionnel.

**Sortie** : une photo donne les ingrédients en moins de 3 s avec au moins 85 % de précision ; .apk et .ipa signés ; rapport IA livré.
