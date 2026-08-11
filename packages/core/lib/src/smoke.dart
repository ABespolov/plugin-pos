import 'package:freezed_annotation/freezed_annotation.dart';

part 'smoke.freezed.dart';

@freezed
abstract class Smoke with _$Smoke {
  const factory Smoke({required String id, required int priceMinor}) = _Smoke;
}
