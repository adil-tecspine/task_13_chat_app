import 'dart:developer';

import 'package:base_project_flutter_getx/common/utils/constant_resource.dart';
import 'package:cometchat_sdk/cometchat_sdk.dart';

class CometChatService {
  AppSettings appSettings = (AppSettingsBuilder()
        ..subscriptionType = CometChatSubscriptionType.allUsers
        ..region = ConstantResource.REGION
        ..adminHost = "" //optional
        ..clientHost = "" //optional
        ..autoEstablishSocketConnection = true)
      .build();

  CometChatService() {
    CometChat.init(ConstantResource.APP_ID, appSettings,
        onSuccess: (String successMessage) {
      log("Initialization completed successfully  $successMessage");
    }, onError: (CometChatException excep) {
      log("Initialization failed with exception: ${excep.message}");
    });
  }
}
