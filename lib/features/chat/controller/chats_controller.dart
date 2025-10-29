import 'package:base_project_flutter_getx/features/auth/data/auth_repository.dart';
import 'package:base_project_flutter_getx/features/chat/data/chat_repository.dart';
import 'package:base_project_flutter_getx/features/chat/models/chat_list_item.dart';
import 'package:get/get.dart';

class ChatsController extends GetxController {
  final ChatRepository _chatRepository;
  final AuthRepository _authRepository;

  final status = RxStatus.empty().obs;
  final chats = <ChatListItem>[].obs;
  final filteredChats = <ChatListItem>[].obs;
  final searchQuery = ''.obs;

  ChatsController({
    ChatRepository? chatRepository,
    AuthRepository? authRepository,
  })  : _chatRepository = chatRepository ?? ChatRepository(),
        _authRepository = authRepository ?? AuthRepository();

  @override
  void onInit() {
    super.onInit();
    loadChats();
  }

  // Load the chats for the current user
  Future<void> loadChats() async {
    try {
      status.value = RxStatus.loading();

      // Get current user
      final currentUser = _authRepository.currentUser;
      if (currentUser == null) {
        status.value = RxStatus.error('User not authenticated');
        return;
      }

      // Listen to chat list items
      _chatRepository.getChatListItemsStream(currentUser.uid).listen(
        (chatsList) {
          chats.assignAll(chatsList);

          // Apply current search filter if any
          if (searchQuery.value.isEmpty) {
            filteredChats.assignAll(chatsList);
          } else {
            filterChats(searchQuery.value);
          }

          if (chatsList.isEmpty) {
            status.value = RxStatus.empty();
          } else {
            status.value = RxStatus.success();
          }
        },
        onError: (error) {
          status.value = RxStatus.error(error.toString());
        },
      );
    } catch (e) {
      status.value = RxStatus.error(e.toString());
    }
  }

  // Filter chats based on search query
  void filterChats(String query) {
    searchQuery.value = query;
    if (query.isEmpty) {
      filteredChats.assignAll(chats);
    } else {
      final lowercaseQuery = query.toLowerCase();
      filteredChats.assignAll(
        chats.where((chat) {
          return chat.contact.name.toLowerCase().contains(lowercaseQuery) ||
              chat.lastMessage.toLowerCase().contains(lowercaseQuery);
        }).toList(),
      );
    }
  }

  // Clear search and reset to all chats
  void clearSearch() {
    searchQuery.value = '';
    filteredChats.assignAll(chats);
  }
}
