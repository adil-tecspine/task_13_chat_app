import 'package:base_project_flutter_getx/features/contacts/data/contacts_repository.dart';
import 'package:base_project_flutter_getx/features/contacts/model/contact.dart';
import 'package:get/get.dart';

class ContactsController extends GetxController {
  final ContactsRepository _contactsRepository;
  final status = RxStatus.empty().obs;
  final contacts = <Contact>[].obs;
  final filteredContacts = <Contact>[].obs;
  final searchQuery = ''.obs;

  ContactsController() : _contactsRepository = ContactsRepository();

  @override
  void onInit() {
    super.onInit();
    loadContacts();
  }

  // Load the contacts/users from repo
  Future<void> loadContacts() async {
    try {
      status.value = RxStatus.loading();
      final fetchedContacts = await _contactsRepository.fetchContacts();
      if (fetchedContacts.isEmpty) {
        status.value = RxStatus.empty();
      } else {
        contacts.assignAll(fetchedContacts);
        filteredContacts.assignAll(fetchedContacts);
        status.value = RxStatus.success();
      }
    } catch (e) {
      status.value = RxStatus.error(e.toString());
    }
  }

  // Filter contacts based on search query
  void filterContacts(String query) {
    searchQuery.value = query;
    if (query.isEmpty) {
      filteredContacts.assignAll(contacts);
    } else {
      final lowercaseQuery = query.toLowerCase();
      filteredContacts.assignAll(
        contacts.where((contact) {
          return contact.name.toLowerCase().contains(lowercaseQuery);
        }).toList(),
      );
    }
  }

  // Clear search and reset to all contacts
  void clearSearch() {
    searchQuery.value = '';
    filteredContacts.assignAll(contacts);
  }
}
