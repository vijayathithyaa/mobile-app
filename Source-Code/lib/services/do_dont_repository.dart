import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/etiquette_models.dart';

/// Offline JSON-backed repository for Do/Don't etiquette rules.
class DoDontRepository {
  const DoDontRepository({this.assetPath = 'assets/data/do_dont_rules.json'});

  final String assetPath;

  Future<List<DoDontRule>> loadRules() async {
    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(DoDontRule.fromJson)
        .toList(growable: false);
  }
}
