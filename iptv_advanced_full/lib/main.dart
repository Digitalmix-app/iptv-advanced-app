import 'package:flutter/material.dart';
import 'screens/home.dart';
import 'screens/auth.dart';
import 'services/storage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'services/favorites_db.dart';

// NOTE: Add your Firebase configuration files (google-services.json) to android/app
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Storage.init();
  await FavoritesDB.init();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthService(),
      child: MaterialApp(
        title: 'IPTV Advanced',
        theme: ThemeData.dark(),
        home: EntryPoint(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class EntryPoint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    if(auth.isLoading) return Scaffold(body: Center(child:CircularProgressIndicator()));
    if(auth.user==null) return AuthScreen();
    return HomeScreen();
  }
}
