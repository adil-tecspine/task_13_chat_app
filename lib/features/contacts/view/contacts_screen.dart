import 'package:base_project_flutter_getx/common/utils/CustomColors.dart';
import 'package:base_project_flutter_getx/common/utils/app_text.dart';
import 'package:base_project_flutter_getx/common/utils/dimens.dart';
import 'package:base_project_flutter_getx/common/utils/string_path.dart';
import 'package:base_project_flutter_getx/common/utils/string_resources.dart';
import 'package:base_project_flutter_getx/common/widgets/contact_list_tile_widget.dart';
import 'package:base_project_flutter_getx/common/widgets/custom_app_bar.dart';
import 'package:base_project_flutter_getx/common/widgets/custom_divider_widget.dart';
import 'package:base_project_flutter_getx/common/widgets/custom_input_widget.dart';
import 'package:base_project_flutter_getx/features/chat/presentation/single_user_chat_screen.dart';
import 'package:base_project_flutter_getx/features/contacts/controller/contacts_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ContactsController>();

    return Scaffold(
      backgroundColor: CustomColors.neutralWhite,
      appBar: const CustomAppBar(
        title: StringsResource.strContacts,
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
                  'No contacts found',
                  style: AppText.subheading1.copyWith(
                    color: CustomColors.neutralDisabled,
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
                  controller.filterContacts(value);
                },
              ),
            ),

            // Contact list
            Expanded(
              child: Obx(() {
                final contactsList = controller.filteredContacts;

                if (contactsList.isEmpty &&
                    controller.searchQuery.value.isNotEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'No contacts found',
                          style: AppText.subheading1.copyWith(
                            color: CustomColors.neutralDisabled,
                          ),
                        ),
                        const SizedBox(height: Dimens.d8),
                        Text(
                          'Try a different search term',
                          style: AppText.bodyText2.copyWith(
                            color: CustomColors.neutralBody,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimens.d24,
                    vertical: Dimens.d0,
                  ),
                  itemCount: contactsList.length,
                  separatorBuilder: (context, index) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: Dimens.d6),
                      child: CustomDividerWidget(),
                    );
                  },
                  itemBuilder: (context, index) {
                    final contact = contactsList[index];
                    return ContactListTileWidget(
                      name: contact.name,
                      imageUrl: contact.imageUrl,
                      isOnline: contact.online,
                      isContactListTile: true,
                      onTap: () {
                        // Navigate to chat screen
                        Get.to(() => SingleUserChatScreen(contact: contact));
                      },
                    );
                  },
                );
              }),
            ),
          ],
        );
      }),
    );
  }
}
