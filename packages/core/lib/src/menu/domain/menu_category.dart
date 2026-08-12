enum MenuCategory {
  coffee,
  tea,
  pastry,
  cold;

  String get label => switch (this) {
    .coffee => 'Coffee',
    .tea => 'Tea',
    .pastry => 'Pastry',
    .cold => 'Cold',
  };

  String get wire => name;

  /// An unknown value files the item somewhere rather than throwing: an item in
  /// no group is an order nobody can ring up.
  static MenuCategory fromWire(String value) => values.firstWhere(
    (category) => category.wire == value,
    orElse: () => coffee,
  );
}
