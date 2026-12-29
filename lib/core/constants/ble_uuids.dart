class BleUuids {
  // NEXORA AI Ring GATT Service
  static const String ringService = 'NXR00010000100080000080​5F9B34FB';

  // Characteristics
  static const String deviceInfo     = 'NXR00010001100080000​08005F9B34FB';
  static const String firmwareVersion= 'NXR00010002100080000​08005F9B34FB';
  static const String batteryStatus  = 'NXR00010003100080000​08005F9B34FB';
  static const String gestureEvents  = 'NXR00010004100080000​08005F9B34FB';
  static const String hapticCommand  = 'NXR00010005100080000​08005F9B34FB';
  static const String deviceConfig   = 'NXR00010006100080000​08005F9B34FB';
  static const String connectionStatus='NXR00010007100080000​08005F9B34FB';

  // Gesture codes (from ring)
  static const int gestureSingleTap  = 0x01;
  static const int gestureDoubleTap  = 0x02;
  static const int gestureLongPress  = 0x03;
  static const int gestureTripleTap  = 0x04;

  // Haptic patterns (to ring)
  static const int hapticAck         = 0x01; // 1 short
  static const int hapticDone        = 0x02; // 2 short
  static const int hapticError       = 0x03; // 3 short
  static const int hapticListening   = 0x04; // 1 long
  static const int hapticLowBattery  = 0x05; // 2 long
}
