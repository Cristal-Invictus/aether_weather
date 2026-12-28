# Aether Weather

Application météo développée avec **Flutter**. Elle récupère la position de l'utilisateur, interroge l'API **OpenWeather** et affiche les conditions météorologiques actuelles dans une interface en français.

## Fonctionnalités

- Récupération de la position géographique avec le GPS.
- Vérification de l'activation du service de localisation et des autorisations.
- Utilisation d'une position récente en cache lorsque cela est possible.
- Récupération des données météo à partir des coordonnées GPS.
- Affichage de la température, du ressenti, des températures minimale et maximale, de l'humidité, de la pression atmosphérique et de la vitesse du vent.
- Affichage de la description météo et de l'icône correspondante.
- Actualisation des données par le bouton de rafraîchissement ou en tirant l'écran vers le bas.
- Gestion des erreurs de localisation, de connexion et de réponse de l'API.

## Technologies

- **Flutter / Dart**
- **Geolocator** : accès à la localisation de l'appareil.
- **HTTP** : requêtes vers l'API OpenWeather.
- **flutter_dotenv** : chargement de la clé API depuis un fichier d'environnement.
- **OpenWeather Current Weather API** : données météorologiques.

## Prérequis

- Flutter installé et configuré.
- Un appareil Android ou un émulateur compatible.
- Une connexion Internet.
- Une clé API OpenWeather.

## Installation

1. Clonez le dépôt :

   ```bash
   git clone https://github.com/Cristal-Invictus/aether_weather.git
   cd aether_weather
   ```

2. Installez les dépendances :

   ```bash
   flutter pub get
   ```

3. Créez un fichier `.env` à la racine du projet, à partir du modèle :

   ```bash
   cp .env.example .env
   ```

4. Ajoutez votre clé API OpenWeather dans le fichier `.env` :

   ```env
   OPENWEATHER_API_KEY=votre_cle_api
   ```

   Remplacez `votre_cle_api` par votre propre clé. **Ne publiez jamais le fichier `.env` ni votre clé API.**

5. Lancez l'application :

   ```bash
   flutter run
   ```

## Autorisations Android

L'application doit pouvoir accéder à la localisation et à Internet. Vérifiez la présence des autorisations nécessaires dans `android/app/src/main/AndroidManifest.xml`, notamment :

- `android.permission.ACCESS_FINE_LOCATION`
- `android.permission.ACCESS_COARSE_LOCATION`
- `android.permission.INTERNET`

L'autorisation de localisation doit également être accordée à l'application dans les paramètres de l'appareil.

## Vérifications

Pour analyser le code et exécuter les tests :

```bash
dart format lib test
flutter analyze
flutter test
```

## Structure du projet

```text
lib/
├── models/
│   └── weather_model.dart
├── screens/
│   └── home_screen.dart
├── services/
│   ├── location_service.dart
│   └── weather_service.dart
└── main.dart
```

- **models** : représentation des données météo reçues de l'API.
- **screens** : interface principale de l'application.
- **services** : gestion de la localisation et des requêtes météo.

## API

Les données météorologiques sont fournies par [OpenWeather](https://openweathermap.org/).

## Auteur

**Cristal-Invictus**

Dépôt GitHub : https://github.com/Cristal-Invictus/aether_weather

