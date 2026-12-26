import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Adds the licenses of the bundled fonts to the license page.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (name, file) in [
      ('Bodoni Moda', 'OFL-BodoniModa'),
      ('DM Sans', 'OFL-DMSans'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        name,
      ], await rootBundle.loadString('assets/fonts/$file.txt'));
    }
  });
}
