import 'package:flutter/material.dart';
import '../services/storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Simple PIN screen. In production, store hashed PIN.
class PinScreen extends StatefulWidget {
  @override
  _PinScreenState createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  final _pinCtrl = TextEditingController();
  final _secure = FlutterSecureStorage();
  String? _saved;

  @override
  void initState(){
    super.initState();
    _load();
  }

  void _load() async {
    final p = await _secure.read(key:'parent_pin');
    setState(()=> _saved = p);
  }

  void _setPin() async {
    await _secure.write(key:'parent_pin', value: _pinCtrl.text.trim());
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('PIN salvo')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(title: Text('Parental PIN')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(children: [
          if(_saved==null) Text('Nenhum PIN definido.'),
          TextField(controller: _pinCtrl, decoration: InputDecoration(labelText: 'PIN'), obscureText: true, keyboardType: TextInputType.number),
          ElevatedButton(onPressed: _setPin, child: Text('Salvar PIN')),
        ]),
      ),
    );
  }
}
