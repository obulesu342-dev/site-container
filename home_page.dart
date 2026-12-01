import 'package:flutter/material.dart';
import 'browser_page.dart';
import 'site.dart';
import 'storage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Site> _sites = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await SiteStore.loadSites();
    setState(() {
      _sites = s;
      _loading = false;
    });
  }

  Future<void> _showEditor([Site? existing]) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final urlCtrl = TextEditingController(text: existing?.url ?? '');
    bool isolated = existing?.isolated ?? true;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(existing == null ? 'Add site' : 'Edit site'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
                textCapitalization: TextCapitalization.words,
              ),
              TextField(
                controller: urlCtrl,
                decoration: const InputDecoration(labelText: 'URL'),
                keyboardType: TextInputType.url,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Separate session'),
                subtitle: const Text('Own cookies and logins'),
                value: isolated,
                onChanged: (v) => setD(() => isolated = v),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Save')),
          ],
        ),
      ),
    );

    if (saved != true || urlCtrl.text.trim().isEmpty) return;
    final url = Site.normalizeUrl(urlCtrl.text);
    final name = nameCtrl.text.trim().isEmpty
        ? (Uri.tryParse(url)?.host ?? url)
        : nameCtrl.text.trim();

    setState(() {
      if (existing == null) {
        _sites.add(Site(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: name,
          url: url,
          isolated: isolated,
        ));
      } else {
        existing
          ..name = name
          ..url = url
          ..isolated = isolated;
      }
    });
    await SiteStore.saveSites(_sites);
  }

  Future<void> _delete(Site s) async {
    setState(() => _sites.remove(s));
    await SiteStore.saveSites(_sites);
    await SiteStore.deleteCookies(s.id);
  }

  void _menu(Site s) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('Edit'),
            onTap: () {
              Navigator.pop(ctx);
              _showEditor(s);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('Delete (and clear its session)'),
            onTap: () {
              Navigator.pop(ctx);
              _delete(s);
            },
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Site Containers')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showEditor(),
        icon: const Icon(Icons.add),
        label: const Text('Add site'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _sites.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'No sites yet.\nTap "Add site" to get started.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.9,
                  ),
                  itemCount: _sites.length,
                  itemBuilder: (ctx, i) {
                    final s = _sites[i];
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => BrowserPage(site: s)),
                      ),
                      onLongPress: () => _menu(s),
                      child: Ink(
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: cs.primaryContainer,
                              child: Text(
                                s.name.isNotEmpty
                                    ? s.name[0].toUpperCase()
                                    : '?',
                                style: TextStyle(
                                    fontSize: 20,
                                    color: cs.onPrimaryContainer),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(s.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center),
                            if (s.isolated)
                              Icon(Icons.lock_outline,
                                  size: 14, color: cs.outline),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
