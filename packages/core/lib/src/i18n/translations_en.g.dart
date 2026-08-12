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

	/// en: 'Save'
	String get save => 'Save';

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

	/// en: 'The menu is empty'
	String get menuEmpty => 'The menu is empty';

	/// en: 'Tap an item to start an order'
	String get orderEmpty => 'Tap an item to start an order';

	/// en: 'Total'
	String get total => 'Total';

	/// en: 'Charge {amount}'
	String checkout({required Object amount}) => 'Charge ${amount}';

	/// en: 'Clear order'
	String get clearOrder => 'Clear order';

	/// en: 'Was {previous}, now {current}'
	String lineRepriced({required Object previous, required Object current}) => 'Was ${previous}, now ${current}';

	/// en: 'No longer on the menu'
	String get lineRemoved => 'No longer on the menu';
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

	/// en: 'Edit item'
	String get editItem => 'Edit item';

	/// en: 'Name'
	String get fieldName => 'Name';

	/// en: 'Price'
	String get fieldPrice => 'Price';

	/// en: 'Category'
	String get fieldCategory => 'Category';

	/// en: 'Delete {name}?'
	String deleteConfirm({required Object name}) => 'Delete ${name}?';

	/// en: 'Enter a price like 3.50'
	String get invalidPrice => 'Enter a price like 3.50';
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
			'common.save' => 'Save',
			'common.delete' => 'Delete',
			'pos.title' => 'Order',
			'pos.menuEmpty' => 'The menu is empty',
			'pos.orderEmpty' => 'Tap an item to start an order',
			'pos.total' => 'Total',
			'pos.checkout' => ({required Object amount}) => 'Charge ${amount}',
			'pos.clearOrder' => 'Clear order',
			'pos.lineRepriced' => ({required Object previous, required Object current}) => 'Was ${previous}, now ${current}',
			'pos.lineRemoved' => 'No longer on the menu',
			'manager.itemCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 item', other: '${n} items', ), 
			'manager.noItems' => 'No items yet',
			'manager.soldOutCount' => ({required Object count}) => '${count} sold out',
			'manager.livePromise' => 'Changes show on the POS immediately.',
			'manager.emptyHint' => 'Add your first item and it appears on the counter straight away.',
			'manager.loadFailed' => 'Couldn\'t load the menu.',
			'manager.newItem' => 'New item',
			'manager.editItem' => 'Edit item',
			'manager.fieldName' => 'Name',
			'manager.fieldPrice' => 'Price',
			'manager.fieldCategory' => 'Category',
			'manager.deleteConfirm' => ({required Object name}) => 'Delete ${name}?',
			'manager.invalidPrice' => 'Enter a price like 3.50',
			_ => null,
		};
	}
}
