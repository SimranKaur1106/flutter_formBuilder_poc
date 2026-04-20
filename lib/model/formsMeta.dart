class FormMeta {
  final String id;
  final String title;
  final String createdAt;
  final int sectionCount;
  final int fieldCount;

  FormMeta({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.sectionCount,
    required this.fieldCount,
  });

  factory FormMeta.fromJson(Map<String, dynamic> json) {
    final sections = (json['sections'] as List? ?? []);
    final fieldCount = sections.fold<int>(
      0,
      (sum, s) => sum + ((s['fields'] as List?)?.length ?? 0),
    );
    return FormMeta(
      id: json['_id'] as String,
      title: json['title'] as String,
      createdAt: json['createdAt'] as String? ?? '',
      sectionCount: sections.length,
      fieldCount: fieldCount,
    );
  }
}
