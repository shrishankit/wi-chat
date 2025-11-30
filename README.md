# Bluetooth Chat App

A Flutter application that enables peer-to-peer chat communication using Bluetooth connectivity.

## Features

- 📱 Discover nearby Bluetooth devices (phones, tablets, laptops)
- 🔗 Pair and connect to devices
- 💬 Real-time text messaging
- 📡 Support for both paired and unpaired devices
- 🔄 Auto-refresh device list
- ✨ Clean and intuitive UI

## Prerequisites

- Flutter SDK (3.0.0 or higher)
- Android Studio or Xcode for mobile development
- A physical device (Bluetooth functionality doesn't work on emulators)

## Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd wi-chat
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## Permissions

### Android
The app requires the following permissions:
- Bluetooth
- Bluetooth Admin
- Bluetooth Scan
- Bluetooth Connect
- Location (required for Bluetooth device discovery)

### iOS
- Bluetooth Always Usage
- Bluetooth Peripheral Usage
- Location When In Use

All permissions are automatically requested when the app starts.

## Usage

1. **Launch the App**: Open the app on two devices
2. **Enable Bluetooth**: Ensure Bluetooth is enabled on both devices
3. **Scan for Devices**: Tap the "Scan Devices" button or refresh icon
4. **Connect**: Select a device from the list to connect
5. **Chat**: Start sending messages once connected
6. **Disconnect**: Use the disconnect button in the chat screen

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── message.dart         # Message data model
├── screens/
│   ├── device_list_screen.dart  # Device discovery UI
│   └── chat_screen.dart         # Chat interface
└── services/
    └── bluetooth_service.dart   # Bluetooth logic
```

## Key Components

### BluetoothService
Manages all Bluetooth operations:
- Device discovery
- Connection management
- Message sending/receiving
- Connection state tracking

### DeviceListScreen
Displays available Bluetooth devices and handles:
- Permission requests
- Device scanning
- Device connection

### ChatScreen
Provides the chat interface with:
- Message history
- Real-time message updates
- Send message functionality
- Connection status display

## Dependencies

- `flutter_bluetooth_serial`: Bluetooth communication
- `permission_handler`: Runtime permissions
- `provider`: State management

## Limitations

- Only works on physical devices (not emulators)
- Requires Bluetooth Classic (not BLE)
- Android requires location permission for device discovery
- iOS has limited Bluetooth Classic support

## Troubleshooting

**Connection fails:**
- Ensure both devices have Bluetooth enabled
- Try pairing devices through system settings first
- Check that permissions are granted

**Can't find devices:**
- Grant location permissions
- Ensure Bluetooth is discoverable
- Try refreshing the device list

**Messages not sending:**
- Check connection status
- Verify Bluetooth connection is stable
- Try disconnecting and reconnecting

## Building for Production

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

## License

This project is open source and available under the MIT License.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.
