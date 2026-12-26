import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/services/firebase_startup.dart';

void main() {
  testWidgets('startup configures Firestore without disabling its network',
      (tester) async {
    setupFirebaseCoreMocks();
    addTearDown(() => TestFirebaseCoreHostApi.setUp(null));

    const disableNetworkChannel =
        'dev.flutter.pigeon.cloud_firestore_platform_interface.'
        'FirebaseFirestoreHostApi.disableNetwork';
    final messenger = tester.binding.defaultBinaryMessenger;
    var disableNetworkCalls = 0;
    messenger.setMockMessageHandler(disableNetworkChannel, (_) async {
      disableNetworkCalls++;
      return const StandardMessageCodec().encodeMessage(<Object?>[null]);
    });
    addTearDown(() {
      messenger.setMockMessageHandler(disableNetworkChannel, null);
    });

    await initializeFirebase();

    expect(FirebaseFirestore.instance.settings.cacheSizeBytes,
        Settings.CACHE_SIZE_UNLIMITED);
    expect(disableNetworkCalls, 0);
  });
}
