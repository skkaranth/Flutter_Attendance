// lib/actual/utils/logger.dart

import 'package:flutter/foundation.dart';

/// A custom logger to prevent long strings from being truncated in the debug console.
void talk(String message) {
  if (kDebugMode) {
    // The max length of a single log message.
    // You can adjust this value if needed.
    const int maxLogLength = 800;

    // If the message is short enough, just print it.
    if (message.length <= maxLogLength) {
      debugPrint(message);
    } else {
      // Split the long message into chunks and print each one.
      int i = 0;
      while (i < message.length) {
        int end = i + maxLogLength;
        if (end > message.length) {
          end = message.length;
        }
        debugPrint(message.substring(i, end));
        i = end;
      }
    }
  }
}
