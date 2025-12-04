import 'package:flutter/material.dart';

class CrudButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isEditing;

  const CrudButton({
    super.key,
    required this.onPressed,
    this.isEditing = false,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      child: Text(isEditing ? 'Actualizar' : 'Agregar'),
    );
  }
}
