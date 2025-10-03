import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreTest {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Test basic Firestore connectivity
  static Future<void> testFirestoreConnection() async {
    try {
      print('🔍 Testing Firestore connection...');

      // Try to write a test document
      await _firestore.collection('test').doc('connection_test').set({
        'message': 'Firestore is working!',
        'timestamp': FieldValue.serverTimestamp(),
        'testRun': DateTime.now().millisecondsSinceEpoch,
      });

      print('✅ Firestore write test successful!');

      // Try to read it back
      DocumentSnapshot doc = await _firestore
          .collection('test')
          .doc('connection_test')
          .get();

      if (doc.exists) {
        print('✅ Firestore read test successful!');
        print('📄 Document data: ${doc.data()}');
      } else {
        print('❌ Document was not found after write');
      }

      // Clean up test document
      await _firestore.collection('test').doc('connection_test').delete();
      print('🧹 Cleaned up test document');
    } catch (e) {
      print('❌ Firestore test failed: $e');
      throw e;
    }
  }

  // Test user document creation with current auth
  static Future<void> testUserDocumentCreation() async {
    try {
      print('🔍 Testing user document creation...');

      User? currentUser = _auth.currentUser;
      if (currentUser == null) {
        print('❌ No authenticated user found');
        return;
      }

      print('👤 Current user UID: ${currentUser.uid}');
      print('📧 Current user email: ${currentUser.email}');

      // Try to create user document
      await _firestore.collection('users').doc(currentUser.uid).set({
        'uid': currentUser.uid,
        'email': currentUser.email,
        'fullName': 'Test User',
        'phoneNumber': '+91-9876543210',
        'address': 'Test Address',
        'department': 'Test Department',
        'year': '1st Year',
        'rollNumber': 'TEST001',
        'role': 'student',
        'createdAt': FieldValue.serverTimestamp(),
        'isVerified': false,
        'testDocument': true, // Mark as test
      });

      print('✅ User document created successfully!');

      // Verify it was created
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .get();
      if (userDoc.exists) {
        print('✅ User document verified in Firestore');
        print('📄 User data: ${userDoc.data()}');
      }
    } catch (e) {
      print('❌ User document creation failed: $e');
      throw e;
    }
  }
}
