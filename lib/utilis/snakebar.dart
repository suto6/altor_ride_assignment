import 'package:cherry_toast/cherry_toast.dart';
import 'package:cherry_toast/resources/arrays.dart';
import 'package:flutter/material.dart';

enum SnackbarType { success, error }

void showAppSnackbar({
  required BuildContext context,
  required SnackbarType type,
  required String description,
}) {
  switch (type) {
    case SnackbarType.success:
      CherryToast.success(
        toastDuration: const Duration(milliseconds: 2000),
        height: 70,
        toastPosition: Position.top,
        animationType: AnimationType.fromTop,
        backgroundColor: Colors.green.withAlpha(40),
        shadowColor: Colors.white,
        displayCloseButton: false,
        title: const Text(
          "Successful",
          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
        ),
        description: Text(
          description,
          style: const TextStyle(color: Colors.green),
        ),
      ).show(context);
      break;

    case SnackbarType.error:
      CherryToast.error(
        toastDuration: const Duration(milliseconds: 2500),
        height: 70,
        toastPosition: Position.top,
        animationType: AnimationType.fromTop,
        backgroundColor: Colors.red.withAlpha(40),
        shadowColor: Colors.white,
        displayCloseButton: false,
        title: const Text(
          "Error",
          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
        ),
        description: Text(
          description,
          style: const TextStyle(color: Colors.red),
        ),
      ).show(context);
      break;
  }
}