import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:form_builder_poc/presentation/DynamicFormScreen.dart';
import 'package:form_builder_poc/presentation/formListScreen.dart';
import 'package:http/http.dart' as http;

// ═══════════════════════════════════════════════
// MODELS
// ═══════════════════════════════════════════════

// ═══════════════════════════════════════════════
// DYNAMIC FORM SCREEN
// ═══════════════════════════════════════════════

// ═══════════════════════════════════════════════
// MAIN
// ═══════════════════════════════════════════════

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dynamic Form',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),

      // Option A: fetch from API
      home: const FormsListScreen(baseUrl: 'http://192.168.0.120:8000'),
      // const DynamicFormScreen(
      //   apiUrl: 'http://192.168.1.5:8000/api/forms/69bbbbd9acb033f4758d1ea0',
      // ),

      // Option B: pass JSON directly
      // home: DynamicFormScreen(
      //   jsonData: jsonDecode(rawJsonString) as Map<String, dynamic>,
      // ),
    );
  }
}
