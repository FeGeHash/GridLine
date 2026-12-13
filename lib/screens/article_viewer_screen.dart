import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

bool validArticle(String url) {
  final uri = Uri.tryParse(url);
  return uri != null &&
      uri.scheme == 'https' &&
      uri.host.isNotEmpty &&
      uri.userInfo.isEmpty;
}

class ArticleViewerScreen extends StatefulWidget {
  const ArticleViewerScreen({super.key, required this.url});
  final String url;
  @override
  State<ArticleViewerScreen> createState() => _ReaderState();
}

class _ReaderState extends State<ArticleViewerScreen> {
  WebViewController? controller;
  int progress = 0;
  bool failed = false;
  String domain = '';
  @override
  void initState() {
    super.initState();
    open();
  }

  Future<void> open() async {
    try {
      if (!validArticle(widget.url)) throw const FormatException();
      final web = WebViewController();
      await web.setJavaScriptMode(JavaScriptMode.unrestricted);
      await web.setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (r) => validArticle(r.url)
            ? NavigationDecision.navigate
            : NavigationDecision.prevent,
        onPageStarted: (url) {
          if (mounted)
            setState(() {
              domain = Uri.parse(url).host;
              progress = 0;
            });
        },
        onProgress: (v) {
          if (mounted) setState(() => progress = v);
        },
        onWebResourceError: (e) {
          if (mounted && e.isForMainFrame == true)
            setState(() => failed = true);
        },
      ));
      if (!mounted) return;
      setState(() => controller = web);
      await web.loadRequest(Uri.parse(widget.url));
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  Future<void> back() async {
    final web = controller;
    if (!failed && web != null && await web.canGoBack()) {
      await web.goBack();
    } else if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) back();
      },
      child: Scaffold(
          appBar: AppBar(
              leading: BackButton(onPressed: back),
              title: Text(domain,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15)),
              actions: [CloseButton(onPressed: () => Navigator.pop(context))]),
          body: SafeArea(
              child: failed
                  ? Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Text('Could not load this story.'),
                      TextButton.icon(
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                          onPressed: () {
                            setState(() {
                              controller = null;
                              failed = false;
                              progress = 0;
                            });
                            open();
                          })
                    ]))
                  : Column(children: [
                      if (progress < 100)
                        LinearProgressIndicator(
                            value: progress == 0 ? null : progress / 100),
                      if (controller != null)
                        Expanded(child: WebViewWidget(controller: controller!))
                    ]))));
}
