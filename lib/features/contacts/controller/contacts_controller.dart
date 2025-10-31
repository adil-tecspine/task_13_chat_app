import 'package:base_project_flutter_getx/features/contacts/model/contact.dart';
import 'package:base_project_flutter_getx/network/service/comet_chat_service.dart';
import 'package:get/get.dart';

class ContactsController extends GetxController {
  final CometChatService _cometChatService;
  final status = RxStatus.empty().obs;
  final contacts = <Contact>[].obs;
  final filteredContacts = <Contact>[].obs;
  final searchQuery = ''.obs;

  String? _userPresenceListenerId; // Store listener ID for cleanup

  ContactsController({
    CometChatService? cometChatService,
  }) : _cometChatService = cometChatService ?? Get.find<CometChatService>();

  @override
  void onInit() {
    super.onInit();
    loadContacts();
    _setupPresenceListener();
  }

  @override
  void onClose() {
    _cleanupPresenceListener();
    super.onClose();
  }

  // Setup real-time presence listener
  void _setupPresenceListener() {
    _userPresenceListenerId = _cometChatService.addUserPresenceListener(
      onUserOnline: (user) {
        _updateContactStatus(user.uid, isOnline: true);
      },
      onUserOffline: (user) {
        _updateContactStatus(
          user.uid,
          isOnline: false,
          lastSeen: user.lastActiveAt,
        );
      },
    );
  }

  // Cleanup presence listener when controller is disposed
  void _cleanupPresenceListener() {
    if (_userPresenceListenerId != null) {
      _cometChatService.removeUserPresenceListener(_userPresenceListenerId!);
      _userPresenceListenerId = null;
    }
  }

  // Update contact online status in real-time
  void _updateContactStatus(
    String userId, {
    required bool isOnline,
    DateTime? lastSeen,
  }) {
    // Update in main contacts list
    final contactIndex = contacts.indexWhere((c) => c.id == userId);
    if (contactIndex != -1) {
      final updatedContact = contacts[contactIndex].copyWith(
        online: isOnline,
        lastSeen: lastSeen ?? contacts[contactIndex].lastSeen,
      );
      contacts[contactIndex] = updatedContact;

      // Also update in filtered list if present
      final filteredIndex = filteredContacts.indexWhere((c) => c.id == userId);
      if (filteredIndex != -1) {
        filteredContacts[filteredIndex] = updatedContact;
      }
    }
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
