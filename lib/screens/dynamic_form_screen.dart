import 'dart:convert';

import 'package:flutter/material.dart';

import '../data/form_json.dart';
import '../models/dynamic_form_model.dart';

class DynamicFormScreen extends StatefulWidget {
  const DynamicFormScreen({super.key});

  @override
  State<DynamicFormScreen> createState() => _DynamicFormScreenState();
}

class _DynamicFormScreenState extends State<DynamicFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final DynamicFormModel _formModel;

  final Map<String, TextEditingController> _controllers = {};
  final Map<String, dynamic> _formValues = {};

  @override
  void initState() {
    super.initState();

    _formModel = DynamicFormModel.fromJson(dynamicFormJson);

    // init controllers + default values
    for (final f in _formModel.fields) {
      if (f.type == FieldType.text ||
          f.type == FieldType.email ||
          f.type == FieldType.number ||
          f.type == FieldType.date) {
        _controllers[f.keyName] = TextEditingController();
      } else if (f.type == FieldType.dropdown) {
        _formValues[f.keyName] = null;
      } else if (f.type == FieldType.checkbox) {
        _formValues[f.keyName] = false;
      }
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_formModel.formName)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              ..._formModel.fields.map(_buildField).toList(),
              const SizedBox(height: 18),
              ElevatedButton(onPressed: _submit, child: const Text("Submit")),
              const SizedBox(height: 10),
              OutlinedButton(onPressed: _clear, child: const Text("Clear")),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(DynamicField field) {
    switch (field.type) {
      case FieldType.text:
      case FieldType.number:
      case FieldType.email:
        return _buildTextField(field);

      case FieldType.date:
        return _buildDateField(field);

      case FieldType.dropdown:
        return _buildDropdown(field);

      case FieldType.checkbox:
        return _buildCheckbox(field);

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTextField(DynamicField field) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: _controllers[field.keyName],
        maxLength: field.maxLength,
        keyboardType: field.type == FieldType.number
            ? TextInputType.number
            : field.type == FieldType.email
            ? TextInputType.emailAddress
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: field.label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (field.requiredField && (value == null || value.trim().isEmpty)) {
            return "${field.label} is required";
          }

          // extra validations
          if (field.keyName == "mobileNumber" &&
              value != null &&
              value.isNotEmpty) {
            if (value.length != 10) return "Mobile number must be 10 digits";
          }

          if (field.type == FieldType.email &&
              value != null &&
              value.isNotEmpty) {
            final emailRegex = RegExp(r"^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$");
            if (!emailRegex.hasMatch(value)) return "Enter valid email";
          }

          return null;
        },
        onChanged: (val) => _formValues[field.keyName] = val.trim(),
      ),
    );
  }

  Widget _buildDateField(DynamicField field) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: _controllers[field.keyName],
        readOnly: true,
        decoration: InputDecoration(
          labelText: field.label,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.calendar_month),
        ),
        validator: (value) {
          if (field.requiredField && (value == null || value.trim().isEmpty)) {
            return "${field.label} is required";
          }
          return null;
        },
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            firstDate: DateTime(1900),
            lastDate: DateTime.now(),
            initialDate: DateTime.now(),
          );

          if (picked != null) {
            final formatted =
                "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
            _controllers[field.keyName]!.text = formatted;
            _formValues[field.keyName] = formatted;
          }
        },
      ),
    );
  }

  Widget _buildDropdown(DynamicField field) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: _formValues[field.keyName],
        decoration: InputDecoration(
          labelText: field.label,
          border: const OutlineInputBorder(),
        ),
        items: (field.options ?? [])
            .map((o) => DropdownMenuItem(value: o, child: Text(o)))
            .toList(),
        onChanged: (val) => setState(() {
          _formValues[field.keyName] = val;
        }),
        validator: (value) {
          if (field.requiredField && value == null) {
            return "${field.label} is required";
          }
          return null;
        },
      ),
    );
  }

  Widget _buildCheckbox(DynamicField field) {
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(field.label),
      value: _formValues[field.keyName] ?? false,
      onChanged: (val) => setState(() {
        _formValues[field.keyName] = val ?? false;
      }),
      controlAffinity: ListTileControlAffinity.leading,
      subtitle:
          field.requiredField && (_formValues[field.keyName] ?? false) == false
          ? const Text("Required", style: TextStyle(color: Colors.red))
          : null,
    );
  }

  void _clear() {
    for (final c in _controllers.values) {
      c.clear();
    }

    for (final f in _formModel.fields) {
      if (f.type == FieldType.checkbox) _formValues[f.keyName] = false;
      if (f.type == FieldType.dropdown) _formValues[f.keyName] = null;
    }

    setState(() {});
  }

  void _submit() {
    // required checkbox validation
    for (final f in _formModel.fields) {
      if (f.type == FieldType.checkbox &&
          f.requiredField &&
          (_formValues[f.keyName] != true)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("${f.label} is required")));
        return;
      }
    }

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    // merge controller values
    for (final entry in _controllers.entries) {
      _formValues[entry.key] = entry.value.text.trim();
    }

    debugPrint("✅ Final Output JSON => ${jsonEncode(_formValues)}");

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Form Submitted ✅"),
        content: SingleChildScrollView(
          child: Text(const JsonEncoder.withIndent("  ").convert(_formValues)),
        ),
      ),
    );
  }
}
