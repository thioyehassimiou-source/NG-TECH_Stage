# L'Odyssée

Jeu de plateau mobile en spirale développé avec **Flutter** (« *Tous les pas en arrière ne sont pas une perte* »).

## Fonctionnalités

- **Écran d'accueil** avec logo en spirale animé, citation, accès rapide à *Jouer*, *Règles* et *Paramètres*.
- **3 modes de jeu** :
  - **vs Virtuel** : affrontez de 1 à 3 bots intelligents.
  - **Passer & Jouer** : multijoueur local jusqu'à 4 joueurs sur le même appareil.
  - **Sur Mesure** : mixez humains & bots, personnalisez le nombre de cases (30, 42, 60), la fréquence des bonus/malus/événements, l'arrivée exacte et les raccourcis.
- **Plateau en spirale interactif (`CustomPainter`)** :
  - Tracé en spirale fluide convergeant vers la case centrale dorée **FINISH**.
  - Cases spéciales : **Bonus** (`+5`, `+7`, `+10`), **Malus** (`-5`, `-10`), **Événements / Raccourcis** (`⚡`, `🌀`, `🎲` rejouer, bouclier, téléportation).
  - Dé animé (rotation + rebond) et déplacement case par case des pions selon la vitesse choisie (*Lent*, *Normal*, *Rapide*).
- **Écran de victoire & podium** : confettis animés, classement final et statistiques détaillées de la partie (lancers, bonus, malus, reculs).
- **Audio intégré** : musique de fond douce et effets sonores (dé, pas, bonus, malus, événement, victoire) générés en `.wav`.
- **Personnalisation & i18n** : profils joueurs (nom, couleur, avatar), persistance locale (`shared_preferences`) et support **Français / English**.

## Lancer le projet

```bash
flutter pub get
flutter run
```

## Exécuter les tests

```bash
flutter test
```
