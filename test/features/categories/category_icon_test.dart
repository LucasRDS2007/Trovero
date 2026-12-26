import 'package:flutter_test/flutter_test.dart';
import 'package:trovero/shared/theme/category_icon.dart';

void main() {
  test('ícone que saiu da escolha continua na categoria que já o usa', () {
    expect(CategoryIcon.fromKey('workout'), CategoryIcon.workout);
    expect(
      CategoryIcon.choicesFor(CategoryIcon.workout),
      contains(CategoryIcon.workout),
    );
    expect(
      CategoryIcon.choicesFor(CategoryIcon.book),
      isNot(contains(CategoryIcon.workout)),
    );
  });
}
