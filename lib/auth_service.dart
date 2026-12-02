import 'package:firebase_auth/firebase_auth.dart';

class AuthService{
  final FirebaseAuth _auth;

  AuthService({FirebaseAuth? auth}): _auth=auth?? FirebaseAuth.instance;
  Stream<User?>get authStateChanges=> _auth.authStateChanges();

  User? get currentUser=> _auth.currentUser;

  Future<void> signIn(String email, String password)async{
    try{
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
    }on FirebaseAuthException catch(e){
      throw _mapError(e.code, isSignUp: false);
    }
  }

  Future<void> signUp(String email, String password)async{
    try{
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
    }on FirebaseAuthException catch(e){
      throw _mapError(e.code, isSignUp:true);
    }
  }
  Future<void> signOut()async{
    await _auth.signOut();
  }
  String _mapError(String code, {required bool isSignUp}){
    switch(code){
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Passwword is too weak. Use at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many failed attemtpts. Please try again later.';
      default:
        return isSignUp
            ? 'Sign up failed. Please try again.'
            : 'Login failed. Please try again';
    }
  }
}


