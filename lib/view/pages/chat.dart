import 'package:flutter/material.dart';
import 'package:flutter_ble_messenger/controller/devices_controller.dart';
import 'package:flutter_ble_messenger/controller/messages_controller.dart';
import 'package:flutter_ble_messenger/view/widgets/chat/chat_bubble.dart';
import 'package:flutter_ble_messenger/view/widgets/common/show_alert_dialog_box.dart';
import 'package:get/get.dart';

class Chat extends StatefulWidget {
  final String deviceId;
  final String deviceUsername;
  final String appUser;

  const Chat({
    super.key,
    required this.deviceId,
    required this.deviceUsername,
    required this.appUser,
  });

  @override
  State<Chat> createState() => _ChatState();
}

class _ChatState extends State<Chat> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(_scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 500), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final borderGrey = Colors.grey.shade300;
    final secondary = Theme.of(context).colorScheme.secondary;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.deviceUsername,
            overflow: TextOverflow.ellipsis,
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            Flexible(
              child: GetX<MessagesController>(
                init: MessagesController(),
                builder: (controller) {
                  WidgetsBinding.instance
                      .addPostFrameCallback((_) => _scrollToBottom());

                  final conversation = controller.messages
                      .where((m) =>
                          (m.fromId == widget.deviceId &&
                              m.toUsername == widget.appUser) ||
                          (m.toId == widget.deviceId &&
                              m.fromUsername == widget.appUser))
                      .toList();

                  return ListView.builder(
                    controller: _scrollController,
                    itemCount: conversation.length,
                    itemBuilder: (BuildContext context, int index) {
                      return ChatBubble(
                          message: conversation[index],
                          deviceUsername: widget.deviceUsername,
                          appUser: widget.appUser);
                    },
                  );
                },
              ),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.white,
              ),
              child: _buildTextComposer(context, borderGrey, secondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextComposer(
      BuildContext context, Color borderGrey, Color secondary) {
    final messageController = TextEditingController();

    return IconTheme(
      data: IconThemeData(color: Theme.of(context).primaryColor),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Flexible(
              child: TextField(
                textAlignVertical: TextAlignVertical.center,
                keyboardType: TextInputType.text,
                controller: messageController,
                decoration: InputDecoration(
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: borderGrey),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: borderGrey),
                  ),
                  border: UnderlineInputBorder(
                    borderSide: BorderSide(color: borderGrey),
                  ),
                  hintText: 'Send a message',
                  hintStyle: TextStyle(
                    color: Colors.grey.withValues(alpha: 0.8),
                    fontSize: 20,
                  ),
                ),
                style: TextStyle(fontSize: 20),
                onEditingComplete: () {
                  onSendButtonPress(
                    controller: messageController,
                    context: context,
                  );
                },
              ),
            ),
            SizedBox(
              width: 8,
            ),
            ClipOval(
              child: Material(
                borderRadius: BorderRadius.circular(50),
                color: Colors.transparent,
                child: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                    color: secondary.withValues(alpha: 0.4),
                  ),
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: secondary,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      splashColor: Colors.greenAccent.shade400,
                      highlightColor: Colors.greenAccent.shade400,
                      icon: const Icon(
                        Icons.arrow_upward_rounded,
                        color: Colors.black54,
                      ),
                      onPressed: () {
                        onSendButtonPress(
                          controller: messageController,
                          context: context,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void onSendButtonPress({
    required BuildContext context,
    required TextEditingController controller,
  }) async {
    if (controller.text.isNotEmpty) {
      final connectionState = await DevicesController(context).sendMessage(
        toId: widget.deviceId,
        toUsername: widget.deviceUsername,
        fromId: '',
        fromUsername: widget.appUser,
        message: controller.text,
      );

      if (!connectionState) {
        showAlertDialogBox(
          context: context,
          header: 'Connection Status',
          message:
              'The message is not sent.\n${widget.deviceUsername} is offline at the moment.',
          actionButtons: [
            OutlinedButton(
              child: Text('Close'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      }

      controller.clear();
    }
  }
}
