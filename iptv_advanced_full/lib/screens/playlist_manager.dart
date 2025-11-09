import 'package:flutter/material.dart';
import '../services/storage.dart';

// Simple playlist manager: save multiple M3U URLs with names
class PlaylistManager extends StatefulWidget {
  @override
  _PlaylistManagerState createState() => _PlaylistManagerState();
}

class _PlaylistManagerState extends State<PlaylistManager> {
  final _name = TextEditingController();
  final _url = TextEditingController();
  List<Map<String,String>> _lists = [];

  @override
  void initState(){
    super.initState();
    _load();
  }

  void _load() async {
    final raw = await Storage.getString('playlists') ?? '[]';
    setState(()=> _lists = List<Map<String,String>>.from((raw.isNotEmpty) ? (jsonDecode(raw)) : []);
  }

  void _add() async {
    final nm = _name.text.trim();
    final u = _url.text.trim();
    if(nm.isEmpty || u.isEmpty) return;
    _lists.add({'name':nm,'url':u});
    await Storage.setString('playlists', jsonEncode(_lists));
    setState(()=> {});
    _name.clear(); _url.clear();
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(title: Text('Gerenciar Playlists')),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(children: [
          TextField(controller: _name, decoration: InputDecoration(labelText: 'Nome')),
          TextField(controller: _url, decoration: InputDecoration(labelText: 'URL M3U')),
          SizedBox(height:8),
          ElevatedButton(onPressed: _add, child: Text('Adicionar')),
          Expanded(child: ListView.builder(
            itemCount: _lists.length,
            itemBuilder: (c,i) => ListTile(title: Text(_lists[i]['name']!), subtitle: Text(_lists[i]['url']!)),
          ))
        ]),
      ),
    );
  }
}
