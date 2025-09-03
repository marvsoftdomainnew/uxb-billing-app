import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bluetooth_printer/flutter_bluetooth_printer_library.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:permission_handler/permission_handler.dart';

class BluetoothUtils {
  static String? printerAddress;

  static Future<bool> preparePrinterConnection(BuildContext context) async {
    await _requestPermissions();

    final isEnabled = await _isBluetoothEnabled();
    if (!isEnabled) {
      await _showBluetoothEnableDialog(context);
      return false;
    }

    // Always allow re-selection if no valid connection
    if (printerAddress == null) {
      final device = await FlutterBluetoothPrinter.selectDevice(context);
      if (device == null) return false;

      // Attempt connection
      final isConnected = await FlutterBluetoothPrinter.connect(device.address);

      if (isConnected == true) {
        printerAddress = device.address;
        Fluttertoast.showToast(
          msg: "Connected to ${device.name}",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );

        return true;
      } else {
        printerAddress = null; // Clear address if failed
        Fluttertoast.showToast(
          msg: "Failed to connect to ${device.name}. Please turn on the printer.",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
        );
        return false;
      }
    }

    // Optional: verify connection again when reusing stored address
    final isStillConnected = await FlutterBluetoothPrinter.connect(printerAddress!);
    if (!isStillConnected) {
      printerAddress = null;
      return await preparePrinterConnection(context); // Retry selection
    }

    return true;
  }

  static Future<void> _requestPermissions() async {
    await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();
  }

  static Future<bool> _isBluetoothEnabled() async {
    const platform = MethodChannel('app.channel.shared.data');
    try {
      return await platform.invokeMethod('isBluetoothEnabled');
    } catch (_) {
      return false;
    }
  }

  static Future<void> _showBluetoothEnableDialog(BuildContext context) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Enable Bluetooth"),
        content: const Text("Bluetooth is required for printing."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              const platform = MethodChannel('app.channel.shared.data');
              await platform.invokeMethod('openBluetooth');
            },
            child: const Text("Open Settings"),
          ),
        ],
      ),
    );
  }

}
