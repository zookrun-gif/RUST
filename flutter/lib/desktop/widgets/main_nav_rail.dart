import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/desktop/pages/desktop_tab_page.dart';
import 'package:flutter_hbb/desktop/widgets/tabbar_widget.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:get/get.dart';

class MainNavRail extends StatelessWidget {
  const MainNavRail({Key? key, required this.controller}) : super(key: key);

  final DesktopTabController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 88,
      color: scheme.surfaceContainerHighest,
      child: Obx(() {
        final selected = controller.state.value.tabs.isEmpty
            ? kTabLabelHomePage
            : controller.state.value.selectedTabInfo.key;
        return Column(
          children: [
            SizedBox(height: isMacOS ? 36 : 12),
            _RailButton(
              icon: Icons.search,
              label: translate('Search'),
              selected: false,
              filled: true,
              onTap: () => controller.jumpToByKey(kTabLabelHomePage),
            ),
            const SizedBox(height: 12),
            _RailButton(
              icon: selected == kTabLabelHomePage
                  ? Icons.home
                  : Icons.home_outlined,
              label: translate('Home'),
              selected: selected == kTabLabelHomePage,
              onTap: () => controller.jumpToByKey(kTabLabelHomePage),
            ),
            if (!bind.isDisableSettings())
              _RailButton(
                icon: selected == kTabLabelSettingPage
                    ? Icons.settings
                    : Icons.settings_outlined,
                label: translate('Settings'),
                selected: selected == kTabLabelSettingPage,
                onTap: DesktopTabPage.onAddSetting,
              ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                translate('Ready'),
                style: TextStyle(
                  fontSize: 11,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected || filled
        ? scheme.onSecondaryContainer
        : scheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 72,
          child: Column(
            children: [
              Container(
                width: 56,
                height: filled ? 56 : 32,
                decoration: BoxDecoration(
                  color: filled
                      ? scheme.primaryContainer
                      : selected
                          ? scheme.secondaryContainer
                          : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: fg, size: 22),
              ),
              if (!filled) ...[
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: fg,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
