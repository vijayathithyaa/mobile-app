import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/etiquette_models.dart';

/// Offline JSON-backed repository for workplace Situation Guide scenarios.
class SituationGuideRepository {
  const SituationGuideRepository({this.assetPath = 'assets/data/situation_guides.json'});

  final String assetPath;

  Future<List<SituationGuide>> loadGuides() async {
    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(SituationGuide.fromJson)
        .toList(growable: false);
  }
}
