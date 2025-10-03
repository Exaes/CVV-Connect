import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Check if user is admin
  Future<bool> isAdmin() async {
    if (_auth.currentUser == null) {
      print('🚫 No current user - not admin');
      return false;
    }

    try {
      String userId = _auth.currentUser!.uid;
      String userEmail = _auth.currentUser!.email ?? 'unknown';
      print('🔍 Checking admin status for user: $userEmail (UID: $userId)');

      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(userId)
          .get();

      print('📄 User document exists: ${userDoc.exists}');

      if (userDoc.exists && userDoc.data() is Map<String, dynamic>) {
        Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
        String? userRole = userData['role'] as String?;
        print('👤 User role in Firestore: $userRole');

        bool isAdminUser = userRole == 'admin';
        print('🎭 Is admin user: $isAdminUser');
        return isAdminUser;
      } else {
        print('❌ User document not found or invalid data');
        return false;
      }
    } catch (e) {
      print('❌ Error checking admin status: $e');
      return false;
    }
  }

  // Email and Password Registration
  Future<UserCredential?> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required String address,
    required String department,
    required String year,
    required String rollNumber,
  }) async {
    try {
      print('🔐 Creating Firebase Auth account...');

      // Create user with timeout
      UserCredential result = await _auth
          .createUserWithEmailAndPassword(email: email, password: password)
          .timeout(
            Duration(seconds: 15),
            onTimeout: () {
              throw 'Account creation timed out. Please check your internet connection.';
            },
          );
      print('✅ Firebase Auth account created successfully!');

      print('💾 Creating Firestore user document...');
      // Create user document in Firestore with timeout
      await _firestore
          .collection('users')
          .doc(result.user!.uid)
          .set({
            'uid': result.user!.uid,
            'email': email,
            'fullName': fullName,
            'phoneNumber': phoneNumber,
            'address': address,
            'department': department,
            'year': year,
            'rollNumber': rollNumber,
            'role': 'student', // Default role
            'createdAt': FieldValue.serverTimestamp(),
            'isVerified': false,
          })
          .timeout(
            Duration(seconds: 10),
            onTimeout: () {
              throw 'User data storage timed out. Please try again.';
            },
          );
      print('✅ Firestore user document created successfully!');

      print('📧 Sending email verification...');
      // Send email verification with timeout
      await result.user!.sendEmailVerification().timeout(
        Duration(seconds: 10),
        onTimeout: () {
          throw 'Email verification sending timed out. Account created but verification email may not have been sent.';
        },
      );
      print('✅ Email verification sent!');

      return result;
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      print('❌ General exception during registration: $e');
      throw 'Registration failed: $e';
    }
  }

  // Email and Password Sign In
  Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Sign in failed: $e';
    }
  }

  // Phone Number Verification
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(PhoneAuthCredential) verificationCompleted,
    required Function(FirebaseAuthException) verificationFailed,
    required Function(String, int?) codeSent,
    required Function(String) codeAutoRetrievalTimeout,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: verificationCompleted,
        verificationFailed: verificationFailed,
        codeSent: codeSent,
        codeAutoRetrievalTimeout: codeAutoRetrievalTimeout,
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      throw 'Phone verification failed: $e';
    }
  }

  // Verify OTP
  Future<UserCredential?> verifyOTP({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      UserCredential result = await _auth.signInWithCredential(credential);
      return result;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'OTP verification failed: $e';
    }
  }

  // Link phone number to existing account
  Future<User?> linkPhoneNumber({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      PhoneAuthCredential phoneCredential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      UserCredential result = await _auth.currentUser!.linkWithCredential(
        phoneCredential,
      );

      // Update user document with phone verification status
      await _firestore.collection('users').doc(_auth.currentUser!.uid).update({
        'phoneVerified': true,
        'phoneNumber': _auth.currentUser!.phoneNumber,
      });

      return result.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Phone linking failed: $e';
    }
  }

  // Password Reset
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Password reset failed: $e';
    }
  }

  // Email Verification Methods

  // Send email verification to current user
  Future<void> sendEmailVerification() async {
    User? user = _auth.currentUser;
    if (user == null) throw 'No user is currently signed in';

    if (user.emailVerified) {
      throw 'Email is already verified';
    }

    try {
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Failed to send verification email: $e';
    }
  }

  // Reload current user and check email verification status
  Future<bool> reloadAndCheckEmailVerification() async {
    User? user = _auth.currentUser;
    if (user == null) return false;

    try {
      // Reload user to get fresh verification status
      await user.reload();

      // Get the updated user object
      user = _auth.currentUser;

      return user?.emailVerified ?? false;
    } catch (e) {
      print('Error reloading user: $e');
      return false;
    }
  }

  // Check if current user's email is verified (without reload)
  bool isEmailVerified() {
    User? user = _auth.currentUser;
    return user?.emailVerified ?? false;
  }

  // Update Firestore when email is verified
  Future<void> updateEmailVerificationStatus() async {
    User? user = _auth.currentUser;
    if (user == null) throw 'No user is currently signed in';

    try {
      await _firestore.collection('users').doc(user.uid).update({
        'isVerified': true,
        'emailVerifiedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Failed to update verification status: $e';
    }
  }

  // Complete email verification flow (reload + update Firestore)
  Future<bool> completeEmailVerification() async {
    try {
      // First, reload to get fresh verification status
      bool isVerified = await reloadAndCheckEmailVerification();

      if (isVerified) {
        // Update Firestore to reflect verification
        await updateEmailVerificationStatus();
        return true;
      }

      return false;
    } catch (e) {
      print('Error completing email verification: $e');
      throw 'Failed to complete email verification: $e';
    }
  }

  // Sign Out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw 'Sign out failed: $e';
    }
  }

  // Get User Data
  Future<Map<String, dynamic>?> getUserData() async {
    if (_auth.currentUser == null) return null;

    try {
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(_auth.currentUser!.uid)
          .get();

      if (userDoc.exists) {
        return userDoc.data() as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }

  // Update User Data
  Future<void> updateUserData(Map<String, dynamic> data) async {
    if (_auth.currentUser == null) throw 'User not logged in';

    try {
      await _firestore
          .collection('users')
          .doc(_auth.currentUser!.uid)
          .update(data);
    } catch (e) {
      throw 'Failed to update user data: $e';
    }
  }

  // Promote User to Admin (requires current user to be admin)
  Future<void> promoteToAdmin(String targetUserId) async {
    if (_auth.currentUser == null) throw 'User not logged in';

    // Check if current user is admin
    bool currentUserIsAdmin = await isAdmin();
    if (!currentUserIsAdmin) {
      throw 'Insufficient privileges. Only admins can promote users.';
    }

    try {
      await _firestore.collection('users').doc(targetUserId).update({
        'role': 'admin',
        'promotedAt': FieldValue.serverTimestamp(),
        'promotedBy': _auth.currentUser!.uid,
      });
    } catch (e) {
      throw 'Failed to promote user to admin: $e';
    }
  }

  // Demote Admin to Regular User (requires current user to be admin)
  Future<void> demoteFromAdmin(String targetUserId) async {
    if (_auth.currentUser == null) throw 'User not logged in';

    // Check if current user is admin
    bool currentUserIsAdmin = await isAdmin();
    if (!currentUserIsAdmin) {
      throw 'Insufficient privileges. Only admins can demote users.';
    }

    // Prevent self-demotion
    if (targetUserId == _auth.currentUser!.uid) {
      throw 'Cannot demote yourself from admin role.';
    }

    try {
      await _firestore.collection('users').doc(targetUserId).update({
        'role': 'student', // Default back to student
        'demotedAt': FieldValue.serverTimestamp(),
        'demotedBy': _auth.currentUser!.uid,
      });
    } catch (e) {
      throw 'Failed to demote user from admin: $e';
    }
  }

  // Change User Role (for manual admin management via Firebase Console)
  Future<void> changeUserRole(String userId, String newRole) async {
    if (_auth.currentUser == null) throw 'User not logged in';

    // Validate role
    List<String> validRoles = ['student', 'faculty', 'admin'];
    if (!validRoles.contains(newRole)) {
      throw 'Invalid role. Valid roles are: ${validRoles.join(', ')}';
    }

    try {
      await _firestore.collection('users').doc(userId).update({
        'role': newRole,
        'roleChangedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Failed to change user role: $e';
    }
  }

  // Get User Role
  Future<String?> getUserRole([String? userId]) async {
    String targetUserId = userId ?? _auth.currentUser?.uid ?? '';
    if (targetUserId.isEmpty) return null;

    try {
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(targetUserId)
          .get();

      if (userDoc.exists) {
        Map<String, dynamic>? data = userDoc.data() as Map<String, dynamic>?;
        return data?['role'] as String? ?? 'student';
      }
      return null;
    } catch (e) {
      print('Error getting user role: $e');
      return null;
    }
  }

  // Handle Firebase Auth Exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'email-already-in-use':
        return 'The account already exists for that email.';
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many requests. Try again later.';
      case 'operation-not-allowed':
        return 'Signing in with Email and Password is not enabled.';
      case 'invalid-phone-number':
        return 'The phone number format is incorrect.';
      case 'invalid-verification-code':
        return 'The verification code is invalid.';
      case 'invalid-verification-id':
        return 'The verification ID is invalid.';
      default:
        return e.message ?? 'An unexpected error occurred.';
    }
  }
}
