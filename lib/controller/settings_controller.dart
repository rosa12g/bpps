import 'package:flutter/material.dart';
import 'package:flutter_ble_messenger/view/widgets/common/custom_elevated_button.dart';
import 'package:flutter_ble_messenger/view/widgets/common/show_alert_dialog_box.dart';
import 'package:get/get.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:location/location.dart';
import 'package:permission_handler/permission_handler.dart';

class SettingsController extends GetxController {
  final nearby = Nearby();

  var isLocationPermitted = false.obs;
  var isLocationServicesGranted = false.obs;

  /// ✅ Request location permission (modern way)
  Future<void> updateLocationPermissionNeeded() async {
    final status = await Permission.location.request();

    if (status.isGranted) {
      isLocationPermitted.value = true;
    } else {
      isLocationPermitted.value = false;
    }
  }

  /// ✅ Check & request location services (modern way)
  Future<void> updateLocationServicesNeeded() async {
    final location = Location();

    bool serviceEnabled = await location.serviceEnabled();

    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
    }

    isLocationServicesGranted.value = serviceEnabled;
  }

  /// ✅ Main checker
  Future<void> checkLocation(BuildContext context) async {
    if (isLocationPermitted.value && isLocationServicesGranted.value) {
      showLocationCheckerDialog(context);
    } else {
      showAlertDialogBox(
        context: context,
        header: 'Enable your location',
        message:
            'We need your location to scan nearby users for messaging.',
        actionButtons: [
          TextButton(
            child: const Text('Close'),
            onPressed: () {
              Navigator.of(context).pop();
              showLocationCheckerDialog(context);
            },
          ),
          customElevatedButton(
            context: context,
            label: 'Enable',
            fontSize: 20,
            callback: () async {
              await requestLocation();
              Navigator.of(context).pop();
              showLocationCheckerDialog(context);
            },
          ),
        ],
      );
    }
  }

  /// ✅ Combined request
  Future<void> requestLocation() async {
    await updateLocationPermissionNeeded();
    await updateLocationServicesNeeded();
  }

  /// ✅ Status dialog
  void showLocationCheckerDialog(BuildContext context) {
    showAlertDialogBox(
      context: context,
      header: 'Location Permission',
      message: isLocationPermitted.value && isLocationServicesGranted.value
          ? 'Location permission and service are granted.'
          : 'Location permission or service is not granted.',
      actionButtons: [
        OutlinedButton(
          child: const Text('Close'),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}