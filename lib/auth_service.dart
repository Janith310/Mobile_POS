import 'package:firebase_auth/firebase_auth.dart';

class AuthService{
  final FirebaseAuth _auth;

  AuthSevice({FirebaseAuth? auth}): _auth=auth?? FirebaseAuth.instance;
  Stream<User?>get authStateChanges=> _authStateChanges();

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
      await _auth.createUserWithEmailAndPassword(email: email: email.trim(),
      password: password.trim(),
      );
    }on FirebaseAuthException catch(e){
      throw _mapError(e.code, isSignUp:true);
    }
  }
  Future<void> signOut()async{
    await _auth.signOut();
  }
  
}


