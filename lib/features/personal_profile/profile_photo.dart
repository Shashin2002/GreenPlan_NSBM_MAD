import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import 'personal_profile.dart';

class ProfilePhotoException implements Exception {
  const ProfilePhotoException(this.message);
  final String message;
  @override
  String toString() => message;
}

class ProfilePhotoTimeoutException extends ProfilePhotoException {
  const ProfilePhotoTimeoutException(super.message);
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

  static String normalizeContentType(String contentType) {
    final value = contentType.trim().toLowerCase();
    final mime = value.split(';').first.trim();
    return switch (mime) {
      'image/jpg' => 'image/jpeg',
      'image/x-png' => 'image/png',
      'image/x-webp' => 'image/webp',
      _ => mime,
    };
  }

  static String? inferContentType(Uint8List bytes) {
    if (bytes.lengthInBytes >= 3 &&
        bytes[0] == 0xff &&
        bytes[1] == 0xd8 &&
        bytes[2] == 0xff) {
      return 'image/jpeg';
    }
    if (bytes.lengthInBytes >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4e &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0d &&
        bytes[5] == 0x0a &&
        bytes[6] == 0x1a &&
        bytes[7] == 0x0a) {
      return 'image/png';
    }
    if (bytes.lengthInBytes >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'image/webp';
    }
    return null;
  }

  static void validate(ProfilePhotoSelection selection) {
    if (selection.bytes.isEmpty || selection.bytes.lengthInBytes > maxBytes) {
      throw const ProfilePhotoException('Choose an image smaller than 5 MB.');
    }
    final contentType = normalizeContentType(selection.contentType);
    final detected = inferContentType(selection.bytes);
    if (detected == null || detected != contentType) {
      throw const ProfilePhotoException(
        'Choose a valid JPEG, PNG, or WebP image.',
      );
    }
  }
}

abstract interface class ProfilePhotoGateway {
  Future<String> replaceCurrent({
    required ProfilePhotoSelection photo,
    String? previousPhotoPath,
  });
  Future<bool> removeCurrent({
    String? photoPath,
    CloudinaryProfileImage? profileImage,
  });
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

  @override
  Future<String> replaceCurrent({
    required ProfilePhotoSelection photo,
    String? previousPhotoPath,
  }) async {
    ProfilePhotoValidator.validate(photo);
    final uid = _requireUserId();
    final contentType =
        ProfilePhotoValidator.normalizeContentType(photo.contentType);
    final extension = switch (contentType) {
      'image/jpeg' => 'jpg',
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => throw const ProfilePhotoException('Unsupported image format.'),
    };
    final path = '${_ownedPath(uid)}${_uuid.v4()}.$extension';
    final reference = _storage.ref(path);
    try {
      await reference
          .putData(
            photo.bytes,
            SettableMetadata(
              contentType: contentType,
              cacheControl: 'public,max-age=31536000,immutable',
            ),
          )
          .timeout(const Duration(seconds: 30));
    } on TimeoutException {
      throw const ProfilePhotoTimeoutException(
        'The profile photo upload timed out. Check your profile before trying again.',
      );
    } on FirebaseException catch (error) {
      throw ProfilePhotoException(_storageErrorMessage(error));
    }
    try {
      try {
        await _firestore
            .collection('user_data')
            .doc(uid)
            .update({'photoPath': path}).timeout(const Duration(seconds: 20));
      } on TimeoutException {
        throw const ProfilePhotoTimeoutException(
          'The profile save timed out. Reload your profile before trying again.',
        );
      } on FirebaseException catch (error) {
        throw ProfilePhotoException(_firestoreErrorMessage(error));
      }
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
    return path;
  }

  @override
  Future<bool> removeCurrent({
    String? photoPath,
    CloudinaryProfileImage? profileImage,
  }) async {
    if (profileImage != null) {
      throw const ProfilePhotoException(
        'Use the secure profile service to remove this photo.',
      );
    }
    if (photoPath == null || photoPath.isEmpty) return true;
    final uid = _requireUserId();
    if (!_isOwnedPath(uid, photoPath)) {
      throw const ProfilePhotoException(
        'This photo does not belong to the signed-in account.',
      );
    }
    try {
      await _firestore
          .collection('user_data')
          .doc(uid)
          .update({'photoPath': FieldValue.delete()}).timeout(
        const Duration(seconds: 20),
      );
    } on TimeoutException {
      throw const ProfilePhotoTimeoutException(
        'The photo removal timed out. Reload your profile before trying again.',
      );
    } on FirebaseException catch (error) {
      throw ProfilePhotoException(_firestoreErrorMessage(error));
    }
    try {
      await _storage
          .ref(photoPath)
          .delete()
          .timeout(const Duration(seconds: 20));
      return true;
    } on TimeoutException {
      return false;
    } on FirebaseException {
      return false;
    }
  }

  String _storageErrorMessage(FirebaseException error) => switch (error.code) {
        'unauthenticated' =>
          'Please sign in again before changing your profile photo.',
        'unauthorized' =>
          'You do not have permission to change this profile photo.',
        'bucket-not-found' ||
        'no-default-bucket' =>
          'Profile photo storage is not configured for this app.',
        'quota-exceeded' =>
          'Profile photo storage is temporarily unavailable. Try again later.',
        _ =>
          'Could not upload the profile photo. Check your connection and try again.',
      };

  String _firestoreErrorMessage(FirebaseException error) =>
      switch (error.code) {
        'unauthenticated' => 'Please sign in again before saving your photo.',
        'permission-denied' =>
          'You do not have permission to update this profile.',
        'unavailable' =>
          'Profile saving is temporarily unavailable. Try again shortly.',
        _ => 'Could not save your profile photo. Try again.',
      };
}

/// Shared, account-scoped avatar. A new object path on replacement prevents stale images.
class ProfilePhotoAvatar extends StatefulWidget {
  const ProfilePhotoAvatar({
    required this.photoPath,
    required this.initials,
    super.key,
    this.radius = 32,
    this.resolveUrl,
    this.photoUrl,
    this.resolveImageProvider,
  });

  final String? photoPath;
  final String initials;
  final double radius;
  final Future<String> Function(String path)? resolveUrl;
  final String? photoUrl;
  final ImageProvider<Object> Function(String url)? resolveImageProvider;

  @override
  State<ProfilePhotoAvatar> createState() => _ProfilePhotoAvatarState();
}

class _ProfilePhotoAvatarState extends State<ProfilePhotoAvatar> {
  late Future<String?> _url;
  bool _imageFailed = false;
  Timer? _imageLoadTimer;
  ImageStream? _imageStream;
  ImageStreamListener? _imageListener;
  ImageProvider<Object>? _imageProvider;

  @override
  void initState() {
    super.initState();
    _url = _resolve();
  }

  @override
  void didUpdateWidget(covariant ProfilePhotoAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photoPath != widget.photoPath ||
        oldWidget.photoUrl != widget.photoUrl) {
      _clearImageMonitor();
      _imageFailed = false;
      _imageProvider = null;
      _url = _resolve();
    }
  }

  void _clearImageMonitor() {
    _imageLoadTimer?.cancel();
    _imageLoadTimer = null;
    final stream = _imageStream;
    final listener = _imageListener;
    if (stream != null && listener != null) {
      stream.removeListener(listener);
    }
    _imageStream = null;
    _imageListener = null;
  }

  void _monitorImage(String url) {
    _clearImageMonitor();
    final provider =
        widget.resolveImageProvider?.call(url) ?? NetworkImage(url);
    _imageProvider = provider;
    final stream = provider.resolve(createLocalImageConfiguration(context));
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (_, __) => _clearImageMonitor(),
      onError: (Object _, StackTrace? __) {
        _clearImageMonitor();
        if (mounted) setState(() => _imageFailed = true);
      },
    );
    _imageStream = stream;
    _imageListener = listener;
    _imageLoadTimer = Timer(const Duration(seconds: 12), () {
      _clearImageMonitor();
      if (mounted) setState(() => _imageFailed = true);
    });
    stream.addListener(listener);
  }

  Future<String?> _resolve() async {
    final photoUrl = widget.photoUrl;
    final uri = Uri.tryParse(photoUrl ?? '');
    if (photoUrl != null &&
        uri != null &&
        uri.scheme == 'https' &&
        uri.host == 'res.cloudinary.com') {
      _monitorImage(photoUrl);
      return photoUrl;
    }
    final path = widget.photoPath;
    if (path == null || path.isEmpty) return null;
    try {
      final url = await (widget.resolveUrl ??
              (value) =>
                  FirebaseStorage.instance.ref(value).getDownloadURL())(path)
          .timeout(const Duration(seconds: 12));
      if (!mounted) return null;
      _monitorImage(url);
      return url;
    } on TimeoutException {
      return null;
    } on FirebaseException {
      return null;
    }
  }

  @override
  void dispose() {
    _clearImageMonitor();
    super.dispose();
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
          if (_imageFailed) return _fallback();
          if (snapshot.connectionState == ConnectionState.waiting &&
              (widget.photoPath != null || widget.photoUrl != null)) {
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
            backgroundImage: _imageProvider ?? NetworkImage(url),
            onBackgroundImageError: (_, __) {
              if (mounted && !_imageFailed) {
                setState(() => _imageFailed = true);
              }
            },
          );
        },
      );
}
