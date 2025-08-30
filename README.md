# Application Quran - Mahmoud Khalil Al-Hussary v2.0

Une application Flutter avancée pour écouter les récitations du Saint Coran par le célèbre récitateur **Sheikh Mahmoud Khalil Al-Hussary** avec l'API officielle Quran.com.

## 🎯 Fonctionnalités Principales

### 🎵 Audio Avancé
- **Streaming haute qualité** via l'API Quran.com v4
- **Téléchargement offline** pour écoute sans connexion
- **Contrôles en arrière-plan** avec notifications système
- **Reprise automatique** là où vous vous êtes arrêté

### 📚 Mode Muʿallim (Enseignement)
- **Répétition par verset** configurable (1-10 fois)
- **Pause personnalisable** entre les versets
- **Navigation verset par verset**
- **Idéal pour la mémorisation**

### ⏰ Fonctionnalités Utiles
- **Minuteur d'arrêt** (15min, 30min, 1h)
- **Interface moderne** avec Material Design 3
- **Texte arabe Uthmani** de Tanzil.net
- **Cache intelligent** pour les performances

### 🎨 Interface Utilisateur
- **Design islamique** avec couleurs vertes apaisantes
- **Navigation intuitive** entre les sourates
- **Indicateurs visuels** pour les téléchargements
- **Contrôles gestuels** avancés

## Récitateur

**Sheikh Mahmoud Khalil Al-Hussary** (1917-1980) était l'un des plus grands récitateurs du Coran au monde. Sa voix mélodieuse et sa récitation précise ont touché des millions de cœurs à travers le monde.

## Installation

1. Clonez ce repository
2. Installez les dépendances :
   ```bash
   flutter pub get
   ```
3. Lancez l'application :
   ```bash
   flutter run
   ```

## 🔧 Configuration

L'application utilise maintenant les **endpoints publics** de Quran.com - aucune configuration API n'est requise ! L'application fonctionne directement sans clés d'authentification.

## 📦 Dépendances Principales

- `just_audio`: Lecture audio avancée
- `audio_service`: Contrôles en arrière-plan
- `audio_session`: Gestion des sessions audio
- `flutter_cache_manager`: Cache intelligent
- `dio`: Requêtes HTTP optimisées
- `hive`: Stockage local rapide
- `provider`: Gestion d'état

## 📁 Structure du Projet

```
lib/
├── config/          # Configuration (API, constantes)
├── models/          # Modèles de données (Chapter, Verse, etc.)
├── services/        # Services (API, audio, cache)
├── screens/         # Écrans de l'application
├── widgets/         # Composants UI réutilisables
├── utils/           # Utilitaires et helpers
└── main.dart        # Point d'entrée de l'application
```

## 🚀 Guide d'Utilisation

### Première Utilisation
1. **Lancez l'application** - Elle se connectera automatiquement à l'API Quran.com
2. **Parcourez les sourates** - Liste complète des 114 sourates
3. **Écoutez en streaming** - Appuyez sur le bouton play pour écouter
4. **Téléchargez pour offline** - Utilisez l'icône de téléchargement

### Mode Muʿallim (Enseignement)
1. **Activez le mode** - Menu ⋮ → Mode Muʿallim
2. **Configurez la répétition** - Choisissez combien de fois répéter chaque verset
3. **Écoutez et mémorisez** - L'application répétera automatiquement

### Fonctionnalités Avancées
- **Minuteur d'arrêt** - Menu ⋮ → Minuteur d'arrêt
- **Contrôles en arrière-plan** - Utilisez les notifications système
- **Cache intelligent** - Les sourates écoutées sont mises en cache automatiquement

## Contribution

Les contributions sont les bienvenues ! N'hésitez pas à ouvrir une issue ou soumettre une pull request.

## Licence

Ce projet est sous licence MIT.
