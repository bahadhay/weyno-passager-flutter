import 'package:firebase_auth/firebase_auth.dart';

/// Service d'authentification Firebase (même principe que le TP6).
/// Il est accessible partout dans l'application grâce à
/// authServiceNotifier (voir views/data/notifiers.dart).
class AuthService {
  // Instance Firebase : permet de se connecter, créer un compte, réinitialiser le mot de passe
  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;

  // Utilisateur actuellement connecté (null si personne n'est connecté)
  User? get currentUser => firebaseAuth.currentUser;

  // Flux qui prévient quand l'utilisateur se connecte ou se déconnecte
  Stream<User?> get authStateChanges => firebaseAuth.authStateChanges();

  /// Connexion avec e-mail et mot de passe
  Future<UserCredential> signInEmailPassword({
    required String email,
    required String password,
  }) async {
    return await firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
  }

  /// Création d'un compte
  Future<UserCredential> createAccount({
    required String email,
    required String password,
  }) async {
    return await firebaseAuth.createUserWithEmailAndPassword(email: email, password: password);
  }

  /// Déconnexion
  Future<void> signOut() async {
    await firebaseAuth.signOut();
  }

  /// Envoi d'un e-mail de réinitialisation du mot de passe
  Future<void> resetPassword({required String email}) async {
    await firebaseAuth.sendPasswordResetEmail(email: email);
  }

  /// Modification du nom affiché de l'utilisateur
  Future<void> updateUserName({required String userName}) async {
    await currentUser!.updateDisplayName(userName);
  }
}
