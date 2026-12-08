import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pudding/screens/detail_screens/folder_detail/provider/folder_state_provider.dart';
import 'package:pudding/widgets/detail_scaffold.dart';
import 'package:pudding/widgets/detail_slivers/sliver_error.dart';
import 'package:pudding/widgets/detail_slivers/sliver_item_grid.dart';
import 'package:pudding/widgets/detail_slivers/sliver_loader.dart';
import 'package:pudding/widgets/detail_slivers/sliver_topbar.dart';

class FolderDetailScreen extends ConsumerStatefulWidget {
  final String id;
  const FolderDetailScreen({super.key, required this.id});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _FolderDetailScreenState();
}

class _FolderDetailScreenState extends ConsumerState<FolderDetailScreen> {
  bool all = false;
  bool manualRefresh = false;
  bool retried = false;

  @override
  Widget build(BuildContext context) {
    final folderAsync = ref.watch(folderStateProvider(widget.id));

    return DetailScaffold(
      headerSliver: SliverTopbar(
        children: [
          if (folderAsync.hasValue)
            Text(folderAsync.value!.folder?.name ?? 'Folder'),
        ],
      ),
      onscroll: (n) {
        _fetchMore(n);
        return true;
      },
      sliverBuilder: (context, controller) => folderAsync.when(
        skipLoadingOnReload: true,
        loading: () => [SliverLoader(id: widget.id)],
        error: (error, stackTrace) => [SliverError(error: error.toString())],
        data: (f) {
          print(f.folder?.childCount);
          final libs = f.items;
          all = libs.length == f.folder?.childCount;
          retried = false;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            manualRefresh = false;

            if (!all && controller.position.maxScrollExtent == 0) {
              ref.read(folderStateProvider(widget.id).notifier).getMore();
            }
          });

          return [
            SliverItemGrid(
              viewType: .thumb,
              items: f.items,
            ),
          ];
        },
      ),
    );
  }

  void _fetchMore(ScrollUpdateNotification noti) {
    final max = noti.metrics.maxScrollExtent;
    final current = noti.metrics.pixels;

    if (!all) {
      if ((current / max > 0.6) || max == 0) {
        ref.read(folderStateProvider(widget.id).notifier).getMore();
      }
    }
  }
}
