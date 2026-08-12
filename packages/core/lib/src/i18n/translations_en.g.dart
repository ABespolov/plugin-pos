///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'translations.g.dart';

// Path: <root>
typedef TranslationsEn = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	dynamic operator[](String key) => $meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final Translations$common$en common = Translations$common$en._(_root);
	late final Translations$pos$en pos = Translations$pos$en._(_root);
	late final Translations$manager$en manager = Translations$manager$en._(_root);
}

// Path: common
class Translations$common$en {
	Translations$common$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Sold out'
	String get soldOut => 'Sold out';

	/// en: 'Available'
	String get available => 'Available';

	/// en: 'Try again'
	String get retry => 'Try again';

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Delete'
	String get delete => 'Delete';
}

// Path: pos
class Translations$pos$en {
	Translations$pos$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Order'
	String get title => 'Order';

	/// en: 'Nothing on the menu yet.'
	String get menuEmpty => 'Nothing on the menu yet.';

	/// en: 'Items added in the manager app appear here.'
	String get menuEmptyHint => 'Items added in the manager app appear here.';

	/// en: 'Tap an item to start.'
	String get orderEmpty => 'Tap an item to start.';

	/// en: 'Total'
	String get total => 'Total';

	/// en: 'Clear'
	String get clear => 'Clear';

	/// en: 'Remove'
	String get removeLine => 'Remove';

	/// en: 'Off the menu'
	String get lineOffMenu => 'Off the menu';

	/// en: 'New price'
	String get lineNewPrice => 'New price';

	/// en: 'Couldn't load the menu.'
	String get loadFailed => 'Couldn\'t load the menu.';
}

// Path: manager
class Translations$manager$en {
	Translations$manager$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(one) {1 item} (other) {{n} items}'
	String itemCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 item',
		other: '${n} items',
	);

	/// en: 'No items yet'
	String get noItems => 'No items yet';

	/// en: '{count} sold out'
	String soldOutCount({required Object count}) => '${count} sold out';

	/// en: 'Changes show on the POS immediately.'
	String get livePromise => 'Changes show on the POS immediately.';

	/// en: 'Add your first item and it appears on the counter straight away.'
	String get emptyHint => 'Add your first item and it appears on the counter straight away.';

	/// en: 'Couldn't load the menu.'
	String get loadFailed => 'Couldn\'t load the menu.';

	/// en: 'New item'
	String get newItem => 'New item';

	/// en: 'Add item'
	String get addItem => 'Add item';

	/// en: 'Save changes'
	String get saveChanges => 'Save changes';

	/// en: 'Name'
	String get fieldName => 'Name';

	/// en: 'Flat White…'
	String get namePlaceholder => 'Flat White…';

	/// en: 'Price'
	String get fieldPrice => 'Price';

	/// en: '0.00…'
	String get pricePlaceholder => '0.00…';

	/// en: 'Category'
	String get fieldCategory => 'Category';

	/// en: 'Delete item'
	String get deleteItem => 'Delete item';

	/// en: 'Delete {name}?'
	String deleteConfirm({required Object name}) => 'Delete ${name}?';

	/// en: 'It leaves the counter immediately. This cannot be undone.'
	String get deleteWarning => 'It leaves the counter immediately. This cannot be undone.';

	/// en: 'Give the item a name.'
	String get nameMissing => 'Give the item a name.';

	/// en: 'There is already an item with this name.'
	String get nameTaken => 'There is already an item with this name.';

	/// en: 'Enter a price, like 4.50.'
	String get priceInvalid => 'Enter a price, like 4.50.';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'common.soldOut' => 'Sold out',
			'common.available' => 'Available',
			'common.retry' => 'Try again',
			'common.cancel' => 'Cancel',
			'common.delete' => 'Delete',
			'pos.title' => 'Order',
			'pos.menuEmpty' => 'Nothing on the menu yet.',
			'pos.menuEmptyHint' => 'Items added in the manager app appear here.',
			'pos.orderEmpty' => 'Tap an item to start.',
			'pos.total' => 'Total',
			'pos.clear' => 'Clear',
			'pos.removeLine' => 'Remove',
			'pos.lineOffMenu' => 'Off the menu',
			'pos.lineNewPrice' => 'New price',
			'pos.loadFailed' => 'Couldn\'t load the menu.',
			'manager.itemCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 item', other: '${n} items', ), 
			'manager.noItems' => 'No items yet',
			'manager.soldOutCount' => ({required Object count}) => '${count} sold out',
			'manager.livePromise' => 'Changes show on the POS immediately.',
			'manager.emptyHint' => 'Add your first item and it appears on the counter straight away.',
			'manager.loadFailed' => 'Couldn\'t load the menu.',
			'manager.newItem' => 'New item',
			'manager.addItem' => 'Add item',
			'manager.saveChanges' => 'Save changes',
			'manager.fieldName' => 'Name',
			'manager.namePlaceholder' => 'Flat White…',
			'manager.fieldPrice' => 'Price',
			'manager.pricePlaceholder' => '0.00…',
			'manager.fieldCategory' => 'Category',
			'manager.deleteItem' => 'Delete item',
			'manager.deleteConfirm' => ({required Object name}) => 'Delete ${name}?',
			'manager.deleteWarning' => 'It leaves the counter immediately. This cannot be undone.',
			'manager.nameMissing' => 'Give the item a name.',
			'manager.nameTaken' => 'There is already an item with this name.',
			'manager.priceInvalid' => 'Enter a price, like 4.50.',
			_ => null,
		};
	}
}
