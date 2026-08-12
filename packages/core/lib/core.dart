/// Models, repositories and business logic shared by the POS and manager apps.
///
/// Both apps import `package:core/core.dart` and nothing under `src/`.
library;

export 'src/firebase/bootstrap.dart';
export 'src/i18n/translations.g.dart';
export 'src/menu/data/menu_repository.dart';
export 'src/menu/domain/menu_board.dart';
export 'src/menu/domain/menu_category.dart';
export 'src/menu/domain/menu_item.dart';
export 'src/menu/domain/menu_sort.dart';
export 'src/money/money.dart';
