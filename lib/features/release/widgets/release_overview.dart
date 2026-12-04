import "dart:io";

import "package:flutter/material.dart";
import "package:nes_ui/nes_ui.dart";

import "package:hooks_riverpod/hooks_riverpod.dart";

import "package:aseprite_updater/core/extensions/extensions.dart";
import "package:aseprite_updater/core/functions/functions.dart";
import "package:aseprite_updater/core/hooks/hooks.dart";
import "package:aseprite_updater/core/theme/theme.dart";
import "package:aseprite_updater/features/release/providers/providers.dart";

import "release_modal.dart";

class ReleaseOverview extends HookConsumerWidget {
  final ValueChanged<String> onUpdate;
  final Future<void> Function(Directory) launcher;

  const new({required this.onUpdate, this.launcher = launchAseprite, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final releases = ref.watch(releasesProvider);

    final theme = Theme.of(context);
    final l10n = context.l10n;

    final launch = useLaunchAseprite(ref, launcher: launcher);

    return switch (releases) {
      AsyncData(:final value) when value.current != value.latest.tagName => Column(
        spacing: theme.spacing.lg,
        mainAxisAlignment: .center,
        children: [
          NesIcon(iconData: NesIcons.download, size: const .square(64)),
          Text("${l10n.aseprite} ${value.current}"),
          Row(
            spacing: theme.spacing.lg,
            mainAxisAlignment: .center,
            children: [
              NesButton.text(
                type: .normal,
                text: l10n.changelog,
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) =>
                      ReleaseModal(tagName: value.latest.tagName, body: value.latest.body),
                ),
              ),
              NesButton.text(
                type: .primary,
                text: l10n.update,
                onPressed: () => onUpdate(value.latest.tagName),
              ),
            ],
          ),
        ],
      ),
      AsyncData(:final value) when value.current == value.latest.tagName => Column(
        mainAxisAlignment: .center,
        spacing: theme.spacing.lg,
        children: [
          NesIcon(iconData: NesIcons.penguin, size: const .square(64)),
          Column(
            mainAxisAlignment: .center,
            children: [
              Text(l10n.aseprite, style: theme.textTheme.headlineLarge),
              SizedBox(height: theme.spacing.sm),
              NesContainer(
                backgroundColor: theme.palette.error,
                borderColor: theme.palette.error,
                padding: .symmetric(horizontal: theme.spacing.sm, vertical: theme.spacing.xs),
                child: Text(
                  value.current!,
                  style: TextStyle(color: theme.palette.lightLabel, fontSize: 10),
                ),
              ),
            ],
          ),
          SizedBox(height: theme.spacing.lg),
          NesButton.text(type: .primary, text: l10n.open, onPressed: launch),
        ],
      ),
      AsyncData(:final value) => Column(
        mainAxisAlignment: .center,
        spacing: theme.spacing.lg,
        children: [
          NesIcon(iconData: NesIcons.moon, size: const .square(64)),
          Text(l10n.build_start_message),
          SizedBox(height: theme.spacing.lg),
          NesButton.text(
            type: .primary,
            text: l10n.build_start,
            onPressed: () => onUpdate(value.latest.tagName),
          ),
        ],
      ),
      AsyncLoading() => const Center(child: NesHourglassLoadingIndicator()),
      AsyncError() => Center(child: Text(l10n.something_went_wrong)),
    };
  }
}
