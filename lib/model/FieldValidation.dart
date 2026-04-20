class FieldValidation {
  final String? pattern;
  final String? helperText;

  FieldValidation({this.pattern, this.helperText});

  factory FieldValidation.fromJson(Map<String, dynamic> json) {
    return FieldValidation(
      pattern: json['pattern'] as String?,
      helperText: json['helperText'] as String?,
    );
  }
}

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

class FieldModel {
  final String label;
  final String name;
  final String type;
  final bool isRequired;
  final String? placeholder;
  final List<String> options;
  final FieldValidation? validation;
  final String? matchWith;
  final FieldConditional? conditional;

  FieldModel({
    required this.label,
    required this.name,
    required this.type,
    required this.isRequired,
    this.placeholder,
    required this.options,
    this.validation,
    this.matchWith,
    this.conditional,
  });

  factory FieldModel.fromJson(Map<String, dynamic> json) {
    return FieldModel(
      label: json['label'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      isRequired: json['required'] as bool? ?? false,
      placeholder: json['placeholder'] as String?,
      options: List<String>.from(json['options'] as List? ?? []),
      validation: json['validation'] != null
          ? FieldValidation.fromJson(json['validation'] as Map<String, dynamic>)
          : null,
      matchWith: json['matchWith'] as String?,
      conditional: json['conditional'] != null
          ? FieldConditional.fromJson(
              json['conditional'] as Map<String, dynamic>,
            )
          : null,
    );
  }
}

class SectionModel {
  final String title;
  final List<FieldModel> fields;

  SectionModel({required this.title, required this.fields});

  factory SectionModel.fromJson(Map<String, dynamic> json) {
    return SectionModel(
      title: json['title'] as String,
      fields: (json['fields'] as List)
          .map((f) => FieldModel.fromJson(f as Map<String, dynamic>))
          .toList(),
    );
  }
}

class FormSchema {
  final String id;
  final String title;
  final List<SectionModel> sections;

  FormSchema({required this.id, required this.title, required this.sections});

  factory FormSchema.fromJson(Map<String, dynamic> json) {
    return FormSchema(
      id: json['_id'] as String,
      title: json['title'] as String,
      sections: (json['sections'] as List)
          .map((s) => SectionModel.fromJson(s as Map<String, dynamic>))
          .toList(),
    );
  }
}
