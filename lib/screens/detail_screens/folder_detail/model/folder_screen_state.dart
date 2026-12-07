// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:dart_jellyfin/dart_jellyfin.dart';

class FolderScreenState {
  final JellyfinItem? folder;
  final List<JellyfinItem> items;

  new({this.folder, this.items = const []});

  FolderScreenState copyWith({
    JellyfinItem? folder,
    List<JellyfinItem>? items,
  }) {
    return FolderScreenState(
      folder: folder ?? this.folder,
      items: items ?? this.items,
    );
  }
}
