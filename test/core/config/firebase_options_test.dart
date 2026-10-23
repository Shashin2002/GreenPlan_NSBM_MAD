import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/firebase_options.dart';

void main() {
  test('configures Android for the verified Firebase project and app', () {
    expect(DefaultFirebaseOptions.android.projectId, 'smart-gebere-d230e');
    expect(
      DefaultFirebaseOptions.android.appId,
      '1:530152096547:android:1a242e0c0008b4b6008296',
    );
  });

  test('configures Web for the verified Firebase project and app', () {
    expect(DefaultFirebaseOptions.web.projectId, 'smart-gebere-d230e');
    expect(
      DefaultFirebaseOptions.web.appId,
      '1:530152096547:web:edd671227b281d91008296',
    );
  });
}
