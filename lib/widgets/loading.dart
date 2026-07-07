import 'package:flutter/material.dart';

class Loading {

  static show(BuildContext context){

    showDialog(

      context: context,

      barrierDismissible: false,

      builder: (_){

        return const Center(
          child: CircularProgressIndicator(),
        );

      },

    );

  }

  static close(BuildContext context){

    Navigator.pop(context);

  }

}