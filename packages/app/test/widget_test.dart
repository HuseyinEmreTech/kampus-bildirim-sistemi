import 'package:campus_app/main.dart' as root;
import 'package:campus_app/mobil/main.dart' as mobil;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rootMain_opensMobileShell', () {
    expect(identical(root.main, mobil.main), isTrue);
  });
}
