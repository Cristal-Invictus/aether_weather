# Aether Weather

Application Flutter pour l’activité n°4 du cours Développement mobile. Elle affiche les conditions actuelles d’une ville en français avec l’API OpenWeather.

## Lancer le projet

Prérequis. Flutter 3.x avec Dart 3.13.4 ou plus récent, un appareil ou émulateur Android configuré, une connexion Internet et une clé [OpenWeather](https://openweathermap.org/appid).

À la racine du projet, créez `.env` à partir du modèle puis remplacez la valeur d’exemple de `OPENWEATHER_API_KEY` par votre clé.

```bash
cp .env.example .env
flutter pub get
flutter run
```

Le fichier `.env` est ignoré par Git et absent de l’archive de remise. Flutter l’inclut comme ressource lors de la compilation locale. Utilisez votre propre clé pour l’atelier et ne partagez pas un binaire qui l’embarque.

## Utilisation

- Saisissez une ville, éventuellement suivie d’un code pays (`Cotonou, BJ`), puis appuyez sur **Obtenir la météo**.
- Les cinq dernières recherches réussies apparaissent sous le champ pendant la session. Appuyez sur une ville pour relancer sa recherche.
- **Utiliser ma position**, dans l’en-tête, demande la localisation Android et charge la météo par coordonnées.
- Après un échec, **Réessayer** relance la dernière recherche. Tirez l’écran vers le bas pour actualiser.

Les horaires sont affichés dans le fuseau de la ville. Les températures minimale et maximale proviennent des données de la période courante d’OpenWeather.

## Architecture

| Fichier | Responsabilité |
| --- | --- |
| `lib/main.dart` | Initialisation Flutter, format français, thème Material 3 et injection Provider |
| `lib/models/weather_model.dart` | Conversion du JSON en données météo |
| `lib/services/weather_service.dart` | Requêtes HTTP, décodage et erreurs OpenWeather |
| `lib/services/location_service.dart` | Autorisations, cache de position et repli Android |
| `lib/controllers/weather_controller.dart` | États observables, historique et relance |
| `lib/views/weather_view.dart` | Écran réactif, sections météo et transitions |
| `lib/widgets/weather_widgets.dart` | Recherche, cartes et affichage des états |
| `lib/utils/weather_utils.dart` | Formatage français, direction du vent, emojis et dégradés |

## Vérifier le projet

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

Les tests utilisent des réponses et positions simulées. Après la création de `.env` à partir du modèle, ils s’exécutent sans clé active.

**Auteur GitHub** · Cristal-Invictus

[Dépôt Aether Weather](https://github.com/Cristal-Invictus/aether_weather) · [Documentation de l’API Current Weather](https://openweathermap.org/api/current)
