import 'package:mocktail/mocktail.dart';

// Register fallback values
void registerTestFallbacks() {
  registerFallbackValue(<String, String>{});
  registerFallbackValue(Duration.zero);
  registerFallbackValue(<String, dynamic>{});
  registerFallbackValue(Uri());
}
