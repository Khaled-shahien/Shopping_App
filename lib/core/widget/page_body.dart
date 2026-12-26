import 'dart:math';

import 'package:flutter/material.dart';

/// Space on both sides of a page: 16 on a phone, and as much as needed on a
/// tablet to keep [maxWidth] for the content.
double pageMargin(BuildContext context, {double maxWidth = 1000}) =>
    max(16, (MediaQuery.sizeOf(context).width - maxWidth) / 2);
