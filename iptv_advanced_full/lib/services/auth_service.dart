import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? user;
  bool isLoading = true;

  AuthService(){
    _auth.authStateChanges().listen((u){
      user = u;
      isLoading = false;
      notifyListeners();
    });
  }

  Future<String?> signIn(String email, String pass) async {
    try{
      await _auth.signInWithEmailAndPassword(email: email, password: pass);
      return null;
    } catch(e){
      return e.toString();
    }
  }

  Future<String?> register(String email, String pass) async {
    try{
      await _auth.createUserWithEmailAndPassword(email: email, password: pass);
      return null;
    } catch(e){
      return e.toString();
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
