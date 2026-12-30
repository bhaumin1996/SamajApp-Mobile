import 'package:flutter/material.dart';

enum TransliterationFieldType {
  generalText,
  email,
  upiId,
  password,
  numeric,
}

typedef TransliterateFetcher = Future<List<String>> Function(String input);

/// A Gujarati-capable text field that offers tap-to-accept transliteration
/// suggestions (e.g., "Tame kem cho" -> "તમે કેમ છો").
/// Excludes email, UPI ID, password, and numeric fields (TC-LNG-06)
/// and degrades gracefully when the transliteration service is down (TC-LNG-04).
class GujaratiTextField extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final TransliterationFieldType fieldType;
  final TransliterateFetcher? transliterateFetcher;
  final String? Function(String?)? validator;

  const GujaratiTextField({
    super.key,
    required this.controller,
    required this.labelText,
    this.fieldType = TransliterationFieldType.generalText,
    this.transliterateFetcher,
    this.validator,
  });

  bool get isTransliterationAllowed =>
      fieldType == TransliterationFieldType.generalText;

  @override
  State<GujaratiTextField> createState() => _GujaratiTextFieldState();
}

class _GujaratiTextFieldState extends State<GujaratiTextField> {
  List<String> _suggestions = [];

  Future<void> _onChanged(String value) async {
    if (!widget.isTransliterationAllowed ||
        widget.transliterateFetcher == null ||
        value.trim().isEmpty) {
      if (_suggestions.isNotEmpty) {
        setState(() => _suggestions = []);
      }
      return;
    }

    try {
      final results = await widget.transliterateFetcher!(value);
      if (mounted) {
        setState(() => _suggestions = results);
      }
    } catch (_) {
      // TC-LNG-04: Typing and saving still work if transliteration service is down.
      if (mounted && _suggestions.isNotEmpty) {
        setState(() => _suggestions = []);
      }
    }
  }

  void _acceptSuggestion(String suggestion) {
    widget.controller.text = suggestion;
    widget.controller.selection = TextSelection.fromPosition(
      TextPosition(offset: suggestion.length),
    );
    setState(() => _suggestions = []);
  }

  @override
  Widget build(BuildContext context) {
    final obscure = widget.fieldType == TransliterationFieldType.password;
    final keyboardType = switch (widget.fieldType) {
      TransliterationFieldType.email => TextInputType.emailAddress,
      TransliterationFieldType.numeric => TextInputType.phone,
      _ => TextInputType.text,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: widget.controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          validator: widget.validator,
          onChanged: _onChanged,
          decoration: InputDecoration(
            labelText: widget.labelText,
          ),
        ),
        if (_suggestions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(
              spacing: 8,
              children: _suggestions
                  .map(
                    (s) => ActionChip(
                      label: Text(s),
                      onPressed: () => _acceptSuggestion(s),
                    ),
                  )
                  .toList(),
            ),
          ),
      ],
    );
  }
}
