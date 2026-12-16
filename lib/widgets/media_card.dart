import 'package:animate_do/animate_do.dart';
import 'package:awesome_extensions/awesome_extensions.dart' show StyledText;
import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:dart_jellyfin/dart_jellyfin.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:forui_phosphor/forui_phosphor.dart';
import 'package:intl/intl.dart';
import 'package:pudding/const/const.dart';
import 'package:pudding/models/jelly_user_policy.dart';
import 'package:pudding/providers/userdata_registry_provider.dart';
import 'package:pudding/utils/jellyfin_item_extensions.dart';
import 'package:pudding/widgets/focused_menu/focused_menu.dart';
import 'package:pudding/widgets/star_rating_container.dart';

class MediaCard extends StatefulWidget {
  final JellyfinItem item;
  final String imageType;
  final bool dimPlayed;
  final Function()? onPressed;
  final bool selected;
  final bool isNext;
  final Widget? bottom;
  final bool showSeriesName;
  final bool disableFocusedMenu;
  final List<FItemGroup> Function(
    FPopoverController controller,
    UserPolicy policy,
  )?
  menuBuilder;
  const MediaCard({
    super.key,
    required this.item,
    this.menuBuilder,
    this.imageType = JellyfinImagesApi.typePrimary,
    this.dimPlayed = false,
    this.onPressed,
    this.selected = false,
    this.isNext = false,
    this.showSeriesName = false,
    this.bottom,
    this.disableFocusedMenu = false,
  });

  @override
  State<MediaCard> createState() => _MediaCardState();
}

class _MediaCardState extends State<MediaCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController = AnimationController(
    vsync: this,
    duration: kDefaultAnimationDuration,
  );

  late final Animation<double> _alignment = Tween<double>(begin: 1, end: -1)
      .animate(
        _animationController,
      );

  late final Animation<double> _scale = Tween<double>(
    begin: 1,
    end: 1.02,
  ).animate(_animationController);

  bool hover = false;

  @override
  void dispose() {
    _animationController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final imageType = widget.imageType;
    final theme = FTheme.of(context);
    final style = theme.style;

    return RepaintBoundary(
      child: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: FocusedMenu(
                  menuBuilder: widget.menuBuilder,
                  builder: (shown, controller, child) {
                    return LayoutBuilder(
                      builder: (context, size) {
                        final height = size.maxHeight;

                        return ClipRRect(
                          borderRadius: style.borderRadius.md,
                          child: AnimatedBuilder(
                            animation: Listenable.merge([_alignment, _scale]),
                            builder: (context, child) {
                              return ShaderMask(
                                shaderCallback: (rect) => LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    Colors.white,
                                  ],
                                  begin: Alignment(0, _alignment.value),
                                  end: .bottomCenter,
                                ).createShader(rect),
                                blendMode: .dstOut,
                                child: FButton.raw(
                                  onHoverChange: (value) {
                                    if (value) {
                                      _animationController.forward();
                                    } else {
                                      _animationController.reverse();
                                    }
                                  },
                                  onFocusChange: (value) =>
                                      setState(() => hover = value),
                                  onSecondaryPress: widget.disableFocusedMenu
                                      ? null
                                      : controller.toggle,
                                  onLongPress: widget.disableFocusedMenu
                                      ? null
                                      : controller.toggle,
                                  variant: .outline,
                                  onPress: widget.onPressed,
                                  style: .delta(
                                    decoration: .delta([
                                      .all(
                                        .boxDelta(
                                          border: .all(
                                            color: widget.selected
                                                ? theme.colors.primary
                                                : theme.colors.border,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ]),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(2.0),
                                    child: ClipRRect(
                                      borderRadius: style.borderRadius.sm,
                                      child: Stack(
                                        fit: .expand,
                                        children: [
                                          Positioned(
                                            left: -1,
                                            top: -1,
                                            right: -1,
                                            bottom: -1,
                                            child: AnimatedOpacity(
                                              duration:
                                                  kDefaultAnimationDuration,
                                              opacity: widget.dimPlayed
                                                  ? 0.4
                                                  : 1,
                                              child: Transform.scale(
                                                scale: _scale.value,
                                                child: MediaImage(
                                                  fit: item.isPlaceholder
                                                      ? .contain
                                                      : .cover,
                                                  cacheKey: item.isPlaceholder
                                                      ? item.logoTag
                                                      : item.getImageTag(
                                                          type: imageType,
                                                        ),
                                                  imageUrl: item.isPlaceholder
                                                      ? item.getLogo()
                                                      : item.getImage(
                                                          type: imageType,
                                                        ),
                                                  maxHeight: height.ceil(),
                                                  errorWidget: Center(
                                                    child: Icon(
                                                      FPhosphorBoldIcons
                                                          .imageBroken,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Align(
                                            alignment: .bottomStart,
                                            child: Padding(
                                              padding: const EdgeInsets.all(
                                                8.0,
                                              ),
                                              child:
                                                  ProgressIndicator(
                                                    item: item,
                                                  ).fadeOut(
                                                    animate: shown,
                                                    duration:
                                                        kDefaultAnimationDuration,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              SizedBox(height: 50),
            ],
          ),

          Positioned.fill(
            bottom: -1,
            top: -1,
            left: -1,
            right: -1,
            child: AnimatedBuilder(
              animation: _alignment,
              builder: (context, child) => InfoLayer(
                item: item,
                hover: _animationController.isForwardOrCompleted,
                isNext: widget.isNext,
                showSeriesName: widget.showSeriesName,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InfoLayer extends StatelessWidget {
  final JellyfinItem item;
  final bool isNext;
  final bool hover;
  final bool showSeriesName;
  const InfoLayer({
    super.key,
    required this.item,
    this.hover = false,
    this.isNext = false,
    this.showSeriesName = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final placeholder = item.isPlaceholder;
    final missing = item.isMissing;
    final upcoming = item.isUpcoming;

    return Stack(
      children: [
        // Positioned(
        //   top: -1,
        //   bottom: -1,
        //   right: -1,
        //   left: -1,
        //   child: IgnorePointer(
        //     child: AnimatedContainer(
        //       duration: kDefaultAnimationDuration,
        //       decoration: BoxDecoration(
        //         gradient: LinearGradient(
        //           colors: [
        //             Colors.transparent,
        //             theme.colors.background,
        //           ],
        //           begin: hover ? .topCenter : .bottomCenter,
        //           end: .bottomCenter,
        //         ),
        //       ),
        //     ),
        //   ),
        // ),
        Column(
          spacing: 4,
          crossAxisAlignment: .start,
          mainAxisSize: .min,
          children: [
            Padding(
              padding: const EdgeInsets.all(9.0),
              child: Row(
                children: [
                  if (missing)
                    FBadge(variant: .destructive, child: Text('Missing')),
                  if (upcoming)
                    FBadge(variant: .secondary, child: Text('Upcoming')),
                  Spacer(),
                  Align(
                    alignment: .centerRight,
                    child: FavoriteIndicator(item: item),
                  ),
                ],
              ),
            ),
            Spacer(),
            Padding(
              padding: const EdgeInsets.all(9.0),
              child: Column(
                spacing: 4,
                children: [
                  IgnorePointer(
                    child: Row(
                      spacing: 4,
                      crossAxisAlignment: .end,
                      children: [
                        Expanded(
                          child: AnimatedSize(
                            duration: kDefaultAnimationDuration,
                            alignment: .topCenter,
                            child: Column(
                              crossAxisAlignment: .start,
                              children: [
                                Text(
                                  item.getTitle(),
                                  maxLines: hover ? 5 : 1,
                                  overflow: .ellipsis,
                                ).bold(),
                              ],
                            ),
                          ),
                        ),
                        if (!placeholder)
                          PlayedIndicator(item: item, isNext: isNext),
                      ],
                    ),
                  ),
                  DefaultTextStyle(
                    style: theme.typography.body.xs.copyWith(
                      color: theme.colors.foreground.withAlpha(
                        200,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        if (showSeriesName)
                          Flexible(
                            child: Text(
                              item.seriesName ?? '',
                              overflow: .ellipsis,
                            ),
                          )
                        else
                          Text(_getYear(context) ?? ''),
                        if (item.getCommunityRating() != null)
                          StarRatingContainer(
                            rating: item.getCommunityRating()!.toStringAsFixed(
                              2,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  String? _getYear(BuildContext context) {
    if (item.isSeries) {
      return item.getSeriesRunYears();
    }

    if (item.isMovie || item.isSeason || item.isVideo) {
      return item.productionYear?.toString();
    }

    if (item.isEpisode) {
      final locale = Localizations.localeOf(context).toLanguageTag();
      final fmt = DateFormat.yMMMEd(locale);
      final date = item.premiereDate;

      if (date != null) {
        return fmt.format(date.toLocal());
      }
    }

    return null;
  }
}

class FavoriteIndicator extends ConsumerWidget {
  final JellyfinItem item;
  const FavoriteIndicator({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final override = ref.watch(
      userDataRegistryProvider.select((d) => d[item.id]),
    );

    final isFavorite = override?.isFavorite ?? item.isFavorite;

    return AnimatedSwitcher(
      duration: kDefaultAnimationDuration,
      child: isFavorite
          ? Icon(
              FPhosphorFillIcons.heart,
              color: Colors.pink,
              shadows: [
                BoxShadow(
                  color: Colors.black,
                  blurRadius: 10,
                  spreadRadius: 5,
                ),
              ],
            )
          : SizedBox.shrink(),
    );
  }
}

class PlayedIndicator extends ConsumerWidget {
  final JellyfinItem item;
  final bool isNext;
  const PlayedIndicator({super.key, required this.item, this.isNext = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;

    final override = ref.watch(
      userDataRegistryProvider.select((d) => d[item.id]),
    );

    final isPlayed = override?.played ?? item.isPlayed;

    if (isPlayed) {
      return Icon(FPhosphorBoldIcons.checks, color: Colors.green);
    }

    if (item.isSeries || item.isSeason || item.isBoxsets) {
      return Row(
        spacing: 4,
        children: [
          Icon(
            isNext ? FPhosphorFillIcons.play : FPhosphorBoldIcons.eye,
            color: isNext ? theme.colors.primary : null,
            size: theme.typography.body.sm.fontSize,
          ),
          Text('${item.getUnplayed()}'),
        ],
      );
    } else if (item.isMovie || item.isEpisode || item.isVideo) {
      return Row(
        spacing: 4,
        children: [
          Icon(
            isNext ? FPhosphorFillIcons.play : FPhosphorBoldIcons.clock,
            size: theme.typography.body.sm.fontSize,
            color: isNext ? theme.colors.primary : null,
          ),
          Text(
            item.isResumable ? item.getRemaining() : '${item.getRuntime()}',
            style: theme.typography.body.xs.copyWith(
              color: theme.colors.foreground.withAlpha(
                200,
              ),
            ),
          ),
        ],
      );
    } else {
      return SizedBox();
    }
  }
}

class ProgressIndicator extends ConsumerWidget {
  final JellyfinItem item;
  const ProgressIndicator({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final override = ref.watch(
      userDataRegistryProvider.select((d) => d[item.id]),
    );

    final ticks =
        override?.playbackPositionTicks ??
        item.userData?.playbackPositionTicks ??
        0;

    final progress = ticks / (item.runTimeTicks ?? 0);

    return AnimatedSwitcher(
      duration: kDefaultAnimationDuration,
      child: item.isResumable
          ? FDeterminateProgress(value: progress)
          : SizedBox.shrink(),
    );
  }
}

class MediaImage extends StatefulWidget {
  final String imageUrl;
  final String? cacheKey;
  final BoxFit fit;
  final int? maxWidth;
  final int? maxHeight;
  final Duration fadeInDuration;
  final Widget? placeholder;
  final Widget? errorWidget;

  // Tracks images that have already faded in this session
  static final Set<String> _loadedKeys = {};

  const MediaImage({
    super.key,
    required this.imageUrl,
    this.cacheKey,
    this.fit = BoxFit.cover,
    this.maxWidth,
    this.maxHeight,
    this.fadeInDuration = const Duration(milliseconds: 300),
    this.placeholder,
    this.errorWidget,
  });

  @override
  State<MediaImage> createState() => _MediaImageState();
}

class _MediaImageState extends State<MediaImage> {
  String get _effectiveKey => widget.cacheKey ?? widget.imageUrl;

  @override
  Widget build(BuildContext context) {
    final alreadySeen = MediaImage._loadedKeys.contains(_effectiveKey);

    return Image(
      image: CachedNetworkImageProvider(
        widget.imageUrl,
        cacheKey: widget.cacheKey,
        maxWidth: widget.maxWidth,
        maxHeight: widget.maxHeight,
      ),
      fit: widget.fit,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        // Skip fade-in completely if we've already shown this image once
        if (alreadySeen || wasSynchronouslyLoaded) {
          return child;
        }

        final isLoaded = frame != null;
        if (isLoaded) {
          MediaImage._loadedKeys.add(_effectiveKey);
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            if (widget.placeholder != null && !isLoaded) widget.placeholder!,
            AnimatedOpacity(
              opacity: isLoaded ? 1.0 : 0.0,
              duration: widget.fadeInDuration,
              curve: Curves.easeOut,
              child: child,
            ),
          ],
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return widget.errorWidget ?? const SizedBox.shrink();
      },
    );
  }
}
