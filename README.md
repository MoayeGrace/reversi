# Reversi

Jeu de plateau **Reversi (Othello)** développé en **Flutter**, jouable à deux joueurs sur un même appareil.
Le projet met l'accent sur l'implémentation "from scratch" de la logique du jeu (validation des coups, retournement des pions, calcul des scores, détection de fin de partie), sans moteur de jeu tiers.

![Flutter](https://img.shields.io/badge/Flutter-3.24-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.5-0175C2?logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Desktop%20%7C%20Web-lightgrey)

## Sommaire

- [Aperçu](#aperçu)
- [Fonctionnalités](#fonctionnalités)
- [Règles du jeu](#règles-du-jeu)
- [Logique mathématique du jeu](#logique-mathématique-du-jeu)
- [Architecture du projet](#architecture-du-projet)
- [Stack technique](#stack-technique)
- [Installation et lancement](#installation-et-lancement)
- [Pistes d'amélioration](#pistes-damélioration)

## Aperçu

| Accueil | Début de partie |
|---|---|
| ![Écran d'accueil](assets/images_git/accueil.png) | ![Début de partie](assets/images_git/debut_jeu.png) |

| Partie en cours | Fin de partie |
|---|---|
| ![Partie en cours](assets/images_git/jeu_en_cours.png) | ![Fin de partie](assets/images_git/jeu_termine.png) |

## Fonctionnalités

- Plateau de jeu 8x8 fidèle aux règles officielles du Reversi/Othello
- Mode 2 joueurs en local (tour par tour sur le même appareil)
- Validation des coups en temps réel (un coup n'est jouable que s'il retourne au moins un pion adverse)
- Retournement automatique des pions capturés dans les 8 directions
- Calcul et affichage du score de chaque joueur en direct
- Détection automatique de fin de partie et annonce du vainqueur (ou de l'égalité)
- Message d'avertissement animé en cas de coup invalide
- Ambiance sonore : musique de fond et effets sonores (pose de pion, retournement)
- Écran d'accueil avec navigation vers la partie, bouton quitter
- Icône d'application et écran de démarrage (splash screen) personnalisés

## Règles du jeu

- Chaque joueur possède une couleur : **Noir** commence, puis **Blanc**.
- La partie démarre avec 4 pions au centre du plateau (2 noirs, 2 blancs, placés en diagonale).
- Un coup n'est valide que s'il permet d'encadrer une ou plusieurs rangées de pions adverses — horizontalement, verticalement ou en diagonale — entre le pion posé et un autre pion de sa propre couleur.
- Tous les pions adverses ainsi encadrés sont retournés et changent de couleur.
- Si un joueur n'a aucun coup valide, il passe son tour.
- La partie se termine lorsque plus aucun coup n'est possible pour aucun des deux joueurs (plateau plein ou blocage total).
- Le joueur qui possède le plus de pions de sa couleur à la fin remporte la partie.

## Logique mathématique du jeu

Toute la logique du jeu est implémentée dans [`lib/pages/game.dart`](lib/pages/game.dart), dans la classe `_GameBoardState`.

### Représentation du plateau

Le plateau est modélisé par une matrice 8x8 :

```dart
List<List<String?>> board; // 'B' = pion Noir, 'W' = pion Blanc, null = case vide
```

### Parcours par vecteurs directionnels

La règle du Reversi ("encadrer des pions adverses") revient à un problème de parcours de matrice dans les 8 directions possibles autour d'une case. Ces directions sont représentées par des vecteurs `(dx, dy)` :

```dart
List<List<int>> directions = [
  [-1, 0], [1, 0], [0, -1], [0, 1],   // haut, bas, gauche, droite
  [-1, -1], [-1, 1], [1, -1], [1, 1], // diagonales
];
```

Pour une case `(row, col)` jouée, l'algorithme applique le même principe dans chacune des 8 directions :

1. Avancer case par case dans la direction `(dx, dy)` à partir de `(row + dx, col + dy)`.
2. Tant que la case contient un pion **adverse**, continuer à avancer et mémoriser qu'un pion adverse a été traversé.
3. S'arrêter dès qu'on sort du plateau, qu'on rencontre une case vide, ou qu'on rencontre un pion de **sa propre couleur**.
4. Le coup (ou le retournement) n'est valide dans cette direction que si on s'est arrêté sur un pion de sa propre couleur **après** avoir traversé au moins un pion adverse.

Cette logique est utilisée par deux fonctions complémentaires :

- **`isValidMove(row, col)`** : simule ce parcours dans les 8 directions pour déterminer si poser un pion sur `(row, col)` capturerait au moins une rangée adverse. Le coup est légal dès qu'une seule direction valide est trouvée.
- **`_flipOpponentTokens(row, col)`** : rejoue le même parcours mais, cette fois, retourne réellement (`board[x][y] = couleur du joueur`) chaque pion adverse traversé, et retourne le nombre total de pions capturés.

```dart
bool isValidMove(int row, int col) {
  for (var dir in directions) {
    int dx = dir[0], dy = dir[1];
    int x = row + dx, y = col + dy;
    bool foundOpponentToken = false;

    while (_isValidPosition(x, y) && board[x][y] != null && board[x][y] != currentPlayer) {
      foundOpponentToken = true;
      x += dx; y += dy;
    }

    if (foundOpponentToken && _isValidPosition(x, y) && board[x][y] == currentPlayer) {
      return true;
    }
  }
  return false;
}
```

### Calcul du score

Le score n'est pas recalculé en comptant tout le plateau à chaque coup : il est mis à jour de façon incrémentale, ce qui est plus efficace et directement dérivé du nombre de pions retournés à l'instant `t` :

```dart
int flippedCount = _flipOpponentTokens(row, col);

if (isPlayer1Turn) {
  player1Score += flippedCount + 1; // +1 pour le pion qui vient d'être posé
  player2Score -= flippedCount;     // les pions perdus par l'adversaire
} else {
  player2Score += flippedCount + 1;
  player1Score -= flippedCount;
}
```

### Détection de fin de partie

`_isGameOver()` balaie l'intégralité du plateau (complexité O(n²) sur une grille 8x8, donc négligeable) et applique `isValidMove` à chaque case vide restante. Si aucune case ne permet le moindre coup valide, la partie est déclarée terminée et le joueur ayant le score le plus élevé est désigné vainqueur (égalité possible).

## Architecture du projet

```
lib/
├── main.dart              # Point d'entrée de l'application, MaterialApp
└── pages/
    ├── home.dart           # Écran d'accueil (Jouer / Quitter)
    ├── game.dart           # Écran de jeu : plateau, règles, scores, audio
    └── animations.dart     # Composants d'animation utilisés dans l'UI

assets/
├── images/                 # Images et GIFs utilisés dans l'application
├── images_git/             # Captures d'écran utilisées dans ce README
└── audio/                  # Musiques et effets sonores
```

## Stack technique

- **[Flutter](https://flutter.dev/)** 3.24 / **Dart** 3.5 — SDK requis : `>=3.4.1 <4.0.0`
- [`audioplayers`](https://pub.dev/packages/audioplayers) — gestion de la musique de fond et des effets sonores
- [`animated_text_kit`](https://pub.dev/packages/animated_text_kit) — animation du message "coup invalide"
- [`flutter_native_splash`](https://pub.dev/packages/flutter_native_splash) — écran de démarrage natif personnalisé
- [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons) — icône d'application personnalisée
- [`flutter_lints`](https://pub.dev/packages/flutter_lints) — règles d'analyse statique du code

Multiplateforme : Android, iOS, Web, Windows, macOS et Linux (dossiers de configuration présents dans le dépôt).

## Installation et lancement

### Prérequis

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installé (channel stable)
- Un émulateur/simulateur, un navigateur, ou un appareil physique connecté

### Étapes

```bash
# 1. Cloner le dépôt
git clone https://github.com/<ton-pseudo>/reversi.git
cd reversi

# 2. Installer les dépendances
flutter pub get

# 3. Lancer l'application
flutter run
```

Pour lister les appareils disponibles (émulateurs, navigateurs, etc.) :

```bash
flutter devices
```

## Pistes d'amélioration

- Mode solo contre une IA (algorithme minimax / élagage alpha-bêta)
- Suggestion visuelle des coups possibles sur le plateau
- Historique des coups et fonction "annuler"
- Sauvegarde de partie et statistiques de victoires
- Jeu en ligne entre deux appareils
