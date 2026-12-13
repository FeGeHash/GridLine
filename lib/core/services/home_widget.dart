import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const homeChannel = MethodChannel('com.gridline.app/custom');
bool get androidHome =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

Future<void> clearHomeWidget() async {
  if (androidHome) await homeChannel.invokeMethod('clear');
}
