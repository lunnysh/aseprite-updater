import "dart:io";

import "package:nes_ui/nes_ui.dart";

import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "package:aseprite_updater/core/extensions/extensions.dart";
import "package:aseprite_updater/core/functions/functions.dart";
import "package:aseprite_updater/core/logger.dart";
import "package:aseprite_updater/core/providers/providers.dart";

Future<void> Function() useLaunchAseprite(
  WidgetRef ref, {
  Future<void> Function(Directory) launcher = launchAseprite,
}) {
  final context = useContext();
  final l10n = context.l10n;

  return () async {
    try {
      final installation = ref.read(pathsProvider).installation;

      await launcher(installation);
    } catch (error, stackTrace) {
      logger.e("Failed to launch Aseprite", error: error, stackTrace: stackTrace);

      if (!context.mounted) return;

      NesSnackbar.show(context, text: l10n.aseprite_launch_failed, type: .error);
    }
  };
}
