import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../storage/json_store.dart';

/// Light, dark, or like the phone.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._store)
    : super(
        ThemeMode.values.asNameMap()[_store.read(storageKey)] ??
            ThemeMode.system,
      );

  static const storageKey = 'theme';

  final JsonStore _store;

  void choose(ThemeMode mode) {
    unawaited(_store.write(storageKey, mode.name));
    emit(mode);
  }
}
