import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';

import '../models/user_profile.dart';

class ProfileService {
  final Box<dynamic> box;
  final bool demo;
  ProfileService(this.box, {required this.demo});

  Future<UserProfile> load(String uid) async {
    if (demo) {
      final saved = box.get('demo_profile');
      return saved == null
          ? const UserProfile(
              name: 'Demo Student',
              email: 'student@example.com',
            )
          : UserProfile.fromMap(Map<String, dynamic>.from(saved as Map));
    }
    final document = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    if (!document.exists) {
      throw Exception('Profile is not available yet. Please retry.');
    }
    return UserProfile.fromMap(document.data()!);
  }

  Future<void> update(String uid, UserProfile profile) async {
    if (demo) {
      await box.put('demo_profile', profile.toMap());
    } else {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'name': profile.name,
        'photoUrl': profile.photoUrl,
      });
    }
  }
}
