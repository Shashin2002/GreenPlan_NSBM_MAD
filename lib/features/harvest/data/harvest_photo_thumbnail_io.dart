import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

Widget harvestPhotoThumbnail(XFile file) => Image.file(
      File(file.path),
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const ColoredBox(
        color: Color(0xFFEAF1E7),
        child: Center(child: Text('📷')),
      ),
    );
