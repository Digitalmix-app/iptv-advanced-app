import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'package:provider/provider.dart';

class AuthScreen extends StatefulWidget {
  @override
  _AuthScreenState createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _register = false;
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;

  void _submit(){
    final svc = Provider.of<AuthService>(context, listen:false);
    setState(()=> _loading=true);
    if(_register){
      svc.register(_email.text.trim(), _pass.text).then((err){
        setState(()=> _loading=false);
        if(err!=null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      });
    } else {
      svc.signIn(_email.text.trim(), _pass.text).then((err){
        setState(()=> _loading=false);
        if(err!=null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Entrar / Registrar')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _email, decoration: InputDecoration(labelText: 'Email')),
          TextField(controller: _pass, decoration: InputDecoration(labelText: 'Senha'), obscureText: true),
          SizedBox(height: 12),
          if(_loading) CircularProgressIndicator(),
          ElevatedButton(onPressed: _submit, child: Text(_register ? 'Registrar' : 'Entrar')),
          TextButton(onPressed: ()=> setState(()=> _register = !_register), child: Text(_register ? 'Já tenho conta' : 'Quero registrar')),
        ]),
      ),
    );
  }
}
