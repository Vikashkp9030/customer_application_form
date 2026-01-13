enum FieldType { text, number, email, date, dropdown, checkbox, unknown }

extension FieldTypeX on FieldType {
  static FieldType fromString(String? type) {
    switch (type?.toLowerCase()) {
      case "text":
        return FieldType.text;
      case "number":
        return FieldType.number;
      case "email":
        return FieldType.email;
      case "date":
        return FieldType.date;
      case "dropdown":
        return FieldType.dropdown;
      case "checkbox":
        return FieldType.checkbox;
      default:
        return FieldType.unknown;
    }
  }
}

class DynamicFormModel {
  final String formName;
  final List<DynamicField> fields;

  DynamicFormModel({required this.formName, required this.fields});

  factory DynamicFormModel.fromJson(Map<String, dynamic> json) {
    return DynamicFormModel(
      formName: json["formName"] ?? "Dynamic Form",
      fields: (json["fields"] as List)
          .map((e) => DynamicField.fromJson(e))
          .toList(),
    );
  }
}

class DynamicField {
  final String keyName;
  final String label;
  final FieldType type;
  final bool requiredField;
  final int? maxLength;
  final List<String>? options;

  DynamicField({
    required this.keyName,
    required this.label,
    required this.type,
    required this.requiredField,
    this.maxLength,
    this.options,
  });

  factory DynamicField.fromJson(Map<String, dynamic> json) {
    return DynamicField(
      keyName: json["key"],
      label: json["label"],
      type: FieldTypeX.fromString(json["type"]),
      requiredField: json["required"] ?? false,
      maxLength: json["maxLength"],
      options: json["options"] != null
          ? List<String>.from(json["options"])
          : null,
    );
  }
}
