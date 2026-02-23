import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/language/domain/entities/app_language.dart';

class LanguageSelectScreen extends StatelessWidget {
  final AppLanguage currentLanguage;

  const LanguageSelectScreen({super.key, required this.currentLanguage});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tilni tanlang")),
      body: ListView(
        children: AppLanguage.values.map((lang) {
          return ListTile(
            leading: Text(lang.flag, style: const TextStyle(fontSize: 24)),
            title: Text(lang.displayName),
            trailing: lang == currentLanguage
                ? const Icon(Icons.check, color: Colors.green)
                : null,
            onTap: () {
              context.pop(lang);
            },
          );
        }).toList(),
      ),
    );
  }
}
