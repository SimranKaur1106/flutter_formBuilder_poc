class FieldConditional {
  final String field;
  final String value;

  FieldConditional({required this.field, required this.value});

  factory FieldConditional.fromJson(Map<String, dynamic> json) {
    return FieldConditional(
      field: json['field'] as String,
      value: json['value'] as String,
    );
  }
}
