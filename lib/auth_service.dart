import 'package:firebase_auth/firebase_auth.dart';

class AuthService{
  final FirebaseAuth _auth;

  AuthSevice({FirebaseAuth? auth): _auth=auth?? FirebaseAuth.instance;
  Stream<User?>get authStateChanges=> _authStateChanges();

  User? get currentUser=> _auth.currentUser;

  Feature<void> signIn(String email, String password)async{
    try{
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
    }on FirebaseAuthException catch(e){
      throw _mapError(e.code, isSignUp: false);
    }
  }
}