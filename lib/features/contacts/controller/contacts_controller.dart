import 'package:base_project_flutter_getx/features/contacts/model/contact.dart';
import 'package:base_project_flutter_getx/network/service/comet_chat_service.dart';
import 'package:get/get.dart';

class ContactsController extends GetxController {
  final CometChatService _cometChatService;
  final status = RxStatus.empty().obs;
  final contacts = <Contact>[].obs;
  final filteredContacts = <Contact>[].obs;
  final searchQuery = ''.obs;

  ContactsController({
    CometChatService? cometChatService,
  }) : _cometChatService = cometChatService ?? Get.find<CometChatService>();

  @override
  void onInit() {
    super.onInit();
    loadContacts();
  }

  // Load the contacts/users from CometChat
  Future<void> loadContacts() async {
    try {
      status.value = RxStatus.loading();

      // Fetch users from CometChat instead of Firestore
      final cometChatUsers = await _cometChatService.fetchUsers(limit: 50);

      // Convert CometChat Users to Contact models
      final fetchedContacts = cometChatUsers
          .map((user) => Contact.fromCometChatUser(user))
          .toList();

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
