import 'package:awesome_extensions/awesome_extensions.dart'
    show WidgetCommonExtension;
import 'package:dart_jellyfin/dart_jellyfin.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pudding/const/const.dart';
import 'package:pudding/models/settings/library/user_view_prefs.dart';
import 'package:pudding/providers/settings_provider.dart';
import 'package:pudding/screens/library/widget/sliver_library_item_grid.dart';
import 'package:pudding/widgets/focused_menu/menu_items.dart';
import 'package:pudding/widgets/media_card.dart';

import '../../utils/jellyfin_item_navigator.dart';

class SliverItemGrid extends ConsumerWidget {
  final List<JellyfinItem> items;
  final bool showBottom;
  final bool dimPlayed;
  final ViewType viewType;
  final bool shouldReplace;
  final bool isCollection;
  const new({
    super.key,
    this.items = const [],
    this.showBottom = false,
    this.dimPlayed = false,
    this.viewType = .poster,
    this.shouldReplace = true,
    this.isCollection = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(
      settingsProvider.select((s) => s.value!.libraryPrefs),
    );

    return SliverGrid.builder(
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithMediaCard(
        maxCrossAxisExtent: prefs.itemWidth(viewType).toDouble(),
        imageAspectRatio: viewType == .poster
            ? kPosterAspectRatio
            : kThumbAspectRatio,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return MediaCard(
          menuBuilder: (controller, policy) => MenuBuilder(
            controller: controller,
            item: item,
            isCollection: isCollection,
            policy: policy,
          ).getMenu(),
          item: item,
          onPressed: () {
            item.push(context, shouldReplace: shouldReplace);
          },
          dimPlayed: dimPlayed ? (item.userData?.played ?? false) : false,
          bottom: AspectRatio(aspectRatio: 16 / 4)
              .showIf(showBottom && viewType != .poster),
        );
      },
    );
  }
}
