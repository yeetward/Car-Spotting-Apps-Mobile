import 'package:flutter_driver/flutter_driver.dart';
import 'package:test/test.dart';
import 'package:flutter/material.dart';

void main() {
  group('HomeScreen Firestore tests', () {
    late FlutterDriver driver;

    setUpAll(() async {
      driver = await FlutterDriver.connect();
    });

    tearDownAll(() async {
      await driver.close();
    });

    test('Shows "No pictures available" when empty', () async {
      final noPicturesText = find.text('No pictures available');
      await driver.waitFor(noPicturesText);
    });

    test('Shows titles from Firestore documents', () async {
      final car1Text = find.text('Car 1');
      final car2Text = find.text('Car 2');

      await driver.waitFor(car1Text);
      await driver.waitFor(car2Text);
    });
  });
}
