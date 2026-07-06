import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with WidgetsBindingObserver {
  late AudioPlayer _audioPlayer;

//pour géréer le son

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _playAudio();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> stop() async {
    await _audioPlayer.stop();
  }

  void _playAudio() async {
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    await _audioPlayer.play(AssetSource('audio/music1.mp3'));
  }

//page à afficher
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image:
                AssetImage("assets/images/forêt1.gif"), // Chemin vers l'image
            fit: BoxFit.cover, // Pour que l'image couvre tout l'arrière-plan
          ),
        ),
        child: Column(
          children: [
            SizedBox(height: 200),
            Container(
              decoration: BoxDecoration(),
              margin: const EdgeInsets.all(10.0),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'BIENVENUE DANS REVERSI',
                      style: TextStyle(
                        fontSize: 35,
                        color: Color.fromARGB(197, 3, 105, 169),
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 100),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                            side: BorderSide(color: Colors.green)),
                        padding:
                            EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.play_arrow,
                            size: 40,
                          ),
                          SizedBox(width: 20),
                          Text("Jouer",
                              style: TextStyle(
                                fontSize: 30,
                              ))
                        ],
                      ),
                      onPressed: () {
                        Navigator.push(context,
                            MaterialPageRoute(builder: (context) => Game()));
                             _audioPlayer.stop();
                      },
                     
                     
                    ),  SizedBox(height: 50),
                        ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                            
                            side: BorderSide(color: Colors.green)),
                        padding:
                            EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.close,
                            size: 40,
                          ),
                          SizedBox(width: 20),
                          Text("Quitter",
                              style: TextStyle(
                                fontSize: 30,
                              ))
                        ],
                      ),
                      onPressed: () {
                        _audioPlayer.stop();
                        // Quitte l'application avec le code de retour 0
                        SystemChannels.platform
                            .invokeMethod('SystemNavigator.pop');
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
