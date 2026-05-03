import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants/ra_list.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Current user
  User? get currentUser => _auth.currentUser;

  // Auth state stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get user role from Firestore
  Future<String?> getUserRole(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc.data()?['role'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Get full user data from Firestore
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // LOGIN
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      final uid = result.user!.uid;
      final userData = await getUserData(uid);

      // If user data not found and not admin, deny login
      if (userData == null && email.trim() != 'admin@parliament.bt') {
        return {
          'success': false,
          'error':
              'Account not found. Please sign up first or contact support.',
        };
      }

      // Special handling for admin
      if (userData == null && email.trim() == 'admin@parliament.bt') {
        // Create admin user document
        await _db.collection('users').doc(uid).set({
          'email': email.trim(),
          'role': 'admin',
          'createdAt': FieldValue.serverTimestamp(),
        });
        return {'success': true, 'role': 'admin', 'uid': uid};
      }

      return {'success': true, 'role': userData?['role'], 'uid': uid};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'error': _getErrorMessage(e.code)};
    } catch (e) {
      return {'success': false, 'error': 'An unexpected error occurred.'};
    }
  }

  // SIGNUP — only approved RAs can register
  Future<Map<String, dynamic>> signUp({
    required String fullName,
    required String employeeId,
    required String email,
    required String password,
  }) async {
    try {
      // Check if name is in approved RA list
      if (!RAList.isApprovedRA(fullName)) {
        return {
          'success': false,
          'error':
              'Your name is not on the approved RA list. Please contact the Parliament IT office.',
        };
      }

      // Get RA details (assigned MP + constituency)
      final raDetails = RAList.getRADetails(fullName);
      if (raDetails == null) {
        return {'success': false, 'error': 'Could not find RA details.'};
      }

      // Check if this RA name already has an account
      final existing = await _db
          .collection('users')
          .where('fullName', isEqualTo: fullName.trim())
          .get();
      if (existing.docs.isNotEmpty) {
        return {
          'success': false,
          'error':
              'An account already exists for this name. Please login instead.',
        };
      }

      // Create Firebase Auth account
      final result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      final uid = result.user!.uid;

      // Find or create MP document in Firestore
      final mpQuery = await _db
          .collection('members')
          .where('name', isEqualTo: raDetails['mp'])
          .get();

      String mpId;
      if (mpQuery.docs.isEmpty) {
        // Create MP document
        final mpRef = await _db.collection('members').add({
          'name': raDetails['mp'],
          'constituency': raDetails['constituency'],
          'taDAUsed': 0,
          'heUsed': 0,
        });
        mpId = mpRef.id;
      } else {
        mpId = mpQuery.docs.first.id;
      }

      // Create RA document in Firestore
      final raRef = await _db.collection('ras').add({
        'name': fullName.trim(),
        'employeeId': employeeId.trim(),
        'assignedMpId': mpId,
        'assignedMpName': raDetails['mp'],
        'constituency': raDetails['constituency'],
        'taDAUsed': 0,
      });

      // Create user document in Firestore
      await _db.collection('users').doc(uid).set({
        'fullName': fullName.trim(),
        'email': email.trim(),
        'role': 'ra',
        'raId': raRef.id,
        'mpId': mpId,
        'employeeId': employeeId.trim(),
        'assignedMpName': raDetails['mp'],
        'constituency': raDetails['constituency'],
        'createdAt': FieldValue.serverTimestamp(),
      });

      return {'success': true, 'role': 'ra', 'uid': uid};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'error': _getErrorMessage(e.code)};
    } catch (e) {
      return {'success': false, 'error': 'Signup failed: ${e.toString()}'};
    }
  }

  // LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Convert Firebase error codes to readable messages
  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      default:
        return 'Authentication error. Please try again.';
    }
  }
}
