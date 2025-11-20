import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

/// Migration script to set autoAcceptAppointments to false for all users
/// Run this once to update existing users
Future<void> main() async {
  print('🚀 Starting migration: Set autoAcceptAppointments to false');

  try {
    // Initialize Firebase
    await Firebase.initializeApp();
    print('✅ Firebase initialized');

    final firestore = FirebaseFirestore.instance;

    // Get all users
    final usersSnapshot = await firestore.collection('users').get();
    print('📊 Found ${usersSnapshot.docs.length} users to update');

    int updatedCount = 0;
    int skippedCount = 0;
    int errorCount = 0;

    // Update each user
    for (var doc in usersSnapshot.docs) {
      try {
        final data = doc.data();
        final appointmentSettings =
            data['appointmentSettings'] as Map<String, dynamic>?;

        // Check if user already has autoAcceptAppointments set to false
        if (appointmentSettings != null &&
            appointmentSettings['autoAcceptAppointments'] == false) {
          print('⏭️  Skipping user ${doc.id} - already set to false');
          skippedCount++;
          continue;
        }

        // Update the user's autoAcceptAppointments setting
        await doc.reference.update({
          'appointmentSettings.autoAcceptAppointments': false,
        });

        print('✅ Updated user ${doc.id}');
        updatedCount++;
      } catch (e) {
        print('❌ Error updating user ${doc.id}: $e');
        errorCount++;
      }
    }

    print('\n📈 Migration Summary:');
    print('   ✅ Updated: $updatedCount users');
    print('   ⏭️  Skipped: $skippedCount users');
    print('   ❌ Errors: $errorCount users');
    print('   📊 Total: ${usersSnapshot.docs.length} users');
    print('\n🎉 Migration completed!');
  } catch (e) {
    print('❌ Migration failed: $e');
  }
}
