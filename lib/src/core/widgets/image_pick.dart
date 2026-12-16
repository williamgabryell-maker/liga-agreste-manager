import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'common.dart';

/// Escolhe imagem da galeria, reduz e devolve data URI base64 pequena
/// (guardada na própria coluna, sem precisar de Storage).
Future<String?> pickImageDataUri(BuildContext context) async {
  try {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 256,
      maxHeight: 256,
      imageQuality: 70,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (bytes.length > 180000) {
      if (context.mounted) {
        showMessage(context, 'Imagem muito grande. Escolha outra menor.');
      }
      return null;
    }
    final mime = file.mimeType ?? 'image/jpeg';
    return 'data:$mime;base64,${base64Encode(bytes)}';
  } catch (_) {
    if (context.mounted) {
      showMessage(context, 'Não foi possível abrir a galeria.');
    }
    return null;
  }
}

/// Campo de imagem com prévia e botão de escolher/remover.
class ImagePickField extends StatelessWidget {
  const ImagePickField({
    super.key,
    required this.label,
    required this.image,
    required this.onChanged,
    this.round = false,
  });
  final String label;
  final String image;
  final ValueChanged<String> onChanged;
  final bool round;
  @override
  Widget build(BuildContext context) => Row(
        children: [
          CrestImage(image: image, size: 56, round: round),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          TextButton(
            onPressed: () async {
              final picked = await pickImageDataUri(context);
              if (picked != null) onChanged(picked);
            },
            child: Text(image.isEmpty ? 'Escolher' : 'Trocar'),
          ),
          if (image.isNotEmpty)
            IconButton(
              tooltip: 'Remover imagem',
              icon: const Icon(Icons.close),
              onPressed: () => onChanged(''),
            ),
        ],
      );
}
