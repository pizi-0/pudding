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
      sliverBuilder: (context, controller) => folderAsync.when(
        loading: () => [SliverLoader(id: widget.id)],
        error: (error, stackTrace) => [SliverError(error: error.toString())],
        data: (f) {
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
}
