import 'package:firebase_auth/firebase_auth.dart';

class AuthService{
  final FirebaseAuth _auth;

  AuthSevice({FirebaseAuth? auth): _auth=auth?? FirebaseAuth.instance;
  Stream<User?>get authStateChanges=> _authStateChanges();
  
  }
}