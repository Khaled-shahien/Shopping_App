import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum HomeTab { shop, favorites, bag, account }

/// The open tab of the home screen.
class TabCubit extends Cubit<HomeTab> {
  TabCubit() : super(HomeTab.shop);

  void open(HomeTab tab) => emit(tab);
}

/// Closes the pages above the home screen and opens [tab].
void openTab(BuildContext context, HomeTab tab) {
  context.read<TabCubit>().open(tab);
  Navigator.popUntil(context, (route) => route.isFirst);
}
