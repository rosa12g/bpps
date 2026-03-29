import 'package:flutter_ble_messenger/controller/login_controller.dart';
import 'package:flutter_ble_messenger/model/message.dart';
import 'package:get/get.dart';
import 'package:nearby_connections/nearby_connections.dart';

class MessagesController extends GetxController {
  LoginController loginController = Get.put(LoginController());
  var messages = <Message>[].obs;
  var username = ''.obs;
  var connectedIdList = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    username = RxString(loginController.username.value);
  }

  @override
  void onClose() {
    messages.clear();
    super.onClose();
  }

  bool isDeviceConnected(String id) =>
      connectedIdList.contains(id) ? true : false;

  void onConnect(String id) => connectedIdList.add(id);

  void onDisconnect(String id) =>
      connectedIdList.removeWhere((element) => element == id);

  void onSendMessage({
    required String toId,
    required String toUsername,
    required String fromId,
    required String fromUsername,
    required String message,
  }) {
    messages.add(Message(
      sent: true,
      toId: toId,
      toUsername: toUsername,
      fromId: fromId,
      fromUsername: fromUsername,
      message: message,
      dateTime: DateTime.now(),
    ));
    update();
  }

  void onReceiveMessage({
    required String fromId,
    required Payload payload,
    required ConnectionInfo fromInfo,
  }) async {
    if (payload.type == PayloadType.BYTES) {
      final bytes = payload.bytes;
      final messageString =
          String.fromCharCodes(bytes ?? const <int>[]);

      messages.add(
        Message(
          sent: false,
          toId: '',
          fromId: fromId,
          fromUsername: fromInfo.endpointName,
          toUsername: username.value,
          message: messageString,
          dateTime: DateTime.now(),
        ),
      );
    }
    update();
  }
}
