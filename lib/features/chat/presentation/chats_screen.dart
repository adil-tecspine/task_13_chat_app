import 'package:base_project_flutter_getx/common/utils/CustomColors.dart';
import 'package:base_project_flutter_getx/common/utils/app_text.dart';
import 'package:base_project_flutter_getx/common/utils/dimens.dart';
import 'package:base_project_flutter_getx/common/utils/string_path.dart';
import 'package:base_project_flutter_getx/common/utils/string_resources.dart';
import 'package:base_project_flutter_getx/common/widgets/chat_list_tile_widget.dart';
import 'package:base_project_flutter_getx/common/widgets/custom_app_bar.dart';
import 'package:base_project_flutter_getx/common/widgets/custom_input_widget.dart';
import 'package:base_project_flutter_getx/features/chat/controller/chats_controller.dart';
import 'package:base_project_flutter_getx/features/chat/presentation/single_user_chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ChatsController>();

    return Scaffold(
      backgroundColor: CustomColors.neutralWhite,
      appBar: const CustomAppBar(
        title: StringsResource.strChats,
      ),
      body: Obx(() {
        if (controller.status.value.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.status.value.isError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  StringsResource.strError,
                  style: AppText.subheading1.copyWith(
                    color: CustomColors.accentDanger,
                  ),
                ),
                const SizedBox(height: Dimens.d8),
                Text(
                  controller.status.value.errorMessage ?? 'Unknown error',
                  style: AppText.bodyText2.copyWith(
                    color: CustomColors.neutralBody,
                  ),
                ),
              ],
            ),
          );
        }

        if (controller.status.value.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  StringsResource.strNoChatsYet,
                  style: AppText.subheading1.copyWith(
                    color: CustomColors.neutralDisabled,
                  ),
                ),
                const SizedBox(height: Dimens.d8),
                Text(
                  StringsResource.strStartChatting,
                  style: AppText.bodyText2.copyWith(
                    color: CustomColors.neutralBody,
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            // Search input
            Padding(
              padding: const EdgeInsets.all(Dimens.d24),
              child: CustomInputWidget(
                hintText: StringsResource.strSearch,
                prefixIcon: SvgPicture.asset(
                  StringPath.pathSearch,
                  colorFilter: const ColorFilter.mode(
                    CustomColors.neutralDisabled,
                    BlendMode.srcIn,
                  ),
                ),
                onChanged: (value) {
                  controller.filterChats(value);
                },
              ),
            ),

            // Chats list
            Expanded(
              child: Obx(() {
                final chatsList = controller.filteredChats;

                if (chatsList.isEmpty &&
                    controller.searchQuery.value.isNotEmpty) {
                  return RefreshIndicator(
                    onRefresh: controller.refreshChats,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: Dimens.d24,
                        vertical: Dimens.d0,
                      ),
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.4,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                StringsResource.strNoChatsFound,
                                style: AppText.subheading1.copyWith(
                                  color: CustomColors.neutralDisabled,
                                ),
                              ),
                              const SizedBox(height: Dimens.d8),
                              Text(
                                StringsResource.strTryDifferentSearch,
                                style: AppText.bodyText2.copyWith(
                                  color: CustomColors.neutralBody,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: controller.refreshChats,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: Dimens.d24,
                      vertical: Dimens.d0,
                    ),
                    itemCount: chatsList.length,
                    separatorBuilder: (context, index) {
                      return const SizedBox(height: Dimens.d16);
                    },
                    itemBuilder: (context, index) {
                      final chatItem = chatsList[index];
                      return ChatListTileWidget(
                        chatItem: chatItem,
                        onTap: () {
                          // Navigate to chat screen
                          Get.to(() => SingleUserChatScreen(
                                contact: chatItem.contact,
                              ));
                        },
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        );
      }),
    );
  }
}
