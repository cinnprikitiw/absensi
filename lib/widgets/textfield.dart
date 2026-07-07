import 'package:flutter/material.dart';

class MyTextField extends StatelessWidget {

  final TextEditingController controller;
  final String hint;
  final bool obscure;

  const MyTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.obscure = false,
  });

  @override
  Widget build(BuildContext context) {

    return TextField(

      controller: controller,

      obscureText: obscure,

      decoration: InputDecoration(

        hintText: hint,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),

      ),

    );

  }

}