import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class ProfilePhotoException implements Exception {
  const ProfilePhotoException(this.message);
  final String message;
  @override
  String toString() => message;
}

class ProfilePhotoSelection {
  const ProfilePhotoSelection({required this.bytes, required this.contentType});
  final Uint8List bytes;
  final String contentType;
}

/// Validates image bytes independently of a picker filename or declared MIME.
class ProfilePhotoValidator {
  ProfilePhotoValidator._();

  static const maxBytes = 5 * 1024 * 1024;

  static String? inferContentType(Uint8List bytes) {
    if (bytes.lengthInBytes >= 3 &&
        bytes[0] == 0xff &&
        bytes[1] == 0xd8 &&
        bytes[2] == 0xff) return 'image/jpeg';
    if (bytes.lengthInBytes >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4e &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0d &&
        bytes[5] == 0x0a &&
        bytes[6] == 0x1a &&
        bytes[7] == 0x0a) return 'image/png';
    if (bytes.lengthInBytes >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) return 'image/webp';
    return null;
  }

  static void validate(ProfilePhotoSelection selection) {
    if (selection.bytes.isEmpty || selection.bytes.lengthInBytes > maxBytes) {
      throw const ProfilePhotoException('Choose an image smaller than 5 MB.');
    }
    final detected = inferContentType(selection.bytes);
    if (detected == null || detected != selection.contentType) {
      throw const ProfilePhotoException(
          'Choose a valid JPEG, PNG, or WebP image.');
    }
  }
}

abstract interface class ProfilePhotoGateway {
  Future<String> replaceCurrent({
    required ProfilePhotoSelection photo,
    String? previousPhotoPath,
  });
  Future<bool> removeCurrent({required String photoPath});
}

class FirebaseProfilePhotoRepository implements ProfilePhotoGateway {
  FirebaseProfilePhotoRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    Uuid? uuid,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance,
        _uuid = uuid ?? const Uuid();

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final Uuid _uuid;

  String _ownedPath(String uid) => 'users/$uid/profile/';

  String _requireUserId() {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw const ProfilePhotoException('You are no longer signed in.');
    }
    return uid;
  }

  bool _isOwnedPath(String uid, String path) =>
      path.startsWith(_ownedPath(uid)) &&
      !path.substring(_ownedPath(uid).length).contains('/');

  void _debugLog(String message) {
    if (kDebugMode) debugPrint('Profile photo: $message');
  }

  ProfilePhotoException _storageFailure(
    FirebaseException error, {
    required String operation,
  }) {
    _debugLog('$operation failed (${error.code}).');
    final message = switch (error.code) {
      'unauthenticated' => 'Please sign in again before changing your photo.',
      'unauthorized' =>
        'You do not have permission to update this profile photo.',
      'bucket-not-found' || 'no-default-bucket' =>
        'Profile photo storage is not configured for this app.',
      'quota-exceeded' =>
        'Profile photo storage is temporarily unavailable. Try again later.',
      'retry-limit-exceeded' =>
        'The upload timed out. Check your connection and try again.',
      'object-not-found' =>
        'The saved profile photo could not be found. Try selecting it again.',
      _ => 'Could not $operation. Check your connection and try again.',
    };
    return ProfilePhotoException(message);
  }

  ProfilePhotoException _firestoreFailure(FirebaseException error) {
    _debugLog('profile metadata update failed (${error.code}).');
    final message = switch (error.code) {
      'unauthenticated' => 'Please sign in again before saving your photo.',
      'permission-denied' =>
        'You do not have permission to update this profile.',
      'unavailable' =>
        'Profile saving is temporarily unavailable. Try again shortly.',
      _ => 'Could not save your profile photo. Try again.',
    };
    return ProfilePhotoException(message);
  }

  @override
  Future<String> replaceCurrent({
    required ProfilePhotoSelection photo,
    String? previousPhotoPath,
  }) async {
    ProfilePhotoValidator.validate(photo);
    final uid = _requireUserId();
    final extension = switch (photo.contentType) {
      'image/jpeg' => 'jpg',
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => throw const ProfilePhotoException('Unsupported image format.'),
    };
    final path = '${_ownedPath(uid)}${_uuid.v4()}.$extension';
    final reference = _storage.ref(path);
    _debugLog(
        'uploading selected ${photo.contentType} image (${photo.bytes.lengthInBytes} bytes).');
    try {
      await reference.putData(
        photo.bytes,
        SettableMetadata(
            contentType: photo.contentType,
            cacheControl: 'public,max-age=31536000,immutable'),
      );
      _debugLog('upload completed.');
    } on FirebaseException catch (error) {
      throw _storageFailure(error, operation: 'upload the profile photo');
    }
    try {
      await _firestore
          .collection('user_data')
          .doc(uid)
          .update({'photoPath': path});
      _debugLog('profile photo reference saved.');
    } on FirebaseException catch (error) {
      try {
        await reference.delete();
      } on Object {
        // The new object is inaccessible to other users; retain it for safe cleanup.
      }
      throw _firestoreFailure(error);
    } on Object {
      try {
        await reference.delete();
      } on Object {
        // The new object is inaccessible to other users; retain it for safe cleanup.
      }
      rethrow;
    }
    if (previousPhotoPath != null &&
        previousPhotoPath != path &&
        _isOwnedPath(uid, previousPhotoPath)) {
      try {
        await _storage.ref(previousPhotoPath).delete();
      } on Object {
        // The newly persisted reference remains correct; cleanup can be retried later.
      }
    }
    _debugLog('profile photo replacement completed.');
    return path;
  }

  @override
  Future<bool> removeCurrent({required String photoPath}) async {
    final uid = _requireUserId();
    if (!_isOwnedPath(uid, photoPath)) {
      throw const ProfilePhotoException(
          'This photo does not belong to the signed-in account.');
    }
    try {
      await _firestore.collection('user_data').doc(uid).update({
        'photoPath': FieldValue.delete(),
      });
      _debugLog('profile photo reference removed.');
    } on FirebaseException catch (error) {
      throw _firestoreFailure(error);
    }
    try {
      await _storage.ref(photoPath).delete();
      _debugLog('stored profile photo removed.');
      return true;
    } on FirebaseException catch (error) {
      _debugLog('stored profile photo cleanup failed (${error.code}).');
      return false;
    } on Object {
      return false;
    }
  }
}

/// Shared, account-scoped avatar. A new object path on replacement prevents stale images.
class ProfilePhotoAvatar extends StatefulWidget {
  const ProfilePhotoAvatar({
    required this.photoPath,
    required this.initials,
    super.key,
    this.radius = 32,
    this.resolveUrl,
  });

  final String? photoPath;
  final String initials;
  final double radius;
  final Future<String> Function(String path)? resolveUrl;

  @override
  State<ProfilePhotoAvatar> createState() => _ProfilePhotoAvatarState();
}

class _ProfilePhotoAvatarState extends State<ProfilePhotoAvatar> {
  late Future<String?> _url;

  @override
  void initState() {
    super.initState();
    _url = _resolve();
  }

  @override
  void didUpdateWidget(covariant ProfilePhotoAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photoPath != widget.photoPath) _url = _resolve();
  }

  Future<String?> _resolve() async {
    final path = widget.photoPath;
    if (path == null || path.isEmpty) return null;
    try {
      return await (widget.resolveUrl ??
          (value) => FirebaseStorage.instance.ref(value).getDownloadURL())(path);
    } on FirebaseException catch (error) {
      if (kDebugMode) {
        debugPrint('Profile photo: saved photo could not be loaded (${error.code}).');
      }
      return null;
    }
  }

  Widget _fallback() => CircleAvatar(
        radius: widget.radius,
        backgroundColor: const Color(0xFF2E7D32),
        child: Text(
          widget.initials.isEmpty
              ? '?'
              : widget.initials.substring(0, 1).toUpperCase(),
          style: TextStyle(color: Colors.white, fontSize: widget.radius),
        ),
      );

  @override
  Widget build(BuildContext context) => FutureBuilder<String?>(
        future: _url,
        builder: (context, snapshot) {
          final url = snapshot.data;
          if (snapshot.connectionState == ConnectionState.waiting &&
              widget.photoPath != null) {
            return CircleAvatar(
              radius: widget.radius,
              backgroundColor: const Color(0xFFE8F5E9),
              child: SizedBox(
                width: widget.radius,
                height: widget.radius,
                child: const CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          }
          if (url == null) return _fallback();
          return CircleAvatar(
            radius: widget.radius,
            backgroundColor: const Color(0xFFE8F5E9),
            backgroundImage: NetworkImage(url),
            onBackgroundImageError: (_, __) {},
            child: null,
          );
        },
      );
}
