import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/etiquette_models.dart';

/// Holds global shell state: active navigation destination and theme mode.
@immutable
class NavigationState {
  const NavigationState({
    this.selectedDestination = AppDestination.home,
    this.themeMode = ThemeMode.system,
  });

  final AppDestination selectedDestination;
  final ThemeMode themeMode;

  int get selectedIndex => selectedDestination.index;

  NavigationState copyWith({
    AppDestination? selectedDestination,
    ThemeMode? themeMode,
  }) {
    return NavigationState(
      selectedDestination: selectedDestination ?? this.selectedDestination,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

/// ViewModel managing bottom navigation tab changes and theme switching.
class NavigationViewModel extends Notifier<NavigationState> {
  @override
  NavigationState build() => const NavigationState();

  void selectDestination(AppDestination destination) {
    if (state.selectedDestination == destination) return;
    state = state.copyWith(selectedDestination: destination);
  }

  void selectIndex(int index) {
    if (index < 0 || index >= AppDestination.values.length) return;
    selectDestination(AppDestination.values[index]);
  }

  void cycleThemeMode() {
    final next = switch (state.themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    state = state.copyWith(themeMode: next);
  }
}

final navigationViewModelProvider =
    NotifierProvider<NavigationViewModel, NavigationState>(
  NavigationViewModel.new,
);
