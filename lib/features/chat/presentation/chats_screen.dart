import 'package:base_project_flutter_getx/common/utils/CustomColors.dart';
import 'package:base_project_flutter_getx/common/utils/app_text.dart';
import 'package:base_project_flutter_getx/common/utils/string_resources.dart';
import 'package:flutter/material.dart';

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            StringsResource.strChats,
            style: AppText.heading1,
          ),
          const SizedBox(height: 16),
          Text(
            'This is the Chats screen',
            style: AppText.bodyText2.copyWith(
              color: CustomColors.neutralBody,
            ),
          ),
        ],
      ),
    );
  }
}
