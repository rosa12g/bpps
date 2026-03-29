import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_ble_messenger/controller/devices_controller.dart';
import 'package:flutter_ble_messenger/model/device.dart';
import 'package:flutter_ble_messenger/model/message.dart';
import 'package:flutter_ble_messenger/view/pages/chat.dart';
import 'package:flutter_ble_messenger/view/widgets/common/show_alert_dialog_box.dart';

class DeviceCard extends StatefulWidget {
  final Device device;
  final String username;
  final List<Message> messages;

  const DeviceCard({
    super.key,
    required this.device,
    required this.username,
    this.messages = const [],
  });

  @override
  State<DeviceCard> createState() => _DeviceCardState();
}

class _DeviceCardState extends State<DeviceCard> {
  late bool isConnected;
  late DevicesController bleMessengerController;

  @override
  void initState() {
    super.initState();
    isConnected = widget.device.isConnected;
    bleMessengerController = DevicesController(context);
  }

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).colorScheme.secondary;

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
              blurRadius: 20,
              offset: Offset(10, 10),
              color: Colors.black12,
            ),
          ],
        ),
        child: Card(
          color: isConnected ? Colors.blue[50] : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: InkWell(
            onTap: () {
              if (isConnected) {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        Chat(
                      deviceId: widget.device.id,
                      deviceUsername: widget.device.name,
                      appUser: widget.username,
                    ),
                    transitionsBuilder:
                        (context, animation, secondaryAnimation, child) {
                      return FadeTransition(
                        opacity: animation,
                        child: child,
                      );
                    },
                  ),
                );
              } else {
                showAlertDialogBox(
                  context: context,
                  header: 'Note:',
                  message: 'You are not yet connected to the user.',
                  actionButtons: [
                    TextButton(
                      child: const Text('Close'),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                );
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: ListTile(
                leading: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.rotationY(math.pi),
                  child: Icon(
                    isConnected
                        ? Icons.chat_rounded
                        : Icons.person_pin_rounded,
                    size: 36,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                title: Text(
                  widget.device.name,
                  style: TextStyle(
                    fontSize: 24,
                    color: Theme.of(context).primaryColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor:
                        WidgetStateProperty.resolveWith((states) =>
                            getColor(states, secondary)),
                  ),
                  onPressed: () {
                    if (!isConnected) {
                      bleMessengerController.requestDevice(
                        requestContext: context,
                        nickname: widget.username,
                        deviceId: widget.device.id,
                        onConnectionResult: (endpointId, status) {
                          if (status.toString() == 'Status.CONNECTED') {
                            setState(() {
                              isConnected = true;
                            });
                          } else {
                            setState(() {
                              isConnected = false;
                            });
                          }
                        },
                        onDisconnected: (id) {
                          setState(() {
                            isConnected = false;
                          });
                        },
                      );
                    } else {
                      bleMessengerController.disconnectDevice(
                        id: widget.device.id,
                        updateStateFunction: () {
                          setState(() {
                            isConnected = false;
                          });
                        },
                      );
                    }
                  },
                  child: Text(
                    btnLabel(
                      condition: isConnected,
                      leftText: 'Disconnect',
                      rightText: 'Connect',
                    ),
                    style: TextStyle(
                      color: isConnected ? Colors.white : Colors.black54,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color getColor(Set<WidgetState> states, Color secondary) {
    const interactiveStates = <WidgetState>{
      WidgetState.pressed,
      WidgetState.hovered,
      WidgetState.focused,
    };
    if (states.any(interactiveStates.contains)) {
      return isConnected ? Colors.redAccent : Colors.greenAccent;
    }
    return isConnected ? Colors.red : secondary;
  }

  String btnLabel({
    required bool condition,
    required String leftText,
    required String rightText,
  }) {
    return condition ? leftText : rightText;
  }
}