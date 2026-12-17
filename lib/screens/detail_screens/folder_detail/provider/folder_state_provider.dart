import 'dart:async';

import 'package:dart_jellyfin/dart_jellyfin.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pudding/screens/detail_screens/folder_detail/model/folder_screen_state.dart';

import '../../../../services/di.dart';

class FolderStateNotifier extends AsyncNotifier<FolderScreenState> {
  final limit = 100;

  final client = services<JellyfinClient>();

  final String id;
  FolderStateNotifier({required this.id});

  @override
  FutureOr<FolderScreenState> build() {
    return getState();
  }

  Future<FolderScreenState> getState() async {
    state = AsyncLoading();
    state = await AsyncValue.guard(() async {
      final current = state.value ?? FolderScreenState();
      final folder = await getFolder();

      return current.copyWith(folder: folder);
    });

    state = AsyncLoading();
    state = await AsyncValue.guard(() async {
      final current = state.value!;
      final items = await getItems();

      return current.copyWith(items: items);
    });

    return state.value!;
  }

  Future<JellyfinItem?> getFolder() async {
    final res = await client.items.byId(itemId: id);

    return res;
  }

  Future<List<JellyfinItem>> getItems() async {
    state = await AsyncValue.guard(() async {
      final current = state.value!;

      final res = await client.items.list(
        parentId: id,
        limit: limit,
        recursive: false,
      );

      return current.copyWith(items: res.items);
    });

    return state.value?.items ?? [];
  }

  Future<void> getMore() async {
    if (state is AsyncLoading) return;

    state = AsyncLoading();

    state = await AsyncValue.guard(() async {
      final current = state.value!;

      final items = current.items;
      final res = await client.items.list(
        parentId: id,
        limit: limit,
        startIndex: current.items.length,
        recursive: false,
      );

      return current.copyWith(
        items: [...items, ...res.items],
      );
    });
  }
}

final folderStateProvider =
    AsyncNotifierProvider.family<
      FolderStateNotifier,
      FolderScreenState,
      String
    >(
      (id) => FolderStateNotifier(id: id),
    );
