import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:form_builder_poc/model/FieldValidation.dart';
import 'package:http/http.dart' as http;

class DynamicFormScreen extends StatefulWidget {
  final String? apiUrl;
  final Map<String, dynamic>? jsonData;

  const DynamicFormScreen({super.key, this.apiUrl, this.jsonData})
    : assert(
        apiUrl != null || jsonData != null,
        'Provide either apiUrl or jsonData',
      );

  @override
  State<DynamicFormScreen> createState() => _DynamicFormScreenState();
}

class _DynamicFormScreenState extends State<DynamicFormScreen> {
  final _formKey = GlobalKey<FormState>();

  FormSchema? _schema;
  bool _loading = true;
  String? _error;

  final Map<String, dynamic> _values = {};

  @override
  void initState() {
    super.initState();
    if (widget.jsonData != null) {
      _parseSchema(widget.jsonData!);
    } else {
      _fetchFromApi();
    }
  }

  void _parseSchema(Map<String, dynamic> data) {
    try {
      setState(() {
        _schema = FormSchema.fromJson(data);
        _loading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to parse schema: $e';
        _loading = false;
      });
    }
  }

  Future<void> _fetchFromApi() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await http.get(Uri.parse(widget.apiUrl!));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        _parseSchema(data);
      } else {
        setState(() {
          _error = 'Server error: ${response.statusCode}';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Network error: $e';
        _loading = false;
      });
    }
  }

  void _setValue(String name, dynamic value) {
    setState(() => _values[name] = value);
  }

  bool _isVisible(FieldModel field) {
    if (field.conditional == null) return true;
    return _values[field.conditional!.field]?.toString() ==
        field.conditional!.value;
  }

  String? _validate(FieldModel field, dynamic rawValue) {
    final value = rawValue?.toString().trim() ?? '';

    if (field.isRequired && value.isEmpty) {
      return '${field.label} is required';
    }
    if (value.isNotEmpty && field.validation?.pattern != null) {
      if (!RegExp(field.validation!.pattern!).hasMatch(value)) {
        return field.validation!.helperText ?? 'Invalid value';
      }
    }
    if (value.isNotEmpty && field.matchWith != null) {
      final other = _values[field.matchWith!]?.toString().trim() ?? '';
      if (value != other) return 'Does not match ${field.matchWith}';
    }
    return null;
  }

  // ═══════════════════════════════════════════════
  // FIELD BUILDERS
  // ═══════════════════════════════════════════════

  InputDecoration _decoration(FieldModel field) {
    return InputDecoration(
      labelText: field.label + (field.isRequired ? ' *' : ''),
      hintText: field.placeholder,
      helperText: field.validation?.helperText,
      helperMaxLines: 2,
      border: const OutlineInputBorder(),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    );
  }

  Widget _buildTextField(FieldModel field) {
    TextInputType kbType;
    if (field.type == 'number') {
      kbType = TextInputType.number;
    } else if (field.type == 'email') {
      kbType = TextInputType.emailAddress;
    } else {
      kbType = TextInputType.text;
    }
    return TextFormField(
      keyboardType: kbType,
      initialValue: _values[field.name]?.toString(),
      decoration: _decoration(field),
      onChanged: (v) => _setValue(field.name, v),
      validator: (v) => _validate(field, v),
    );
  }

  Widget _buildTextarea(FieldModel field) {
    return TextFormField(
      maxLines: 4,
      initialValue: _values[field.name]?.toString(),
      decoration: _decoration(field).copyWith(alignLabelWithHint: true),
      onChanged: (v) => _setValue(field.name, v),
      validator: (v) => _validate(field, v),
    );
  }

  Widget _buildDropdown(FieldModel field) {
    return DropdownButtonFormField<String>(
      value: _values[field.name] as String?,
      decoration: _decoration(field),
      items: field.options
          .map((o) => DropdownMenuItem(value: o, child: Text(o)))
          .toList(),
      onChanged: (v) => _setValue(field.name, v),
      validator: (v) => _validate(field, v),
    );
  }

  Widget _buildRadioGroup(FieldModel field) {
    return FormField<String>(
      initialValue: _values[field.name]?.toString(),
      validator: (v) => _validate(field, v),
      builder: (state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            field.label + (field.isRequired ? ' *' : ''),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          ...field.options.map(
            (opt) => RadioListTile<String>(
              dense: true,
              visualDensity: VisualDensity.compact,
              contentPadding: EdgeInsets.zero,
              title: Text(opt),
              value: opt,
              groupValue: _values[field.name]?.toString(),
              onChanged: (v) {
                _setValue(field.name, v);
                state.didChange(v);
              },
            ),
          ),
          if (state.hasError)
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 4),
              child: Text(
                state.errorText!,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCheckbox(FieldModel field) {
    return FormField<bool>(
      initialValue: _values[field.name] == true,
      validator: (v) {
        if (field.isRequired && v != true) {
          return field.validation?.helperText ?? '${field.label} is required';
        }
        return null;
      },
      builder: (state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CheckboxListTile(
            dense: true,
            visualDensity: VisualDensity.compact,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(field.label, style: const TextStyle(fontSize: 14)),
            value: _values[field.name] == true,
            onChanged: (v) {
              _setValue(field.name, v);
              state.didChange(v);
            },
          ),
          if (state.hasError)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Text(
                state.errorText!,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilePicker(FieldModel field) {
    final pickedName = _values[field.name]?.toString() ?? '';
    return FormField<String>(
      initialValue: pickedName,
      validator: (v) {
        if (field.isRequired && (v == null || v.trim().isEmpty)) {
          return '${field.label} is required';
        }
        return null;
      },
      builder: (state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            field.label + (field.isRequired ? ' *' : ''),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              // TODO: plug in file_picker package:
              final result = await FilePicker.platform.pickFiles(
                type: FileType.custom,
                allowedExtensions: ['jpg', 'jpeg'],
              );
              if (result != null) {
                final name = result.files.single.name;
                _setValue(field.name, name);
                state.didChange(name);
              }
            },
            icon: const Icon(Icons.upload_file_outlined),
            label: Text(pickedName.isNotEmpty ? pickedName : 'Choose file'),
          ),
          if (field.validation?.helperText != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                field.validation!.helperText!,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          if (state.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                state.errorText!,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildField(FieldModel field) {
    if (!_isVisible(field)) return const SizedBox.shrink();

    Widget child;
    switch (field.type) {
      case 'text':
      case 'email':
      case 'number':
        child = _buildTextField(field);
        break;
      case 'textarea':
        child = _buildTextarea(field);
        break;
      case 'select':
        child = _buildDropdown(field);
        break;
      case 'radio':
        child = _buildRadioGroup(field);
        break;
      case 'checkbox':
        child = _buildCheckbox(field);
        break;
      case 'file':
        child = _buildFilePicker(field);
        break;
      default:
        child = _buildTextField(field);
    }

    return Padding(padding: const EdgeInsets.only(bottom: 18), child: child);
  }

  Widget _buildSection(SectionModel section) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              section.title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.primary,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 4),
            Divider(color: Colors.grey.shade200),
            const SizedBox(height: 8),
            ...section.fields.map(_buildField),
          ],
        ),
      ),
    );
  }

  void _onSubmit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      debugPrint('Submitted values: $_values');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Form submitted successfully!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ═══════════════════════════════════════════════
  // BUILD
  // ═══════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 52, color: Colors.red),
                const SizedBox(height: 16),
                Text(_error!, textAlign: TextAlign.center),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _fetchFromApi,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_schema!.title),
        centerTitle: true,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            ..._schema!.sections.map(_buildSection),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _onSubmit,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Submit',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
