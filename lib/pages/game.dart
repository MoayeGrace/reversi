import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'home.dart';

void main() {
  runApp(Game());
}

class Game extends StatefulWidget {
  @override
  _ReversiGameState createState() => _ReversiGameState();
}

//classe pour gérer le song
class AudioManager {
  static final AudioManager _instance = AudioManager._internal();
  final AudioPlayer _audioPlayer1 = AudioPlayer();
  factory AudioManager() => _instance;

  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentFile;

  //lire le song en boucle
  AudioManager._internal();
  Future<void> play(String fileName) async {
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    await _audioPlayer.play(AssetSource('audio/$fileName'));
  }

  //lire le petits bruits une seule fois
  Future<void> play1(String fileName) async {
    await _audioPlayer1.setReleaseMode(ReleaseMode.stop);
    await _audioPlayer1.play(AssetSource('audio/$fileName'));
  }

  Future<void> stop(String fileName) async {
    if (_currentFile == fileName) {
      await _audioPlayer.setReleaseMode(ReleaseMode.stop);
      await _audioPlayer.stop();
      _currentFile = null;
    }
  }

  //arrêter la musique du jeu
  Future<void> stopsound() async {
    await _audioPlayer.stop();
  }
//faire une pause
  Future<void> pause() async {
    await _audioPlayer.pause();
  }
//reprendre
  Future<void> resume() async {
    await _audioPlayer.resume();
  }
}

//la plateforme qui vas accueillir le jeu
class _ReversiGameState extends State<Game> {
  int player1Score = 0; // Initial score
  int player2Score = 0;
  bool isPlayer1Turn = true; //indique c'est à qui le tour
  final AudioManager _audioManager = AudioManager();
  @override
  void initState() {
    super.initState();
    _audioManager.play('music3.mp3');
  }

//mettre à jour les scores
  void updateScores(int p1Score, int p2Score) {
    setState(() {
      player1Score = p1Score;
      player2Score = p2Score;
    });
  }

  //change celui pour qui est le tour
  void switchTurn() {
    setState(() {
      isPlayer1Turn = !isPlayer1Turn;
    });
  }

//afficher une boîte de dialogue pour demander si l'utilisateur est sûr de vouloir sortir
  void _issure() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Color.fromARGB(255, 231, 248, 231),
          shadowColor: const Color.fromARGB(255, 222, 244, 222),
          title: Text(
            'Êtes vous sûr de vouloir quitter ?',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
          ),
          content: Container(
              decoration: BoxDecoration(),
              child: Row(children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          Colors.orange, // Couleur d'arrière-plan du bouton
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                          side: BorderSide(color: Colors.green)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.close,
                        ),
                        SizedBox(width: 20),
                        Text("Non", style: TextStyle())
                      ],
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                SizedBox(width: 20),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                          side: BorderSide(color: Colors.green)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check,
                        ),
                        SizedBox(width: 20),
                        Text("Oui", style: TextStyle())
                      ],
                    ),
                    onPressed: () {
                      _audioManager.stopsound();
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => MyHomePage()));
                    },
                  ),
                )
              ])),
        );
      },
    );
  }

//l'affichage de la page 2
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reversi Game',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: false,
      ),
      home: Scaffold(
          appBar: AppBar(
            backgroundColor: Color.fromARGB(255, 252, 227, 189),
            elevation: 0,
            flexibleSpace: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40)),
                gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Color.fromARGB(237, 239, 149, 89),
                      Color.fromARGB(255, 255, 153, 27)
                    ]),
              ),
            ),
            centerTitle: true,
            title: Text("Plateforme Reversi"),
            leading: IconButton(
              icon: Icon(Icons.home),
              onPressed: () {
                _issure();
              },
              color: Colors.white,
            ),
          ),
          body: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage("assets/images/image2.jpg"),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8.0, vertical: 16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Container pour le joueur 1
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  spreadRadius: 3,
                                  blurRadius: 5,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            padding: EdgeInsets.all(8),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: Colors.blue,
                                  child: Icon(
                                    Icons.person,
                                    size: 24,
                                    color: Colors.black,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Joueur 1',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white),
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      '  Points: $player1Score',
                                      style: TextStyle(
                                          fontSize: 14, color: Colors.white),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Container pour le joueur 2
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  spreadRadius: 3,
                                  blurRadius: 5,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            padding: EdgeInsets.all(8),
                            child: Row(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'Joueur 2',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      'Points: $player2Score',
                                      style: TextStyle(fontSize: 14),
                                    ),
                                  ],
                                ),
                                SizedBox(width: 8),
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor:
                                      Color.fromARGB(255, 255, 153, 27),
                                  child: Icon(
                                    Icons.person,
                                    size: 24,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    //afficher la game board
                    Expanded(
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GameBoard(updateScores: updateScores),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )),
    );
  }
}


//code qui gère les joueurs
class PlayerInterface extends StatelessWidget {
  final String player;
  final int score;

  const PlayerInterface({required this.player, required this.score});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          player,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),
        Text('Points: $score'), // Affiche les points du joueur
        SizedBox(height: 10),
        Container(
          width: 50,
          height: 50,
          color: player == 'Player 1' ? Colors.black : Colors.white,
          child: Center(
            child: Icon(
              Icons.circle,
              color: player == 'Player 1' ? Colors.white : Colors.black,
            ),
          ),
        ),
      ],
    );
  }
}

//code qui gère la logique et les règles du jeu
class GameBoard extends StatefulWidget {
  final Function(int, int) updateScores;

  GameBoard({required this.updateScores});

  @override
  _GameBoardState createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard> {
  final AudioManager _audioManager = AudioManager();

  static const int boardSize = 8;
  List<List<String?>> board;
  bool isPlayer1Turn = true; //savoir si c'est le tour du joueur 1
  int player1Score =
      2; //  score Initial(en interne c'est le nombre de boules au départ)
  int player2Score = 2;

  _GameBoardState()
      : board = List.generate(
            boardSize, (_) => List.generate(boardSize, (_) => null));

  @override
  void initState() {
    super.initState();
    // Initialise la board avec les positions initiales
    board[3][3] = 'W';
    board[3][4] = 'B';
    board[4][3] = 'B';
    board[4][4] = 'W';
  }

  //vérifie si le jeu est terminé
  bool _isGameOver() {
    for (int row = 0; row < boardSize; row++) {
      for (int col = 0; col < boardSize; col++) {
        if (board[row][col] == null && (isValidMove(row, col))) {
          return false;
        }
      }
    }
    return true;
  }
//on affiche le vainqueur
  void _showGameOverDialog() {
    String winner;
    if (player1Score > player2Score) {
      winner = 'joueur 1 ';
    } else if (player2Score > player1Score) {
      winner = 'Joueur 2 ';
    } else {
      winner = 'Egalité';
    }

    //afficher une boîte de dialogue quand le jeu est terminé
   
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Partie Terminée',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          content: Container(
            height: 280,
            child: Column(
              children: [
                // Contenu pour le joueur 1
                Container(
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        spreadRadius: 3,
                        blurRadius: 5,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  padding: EdgeInsets.all(8),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.orange,
                        child: Icon(
                          Icons.person,
                          size: 24,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Joueur 1',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            '  Points: $player1Score',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10),
                // Contenu pour le joueur 2
                Container(
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        spreadRadius: 3,
                        blurRadius: 5,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  padding: EdgeInsets.all(8),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.orange,
                        child: Icon(
                          Icons.person,
                          size: 24,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Joueur 2',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            '  Points: $player2Score',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10),
                // Contenu pour le gagnant
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        spreadRadius: 3,
                        blurRadius: 5,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  padding: EdgeInsets.all(8),
                  child: Row(
                    children: [
                      // Image à l'extrême gauche
                      Image.asset(
                        "assets/images/trophee.gif",
                        height: 80,
                        width: 80,
                      ),
                      SizedBox(width: 8),
                      // Logo du joueur à l'extrême gauche
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.orange,
                        child: Icon(
                          Icons.person,
                          size: 24,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // Nom du gagnant au milieu
                            Text(
                              'Gagnant: ',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(height: 5),
                            // Points du gagnant au milieu
                            Text(
                              '  $winner',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10),
              ],
            ),
          ),
          actions: [
            Container(
                height: 100,
                decoration: BoxDecoration(),
                child: Row(children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          Colors.orange, // Couleur d'arrière-plan du bouton
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                          side: BorderSide(color: Colors.green)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.home,
                          color: Colors.white,
                        ),
                        Text("Accueil", style: TextStyle(color: Colors.white))
                      ],
                    ),
                    onPressed: () {
                      _audioManager.stopsound();
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => MyHomePage()));
                    },
                  ),
                  SizedBox(width: 40),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                          side: BorderSide(color: Colors.green)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.refresh, color: Colors.white),
                        Text("Reprendre", style: TextStyle(color: Colors.white))
                      ],
                    ),
                    onPressed: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (context) => Game()));
                    },
                  ),
                ])),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsetsDirectional.symmetric(
                      horizontal: 20, vertical: 20),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        spreadRadius: 3,
                        blurRadius: 5,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Text(
                        "Tour de",
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                      SizedBox(width: 20),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: isPlayer1Turn ? Colors.black : Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),

                // Passez au tour du joueur suivant
              ],
            ),
            SizedBox(height: 50),
            AspectRatio(
              aspectRatio: 1, // Pour s'assurer que le plateau de jeu est carré
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: boardSize,
                ),
                itemBuilder: (BuildContext context, int index) {
                  int row = index ~/ boardSize;
                  int col = index % boardSize;
                  return GestureDetector(
                    onTap: () => _handleTap(row, col),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: Colors
                                .black), // Bordure noire autour de chaque case
                        color: Colors.green,
                      ),
                      child: Center(
                        child: board[row][col] == null
                            ? null
                            : Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: board[row][col] == 'B'
                                      ? Colors.black
                                      : Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                      ),
                    ),
                  );
                },
                itemCount: boardSize * boardSize,
              ),
            ),
          ],
        ),
      ),
    );
  }

//règles pour les coups possibles et la fin du jeu
  void _handleTap(int row, int col) {
    if (board[row][col] != null) return;

    setState(() {
      // Vérifiez si le coup est légal
      if (isValidMove(row, col)) {
        //mettre en son de retournement et s'arrêter
        _audioManager.play1('reverse.wav');
        // Placez le jeton du joueur dans la case
        board[row][col] = isPlayer1Turn ? 'B' : 'W';

        // Retournez les jetons adverses dans toutes les directions appropriées
        //mettre en son de retournement et s'arrêter
        _audioManager.play1('reverse.wav');
        int flippedCount = _flipOpponentTokens(row, col);

        // Mettez à jour le score
        if (isPlayer1Turn) {
          player1Score += flippedCount + 1; // compte le jeton placé
          player2Score -= flippedCount;
        } else {
          player2Score += flippedCount + 1; // compte le jeton placé
          player1Score -= flippedCount;
        }
        widget.updateScores(player1Score, player2Score);
        // Passez au tour du joueur suivant
        isPlayer1Turn = !isPlayer1Turn;

        // Vérifiez si le jeu est terminé
        if (_isGameOver()) {
          _showGameOverDialog();
        }
      } else {
        showDialog(
          context: context,
          barrierDismissible:
              false, // Empêche de fermer la boîte de dialogue en cliquant à l'extérieur
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: Colors.transparent,
              content: Container(
                height: 40,
                alignment: Alignment.center,
                child: AnimatedTextKit(
                  animatedTexts: [
                    RotateAnimatedText(
                      'Coup invalide',
                      textStyle: TextStyle(
                        fontSize: 30,
                        color: Colors.white,
                        backgroundColor: Colors.red.withOpacity(0.8),
                      ),
                      duration: Duration(milliseconds: 1000),
                    ),
                  ],
                  isRepeatingAnimation: false,
                  totalRepeatCount: 1,
                  onFinished: () async {
                    // Attendre la fin de l'animation avant de fermer la boîte de dialogue
                    await Future.delayed(
                        Duration(milliseconds: 0)); // Attendre 0.5 seconde
                    Navigator.of(context).pop(); // Fermer la boîte de dialogue
                  },
                ),
              ),
            );
          },
        );
      }
    });
  }

  bool isValidMove(int row, int col) {
    // Liste des huit directions (haut, bas, gauche, droite, diagonales)
    List<List<int>> directions = [
      [-1, 0], [1, 0], [0, -1], [0, 1], // haut, bas, gauche, droite
      [-1, -1], [-1, 1], [1, -1], [1, 1], // diagonales
    ];

    // Vérifiez chaque direction
    for (var dir in directions) {
      int dx = dir[0];
      int dy = dir[1];
      bool foundOpponentToken = false;
      int x = row + dx;
      int y = col + dy;

      // Continuez dans la direction tant que vous trouvez des jetons adverses
      while (_isValidPosition(x, y) &&
          board[x][y] != null &&
          board[x][y] != (isPlayer1Turn ? 'B' : 'W')) {
        foundOpponentToken = true;
        x += dx;
        y += dy;
      }

      // Si un jeton du joueur est trouvé après des jetons adverses, le coup est légal
      if (foundOpponentToken &&
          _isValidPosition(x, y) &&
          board[x][y] == (isPlayer1Turn ? 'B' : 'W')) {
        return true;
      }
    }

    return false; // Aucun coup légal trouvé dans aucune direction
  }

  bool _isValidPosition(int row, int col) {
    return row >= 0 && row < boardSize && col >= 0 && col < boardSize;
  }

  int _flipOpponentTokens(int row, int col) {
    // Liste des huit directions (haut, bas, gauche, droite, diagonales)
    List<List<int>> directions = [
      [-1, 0], [1, 0], [0, -1], [0, 1], // haut, bas, gauche, droite
      [-1, -1], [-1, 1], [1, -1], [1, 1], // diagonales
    ];

    int flippedCount = 0;

    // Parcourez chaque direction
    for (var dir in directions) {
      int dx = dir[0];
      int dy = dir[1];
      int x = row + dx;
      int y = col + dy;
      bool foundOpponentToken = false;

      // Continuez dans la direction tant que vous trouvez des jetons adverses
      while (_isValidPosition(x, y) &&
          board[x][y] != null &&
          board[x][y] != (isPlayer1Turn ? 'B' : 'W')) {
        foundOpponentToken = true;
        x += dx;
        y += dy;
      }

      // Si un jeton du joueur est trouvé après des jetons adverses, retournez les jetons adverses dans cette direction
      if (foundOpponentToken &&
          _isValidPosition(x, y) &&
          board[x][y] == (isPlayer1Turn ? 'B' : 'W')) {
        x = row + dx;
        y = col + dy;
        while (board[x][y] != (isPlayer1Turn ? 'B' : 'W')) {
          board[x][y] = isPlayer1Turn ? 'B' : 'W';
          flippedCount++;
          x += dx;
          y += dy;
        }
      } //sinon on écrit que le coup n'est pas possible
    }
    return flippedCount;
  }
}
