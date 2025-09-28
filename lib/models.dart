class ContentItem {
  final String id;            // hvis du ikke bruker id, kan denne også være optional
  final String title;
  final String? description;
  final String? body;
  final String? audioAsset;

  ContentItem({
    required this.id,
    required this.title,
    this.description,
    this.body,
    this.audioAsset,
  });

  factory ContentItem.fromJson(Map<String, dynamic> json) {
    return ContentItem(
      id: (json['id'] as String?) ?? json['title'] as String, // fallback til tittel hvis id mangler
      title: json['title'] as String,
      description: json['description'] as String?, // <-- nullable
      body: json['body'] as String?,               // <-- nullable
      audioAsset: json['audioAsset'] as String?,   // <-- nullable
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    if (description != null) 'description': description,
    if (body != null) 'body': body,
    if (audioAsset != null) 'audioAsset': audioAsset,
  };
}
