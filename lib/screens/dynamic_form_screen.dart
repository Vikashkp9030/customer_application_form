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
      backgroundColor: const Color(0xffF7F7FB),
      appBar: AppBar(title: Text(_formModel.formName), centerTitle: true),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                _headerCard(),
                const SizedBox(height: 16),

                // all dynamic fields
                ..._formModel.fields.map(_buildField).toList(),

                const SizedBox(height: 22),
                _actionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- UI Helpers ----------------

  Widget _headerCard() {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: const [
            CircleAvatar(radius: 22, child: Icon(Icons.assignment_outlined)),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                "Fill details carefully.\nAll required fields must be completed.",
                style: TextStyle(fontSize: 13, height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.check_circle_outline),
            onPressed: _submit,
            label: const Text("Submit"),
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.refresh),
            onPressed: _clear,
            label: const Text("Clear Form"),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _fieldCard({required Widget child}) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: child,
      ),
    );
  }

  String _labelWithRequired(DynamicField field) {
    return field.requiredField ? "${field.label} *" : field.label;
  }

  InputDecoration _inputDecoration(String label, {IconData? icon}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon == null ? null : Icon(icon),
      filled: true,
      fillColor: const Color(0xffFAFAFF),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.blue.shade400, width: 1.5),
      ),
    );
  }

  // ---------------- Dynamic Field Builder ----------------

  Widget _buildField(DynamicField field) {
    switch (field.type) {
      case FieldType.text:
      case FieldType.number:
      case FieldType.email:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _fieldCard(child: _buildTextField(field)),
        );

      case FieldType.date:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _fieldCard(child: _buildDateField(field)),
        );

      case FieldType.dropdown:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _fieldCard(child: _buildDropdown(field)),
        );

      case FieldType.checkbox:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _fieldCard(child: _buildCheckbox(field)),
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTextField(DynamicField field) {
    IconData? icon;
    if (field.type == FieldType.email) icon = Icons.email_outlined;
    if (field.type == FieldType.number) icon = Icons.numbers_outlined;
    if (field.keyName == "firstName" || field.keyName == "lastName") {
      icon = Icons.person_outline;
    }

    return TextFormField(
      controller: _controllers[field.keyName],
      maxLength: field.maxLength,
      keyboardType: field.type == FieldType.number
          ? TextInputType.number
          : field.type == FieldType.email
          ? TextInputType.emailAddress
          : TextInputType.text,
      decoration: _inputDecoration(_labelWithRequired(field), icon: icon),
      validator: (value) {
        if (field.requiredField && (value == null || value.trim().isEmpty)) {
          return "${field.label} is required";
        }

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
    );
  }

  Widget _buildDateField(DynamicField field) {
    return TextFormField(
      controller: _controllers[field.keyName],
      readOnly: true,
      decoration: _inputDecoration(
        _labelWithRequired(field),
        icon: Icons.calendar_month_outlined,
      ).copyWith(suffixIcon: const Icon(Icons.arrow_drop_down)),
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
    );
  }

  Widget _buildDropdown(DynamicField field) {
    return DropdownButtonFormField<String>(
      value: _formValues[field.keyName],
      decoration: _inputDecoration(
        _labelWithRequired(field),
        icon: Icons.keyboard_arrow_down,
      ),
      items: (field.options ?? [])
          .map((o) => DropdownMenuItem(value: o, child: Text(o)))
          .toList(),
      onChanged: (val) => setState(() => _formValues[field.keyName] = val),
      validator: (value) {
        if (field.requiredField && value == null) {
          return "${field.label} is required";
        }
        return null;
      },
    );
  }

  Widget _buildCheckbox(DynamicField field) {
    final bool checked = _formValues[field.keyName] ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Checkbox(
              value: checked,
              onChanged: (val) => setState(() {
                _formValues[field.keyName] = val ?? false;
              }),
            ),
            Expanded(
              child: Text(
                _labelWithRequired(field),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        if (field.requiredField && checked == false)
          const Padding(
            padding: EdgeInsets.only(left: 12),
            child: Text(
              "Required",
              style: TextStyle(fontSize: 12, color: Colors.red),
            ),
          ),
      ],
    );
  }

  // ---------------- Actions ----------------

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
