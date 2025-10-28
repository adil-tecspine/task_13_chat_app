import 'package:base_project_flutter_getx/features/contacts/model/contact.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ContactsRepository {
  final FirebaseFirestore _firestore;

  ContactsRepository.internal(this._firestore);

  static final ContactsRepository instance =
      ContactsRepository.internal(FirebaseFirestore.instance);

  factory ContactsRepository() => instance;

  /// Fetch all contacts from Firestore and return as a list of Contact objects
  /// Excludes the current user from the contacts list
  Future<List<Contact>> fetchContacts() async {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    final querySnapshot = await _firestore.collection('users').get();
    return querySnapshot.docs
        .where((doc) => doc.id != currentUserId)
        .map((doc) => Contact.fromFirestore(doc))
        .toList();
  }
}
