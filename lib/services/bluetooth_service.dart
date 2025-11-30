import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import '../models/message.dart';

class BluetoothService extends ChangeNotifier {
  BluetoothConnection? _connection;
  List<BluetoothDevice> _devicesList = [];
  List<Message> _messages = [];
  bool _isConnected = false;
  bool _isConnecting = false;
  String? _connectedDeviceName;

  List<BluetoothDevice> get devicesList => _devicesList;
  List<Message> get messages => _messages;
  bool get isConnected => _isConnected;
  bool get isConnecting => _isConnecting;
  String? get connectedDeviceName => _connectedDeviceName;

  // Get paired devices
  Future<void> getPairedDevices() async {
    try {
      List<BluetoothDevice> devices =
          await FlutterBluetoothSerial.instance.getBondedDevices();
      _devicesList = devices;
      notifyListeners();
    } catch (e) {
      debugPrint('Error getting paired devices: $e');
    }
  }

  // Start discovery for new devices
  Future<void> startDiscovery() async {
    try {
      _devicesList.clear();
      notifyListeners();

      FlutterBluetoothSerial.instance.startDiscovery().listen((r) {
        final existingIndex =
            _devicesList.indexWhere((element) => element.address == r.device.address);
        if (existingIndex >= 0) {
          _devicesList[existingIndex] = r.device;
        } else {
          _devicesList.add(r.device);
        }
        notifyListeners();
      });
    } catch (e) {
      debugPrint('Error starting discovery: $e');
    }
  }

  // Connect to a device
  Future<bool> connectToDevice(BluetoothDevice device) async {
    if (_isConnecting) return false;

    _isConnecting = true;
    notifyListeners();

    try {
      _connection = await BluetoothConnection.toAddress(device.address);
      _isConnected = true;
      _isConnecting = false;
      _connectedDeviceName = device.name ?? device.address;
      notifyListeners();

      // Listen for incoming messages
      _connection!.input!.listen(
        (Uint8List data) {
          String message = ascii.decode(data);
          _messages.add(Message(text: message.trim(), isSentByMe: false));
          notifyListeners();
        },
        onDone: () {
          disconnect();
        },
      );

      return true;
    } catch (e) {
      debugPrint('Error connecting to device: $e');
      _isConnecting = false;
      notifyListeners();
      return false;
    }
  }

  // Send a message
  Future<void> sendMessage(String message) async {
    if (_connection != null && _connection!.isConnected && message.isNotEmpty) {
      try {
        _connection!.output.add(Uint8List.fromList(utf8.encode(message + '\n')));
        await _connection!.output.allSent;

        _messages.add(Message(text: message, isSentByMe: true));
        notifyListeners();
      } catch (e) {
        debugPrint('Error sending message: $e');
      }
    }
  }

  // Disconnect from device
  void disconnect() {
    _connection?.dispose();
    _connection = null;
    _isConnected = false;
    _connectedDeviceName = null;
    _messages.clear();
    notifyListeners();
  }

  // Check if Bluetooth is enabled
  Future<bool> isBluetoothEnabled() async {
    try {
      return await FlutterBluetoothSerial.instance.isEnabled ?? false;
    } catch (e) {
      debugPrint('Error checking Bluetooth status: $e');
      return false;
    }
  }

  // Request to enable Bluetooth
  Future<bool> requestBluetoothEnable() async {
    try {
      return await FlutterBluetoothSerial.instance.requestEnable() ?? false;
    } catch (e) {
      debugPrint('Error requesting Bluetooth enable: $e');
      return false;
    }
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}
