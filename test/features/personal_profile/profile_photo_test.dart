import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/personal_profile/profile_photo.dart';

void main() {
  test('accepts JPEG bytes below the size limit', () {
    final photo = ProfilePhotoSelection(
      bytes: Uint8List.fromList([0xff, 0xd8, 0xff, 0x00]),
      contentType: 'image/jpeg',
    );
    expect(() => ProfilePhotoValidator.validate(photo), returnsNormally);
  });

  test('rejects mismatched and corrupted image data', () {
    final photo = ProfilePhotoSelection(
      bytes: Uint8List.fromList([1, 2, 3]),
      contentType: 'image/png',
    );
    expect(
      () => ProfilePhotoValidator.validate(photo),
      throwsA(isA<ProfilePhotoException>()),
    );
  });

  test('rejects an image over the 5 MB limit', () {
    final photo = ProfilePhotoSelection(
      bytes: Uint8List(ProfilePhotoValidator.maxBytes + 1),
      contentType: 'image/jpeg',
    );
    expect(
      () => ProfilePhotoValidator.validate(photo),
      throwsA(isA<ProfilePhotoException>()),
    );
  });

  test('accepts common MIME aliases and parameters for valid image data', () {
    final png = ProfilePhotoSelection(
      bytes: Uint8List.fromList(
        [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a],
      ),
      contentType: 'IMAGE/X-PNG; charset=utf-8',
    );
    final jpeg = ProfilePhotoSelection(
      bytes: Uint8List.fromList([0xff, 0xd8, 0xff, 0x00]),
      contentType: 'image/jpg',
    );
    expect(() => ProfilePhotoValidator.validate(png), returnsNormally);
    expect(() => ProfilePhotoValidator.validate(jpeg), returnsNormally);
    expect(
      ProfilePhotoValidator.normalizeContentType(png.contentType),
      'image/png',
    );
  });

  test('recognizes PNG and WebP signatures without trusting a filename', () {
    expect(
      ProfilePhotoValidator.inferContentType(
        Uint8List.fromList(
          [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a],
        ),
      ),
      'image/png',
    );
    expect(
      ProfilePhotoValidator.inferContentType(
        Uint8List.fromList(
          [0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x45, 0x42, 0x50],
        ),
      ),
      'image/webp',
    );
  });
}
