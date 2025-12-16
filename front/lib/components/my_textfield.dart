import 'package:flutter/material.dart';

/// Reusable text field with optional password visibility toggle
class MyTextfield extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final bool obscureText;

  const MyTextfield({
    super.key,
    required this.controller,
    required this.hintText,
    required this.obscureText,
  });

  @override
  State<MyTextfield> createState() => _MyTextfieldState();
}

class _MyTextfieldState extends State<MyTextfield> {
  late bool _obscure;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0),
      child: TextField(
        controller: widget.controller,
        obscureText: _obscure,
        decoration: InputDecoration(
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: const Color.fromARGB(255, 158, 133, 234), width: 2),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: const Color.fromARGB(255, 255, 255, 255), width: 2),
          ),
          fillColor: const Color.fromARGB(255, 235, 236, 237),
          filled: true,
          border: OutlineInputBorder(),
          hintText: widget.hintText,
          hintStyle: TextStyle(color: const Color.fromARGB(255, 23, 22, 22)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20.0),
          suffixIcon: widget.obscureText
              ? IconButton(
                  icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _obscure = !_obscure),
                )
              : null,
        ),
      ),
    );
  }
}

