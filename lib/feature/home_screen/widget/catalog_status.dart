import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/widget/status_message.dart';
import '../cubit/product_cubit.dart';

/// What to show instead of products while there are none, or null when the
/// catalog is there.
Widget? catalogStatus(BuildContext context, ProductState catalog) =>
    switch (catalog.status) {
      CatalogStatus.ready => null,
      CatalogStatus.loading => const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Loading products'),
      ),
      CatalogStatus.failure => StatusMessage(
        icon: Icons.cloud_off_outlined,
        title: 'Products could not be loaded',
        message: catalog.error!,
        actionLabel: 'Try again',
        onAction: context.read<ProductCubit>().refresh,
      ),
    };
