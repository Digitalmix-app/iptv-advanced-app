import 'package:flutter/material.dart';
import 'package:better_player/better_player.dart';
import '../services/m3u_parser.dart';

class PlayerScreen extends StatefulWidget {
  final M3uEntry entry;
  PlayerScreen({required this.entry});
  @override
  _PlayerScreenState createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  BetterPlayerController? _controller;

  @override
  void initState(){
    super.initState();
    BetterPlayerConfiguration betterPlayerConfiguration = BetterPlayerConfiguration(
      aspectRatio: 16/9,
      autoPlay: true,
      allowedScreenSleep: false,
      controlsConfiguration: BetterPlayerControlsConfiguration(enablePlaybackSpeed: true),
    );
    BetterPlayerDataSource dataSource = BetterPlayerDataSource(
      BetterPlayerDataSourceType.network,
      widget.entry.url,
      useAsmsSubtitles: false,
    );
    _controller = BetterPlayerController(betterPlayerConfiguration);
    _controller!.setupDataSource(dataSource);
  }

  @override
  void dispose(){
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(title: Text(widget.entry.title), actions: [
        IconButton(icon: Icon(Icons.cast), onPressed: (){
          // Placeholder: implement Chromecast casting with native bridge
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Casting: função experimental (ver README)')));
        })
      ]),
      body: Center(
        child: AspectRatio(
          aspectRatio: 16/9,
          child: BetterPlayer(controller: _controller!),
        ),
      ),
    );
  }
}
