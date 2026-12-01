class Site {
  final String id;
  String name;
  String url;
  bool isolated; // keep this site's cookies/logins separate from other sites

  Site({
    required this.id,
    required this.name,
    required this.url,
    this.isolated = true,
  });

  factory Site.fromJson(Map<String, dynamic> j) => Site(
        id: j['id'] as String,
        name: j['name'] as String,
        url: j['url'] as String,
        isolated: (j['isolated'] as bool?) ?? true,
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'url': url, 'isolated': isolated};

  static String normalizeUrl(String input) {
    final t = input.trim();
    if (t.startsWith('http://') || t.startsWith('https://')) return t;
    return 'https://$t';
  }
}
