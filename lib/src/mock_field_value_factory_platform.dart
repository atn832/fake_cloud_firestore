import 'package:fake_cloud_firestore/src/mock_field_value_platform.dart';
import 'package:cloud_firestore_platform_interface/cloud_firestore_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockFieldValueFactoryPlatform
    with
        // ignore: invalid_use_of_visible_for_testing_member
        MockPlatformInterfaceMixin
    implements
        FieldValueFactoryPlatform {
  @override
  FieldValuePlatform delete() {
    return MockFieldValuePlatform(FakeFieldValue.delete);
  }

  @override
  FieldValuePlatform serverTimestamp() {
    return MockFieldValuePlatform(FakeFieldValue.serverTimestamp);
  }

  @override
  FieldValuePlatform increment(num value) {
    return MockFieldValuePlatform(FieldValueIncrement(value));
  }

  @override
  FieldValuePlatform minimum(num value) {
    return MockFieldValuePlatform(_FieldValueExtremum.minimum(value));
  }

  @override
  FieldValuePlatform maximum(num value) {
    return MockFieldValuePlatform(_FieldValueExtremum.maximum(value));
  }

  @override
  FieldValuePlatform arrayRemove(List elements) {
    return MockFieldValuePlatform(FieldValueArrayRemove(elements));
  }

  @override
  FieldValuePlatform arrayUnion(List elements) {
    return MockFieldValuePlatform(FieldValueArrayUnion(elements));
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FieldValueExtremum extends FakeFieldValue {
  final num value;
  final bool isMinimum;

  const _FieldValueExtremum.minimum(this.value) : isMinimum = true;
  const _FieldValueExtremum.maximum(this.value) : isMinimum = false;

  @override
  void updateDocument(Map<String, dynamic> document, String key) {
    final current = document[key];
    if (current is! num || value.isNaN) {
      document[key] = value;
      return;
    }

    // Firestore propagates NaN and keeps the stored zero, including its sign.
    if (current.isNaN || (current == 0 && value == 0)) return;

    // Unlike < and >, compareTo preserves precision for large ints vs doubles.
    final order = value.compareTo(current);
    if (isMinimum ? order < 0 : order > 0) {
      document[key] = value;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is _FieldValueExtremum &&
      isMinimum == other.isMinimum &&
      value.runtimeType == other.value.runtimeType &&
      value == other.value;

  @override
  int get hashCode => Object.hash(isMinimum, value.runtimeType, value);
}
