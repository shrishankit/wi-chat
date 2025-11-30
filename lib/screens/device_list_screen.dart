import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/bluetooth_service.dart';
import 'chat_screen.dart';

class DeviceListScreen extends StatefulWidget {
  const DeviceListScreen({Key? key}) : super(key: key);

  @override
  State<DeviceListScreen> createState() => _DeviceListScreenState();
}

class _DeviceListScreenState extends State<DeviceListScreen> {
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _initBluetooth();
  }

  Future<void> _initBluetooth() async {
    final bluetoothService = context.read<BluetoothService>();

    // Request permissions
    await _requestPermissions();

    // Check if Bluetooth is enabled
    bool isEnabled = await bluetoothService.isBluetoothEnabled();
    if (!isEnabled && mounted) {
      bool enabled = await bluetoothService.requestBluetoothEnable();
      if (!enabled) {
        _showSnackBar('Bluetooth is required for this app');
        return;
      }
    }

    // Get paired devices
    await bluetoothService.getPairedDevices();
  }

  Future<void> _requestPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();

    if (statuses.values.any((status) => status.isDenied)) {
      _showSnackBar('Bluetooth permissions are required');
    }
  }

  Future<void> _startScan() async {
    setState(() => _isScanning = true);
    await context.read<BluetoothService>().startDiscovery();
    await Future.delayed(const Duration(seconds: 10));
    if (mounted) {
      setState(() => _isScanning = false);
    }
  }

  Future<void> _connectToDevice(device) async {
    final bluetoothService = context.read<BluetoothService>();

    _showSnackBar('Connecting to ${device.name ?? device.address}...');

    bool connected = await bluetoothService.connectToDevice(device);

    if (connected && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ChatScreen()),
      );
    } else {
      _showSnackBar('Failed to connect');
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bluetooth Devices'),
        actions: [
          IconButton(
            icon: _isScanning
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.refresh),
            onPressed: _isScanning ? null : _startScan,
          ),
        ],
      ),
      body: Consumer<BluetoothService>(
        builder: (context, bluetoothService, child) {
          if (bluetoothService.devicesList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bluetooth_disabled, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No devices found',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _isScanning ? null : _startScan,
                    icon: const Icon(Icons.search),
                    label: const Text('Scan for Devices'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              if (_isScanning)
                const LinearProgressIndicator(),
              Expanded(
                child: ListView.builder(
                  itemCount: bluetoothService.devicesList.length,
                  itemBuilder: (context, index) {
                    final device = bluetoothService.devicesList[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.devices, size: 36),
                        title: Text(
                          device.name ?? 'Unknown Device',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(device.address),
                        trailing: device.isBonded
                            ? const Chip(
                                label: Text('Paired'),
                                backgroundColor: Colors.green,
                                labelStyle: TextStyle(color: Colors.white),
                              )
                            : null,
                        onTap: () => _connectToDevice(device),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isScanning ? null : _startScan,
        icon: const Icon(Icons.bluetooth_searching),
        label: const Text('Scan Devices'),
      ),
    );
  }
}
