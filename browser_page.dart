import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'site.dart';
import 'storage.dart';

class BrowserPage extends StatefulWidget {
  final Site site;
  const BrowserPage({super.key, required this.site});

  @override
  State<BrowserPage> createState() => _BrowserPageState();
}

class _BrowserPageState extends State<BrowserPage> {
  final _cm = CookieManager.instance();
  InAppWebViewController? _c;
  final Set<String> _origins = {};
  double _progress = 0;
  bool _ready = false;
  String _title = '';

  @override
  void initState() {
    super.initState();
    _title = widget.site.name;
    _prepare();
  }

  // Isolation: wipe the shared WebView cookie jar, then restore only this site's cookies.
  Future<void> _prepare() async {
    if (widget.site.isolated) {
      await _cm.deleteAllCookies();
      final saved = await SiteStore.loadCookies(widget.site.id);
      for (final m in saved) {
        try {
          await _cm.setCookie(
            url: WebUri(m['url'] as String),
            name: m['name'] as String,
            value: (m['value'] ?? '') as String,
            domain: m['domain'] as String?,
            path: (m['path'] as String?) ?? '/',
            expiresDate: m['expires'] as int?,
            isSecure: m['secure'] as bool?,
            isHttpOnly: m['httpOnly'] as bool?,
          );
        } catch (_) {}
      }
    }
    if (mounted) setState(() => _ready = true);
  }

  Future<void> _saveCookies() async {
    if (!widget.site.isolated) return;
    final out = <Map<String, dynamic>>[];
    for (final origin in _origins) {
      try {
        final cookies = await _cm.getCookies(url: WebUri(origin));
        for (final c in cookies) {
          out.add({
            'url': origin,
            'name': c.name,
            'value': c.value,
            'domain': c.domain,
            'path': c.path,
            'expires': c.expiresDate,
            'secure': c.isSecure,
            'httpOnly': c.isHttpOnly,
          });
        }
      } catch (_) {}
    }
    await SiteStore.saveCookies(widget.site.id, out);
  }

  Future<void> _exit() async {
    if (await _c?.canGoBack() ?? false) {
      _c!.goBack();
      return;
    }
    await _saveCookies();
    if (widget.site.isolated) await _cm.deleteAllCookies();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _exit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_title, overflow: TextOverflow.ellipsis),
          actions: [
            IconButton(
              icon: const Icon(Icons.arrow_forward),
              onPressed: () => _c?.goForward(),
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _c?.reload(),
            ),
          ],
          bottom: _progress < 1
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(3),
                  child: LinearProgressIndicator(value: _progress, minHeight: 3),
                )
              : null,
        ),
        body: !_ready
            ? const Center(child: CircularProgressIndicator())
            : InAppWebView(
                initialUrlRequest: URLRequest(url: WebUri(widget.site.url)),
                initialSettings: InAppWebViewSettings(
                  javaScriptEnabled: true,
                  domStorageEnabled: true,
                  databaseEnabled: true,
                  useShouldOverrideUrlLoading: false,
                  mediaPlaybackRequiresUserGesture: false,
                  allowsInlineMediaPlayback: true,
                  supportZoom: true,
                ),
                onWebViewCreated: (c) => _c = c,
                onProgressChanged: (_, p) =>
                    setState(() => _progress = p / 100),
                onTitleChanged: (_, t) {
                  if (t != null && t.isNotEmpty) setState(() => _title = t);
                },
                onLoadStop: (_, url) async {
                  if (url != null && url.scheme.startsWith('http')) {
                    _origins.add('${url.scheme}://${url.host}');
                    await _saveCookies();
                  }
                },
              ),
      ),
    );
  }
}
