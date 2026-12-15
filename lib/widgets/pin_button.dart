import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/services/home_widget.dart';
import 'launcher_publisher.dart';

class PinButton extends StatefulWidget {
  const PinButton({super.key, required this.widgetId});
  final String widgetId;
  @override
  State<PinButton> createState() => _PinButtonState();
}

class _PinButtonState extends State<PinButton> {
  bool busy = false;
  Future<void> pin() async {
    setState(() => busy = true);
    String? message;
    try {
      final ready = await LauncherPublisher.prepare(widget.widgetId);
      if (!mounted || ModalRoute.isCurrentOf(context) == false) return;
      if (!ready) {
        message = 'Couldn’t refresh this widget. Tap to try again.';
      } else {
        final requested = await const MethodChannel('com.gridline.app/pin')
            .invokeMethod<bool>('pin', widget.widgetId);
        if (requested != true)
          message =
              'Hold a blank spot on your home screen, then choose Widgets → GridLine.';
      }
    } on PlatformException {
      message =
          'Hold a blank spot on your home screen, then choose Widgets → GridLine.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
    if (mounted && message != null)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => !androidHome
      ? const SizedBox.shrink()
      : OutlinedButton.icon(
          onPressed: busy ? null : pin,
          icon: const Icon(Icons.add_to_home_screen, size: 18),
          label: Text(busy ? 'Preparing widget…' : 'Add to home screen'));
}
