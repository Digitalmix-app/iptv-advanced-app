import 'package:flutter/material.dart';
import 'player.dart';
import '../services/m3u_parser.dart';
import '../services/storage.dart';
import '../services/favorites_db.dart';
import '../services/auth_service.dart';
import 'package:provider/provider.dart';
import 'pin.dart';
import 'playlist_manager.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<M3uEntry> _entries = [];
  bool _loading = false;
  final _urlCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSaved();
    _checkPin();
  }

  void _checkPin() async {
    final blocked = await Storage.getString('parental_pin');
    if(blocked!=null && blocked.isNotEmpty){
      // show PIN screen to unlock when app starts
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.push(context, MaterialPageRoute(builder: (_)=> PinScreen()));
      });
    }
  }

  void _loadSaved() async {
    final saved = await Storage.getString('m3u_url') ?? '';
    _urlCtrl.text = saved;
    if(saved.isNotEmpty) _loadFromUrl(saved);
  }

  void _loadFromUrl(String url) async {
    setState(()=> _loading = true);
    try {
      final list = await M3uParser.fromUrl(url);
      setState(()=> _entries = list);
      await Storage.setString('m3u_url', url);
    } catch(e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao carregar lista: \$e')));
    } finally {
      setState(()=> _loading = false);
    }
  }

  void _toggleFavorite(M3uEntry e) async {
    final fav = await FavoritesDB.isFavorite(e.url);
    if(fav) await FavoritesDB.remove(e.url); else await FavoritesDB.add(e);
    setState(()=> {});
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen:false);
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text('IPTV Advanced'),
          bottom: TabBar(tabs: [Tab(text:'TV'), Tab(text:'Séries'), Tab(text:'Filmes'), Tab(text:'Favoritos')]),
          actions: [
            IconButton(icon: Icon(Icons.playlist_play), onPressed: ()=> Navigator.push(context, MaterialPageRoute(builder: (_)=> PlaylistManager()))),
            IconButton(icon: Icon(Icons.logout), onPressed: ()=> auth.signOut()),
          ],
        ),
        body: TabBarView(children: [
          _buildListView(), _buildPlaceholder('Séries'), _buildPlaceholder('Filmes'), _buildFavorites()
        ]),
        floatingActionButton: FloatingActionButton(
          child: Icon(Icons.playlist_add),
          onPressed: ()=> _showAddDialog(),
        ),
      ),
    );
  }

  Widget _buildPlaceholder(String text) => Center(child: Text(text, style: TextStyle(fontSize:20)));

  Widget _buildListView(){
    if(_loading) return Center(child:CircularProgressIndicator());
    if(_entries.isEmpty) return Center(child: Text('Nenhum canal carregado. Adicione uma lista M3U.'));

    return ListView.builder(
      itemCount: _entries.length,
      itemBuilder: (context, idx){
        final e = _entries[idx];
        return ListTile(
          leading: e.logo!=null ? Image.network(e.logo!, width:48, height:48, errorBuilder: (_,__,___)=>Icon(Icons.tv)) : Icon(Icons.tv),
          title: Text(e.title),
          subtitle: Text(e.group ?? ''),
          trailing: FutureBuilder<bool>(
            future: FavoritesDB.isFavorite(e.url),
            builder: (ctx, snap){
              final fav = snap.data ?? false;
              return IconButton(icon: Icon(fav?Icons.star:Icons.star_border), onPressed: ()=> _toggleFavorite(e));
            },
          ),
          onTap: ()=> Navigator.push(context, MaterialPageRoute(builder: (_)=> PlayerScreen(entry: e))),
        );
      },
    );
  }

  Widget _buildFavorites(){
    return FutureBuilder<List<Map<String,dynamic>>>(
      future: FavoritesDB.all(),
      builder: (ctx, snap){
        if(!snap.hasData) return Center(child:CircularProgressIndicator());
        final items = snap.data!;
        if(items.isEmpty) return Center(child: Text('Nenhum favorito'));
        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (c,i){
            final row = items[i];
            final e = M3uEntry(title: row['title'], url: row['url'], group: row['group'], logo: row['logo']);
            return ListTile(
              title: Text(e.title),
              subtitle: Text(e.group ?? ''),
              onTap: ()=> Navigator.push(context, MaterialPageRoute(builder: (_)=> PlayerScreen(entry: e))),
            );
          },
        );
      },
    );
  }

  void _showAddDialog(){
    showDialog(context: context, builder: (context){
      return AlertDialog(
        title: Text('Adicionar M3U URL'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: _urlCtrl, decoration: InputDecoration(labelText: 'URL da lista M3U')),
        ]),
        actions: [
          TextButton(onPressed: ()=> Navigator.pop(context), child: Text('Cancelar')),
          ElevatedButton(onPressed: (){
            final url = _urlCtrl.text.trim();
            Navigator.pop(context);
            if(url.isNotEmpty) _loadFromUrl(url);
          }, child: Text('Carregar')),
        ],
      );
    });
  }
}
