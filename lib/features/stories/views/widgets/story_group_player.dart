import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:social_media_app/core/utils/time_ago.dart';
import 'package:social_media_app/core/views/widgets/user_avatar.dart';
import 'package:social_media_app/features/stories/cubit/stories_cubit/stories_cubit.dart';
import 'package:social_media_app/features/stories/models/story_group.dart';
import 'package:social_media_app/features/stories/models/story_model.dart';
import 'package:social_media_app/features/stories/views/widgets/story_progress_bars.dart';
import 'package:social_media_app/features/stories/views/widgets/story_viewers_sheet.dart';

class StoryGroupPlayer extends StatefulWidget {
  final StoryGroup group;
  final bool isActive;
  final bool hasPreviousGroup;
  final VoidCallback onNextGroup;
  final VoidCallback onPreviousGroup;
  final VoidCallback onClose;

  const StoryGroupPlayer({
    super.key,
    required this.group,
    required this.isActive,
    required this.hasPreviousGroup,
    required this.onNextGroup,
    required this.onPreviousGroup,
    required this.onClose,
  });

  @override
  State<StoryGroupPlayer> createState() => _StoryGroupPlayerState();
}

class _StoryGroupPlayerState extends State<StoryGroupPlayer>
    with SingleTickerProviderStateMixin {
  static const Duration _storyDuration = Duration(seconds: 5);

  late final AnimationController _progress;
  late int _index;

  bool _isReady = false;
  bool _hasFailed = false;
  bool _isHolding = false;
  bool _isSheetOpen = false;
  bool _readyCallbackScheduled = false;

  String get _currentStoryId => widget.group.stories[_index].id;

  @override
  void initState() {
    super.initState();
    _index = widget.group.firstUnseenIndex;
    _progress = AnimationController(
      vsync: this,
      duration: _storyDuration,
      animationBehavior: AnimationBehavior.preserve,
    )..addStatusListener(_onProgressStatus);

    if (widget.isActive) _scheduleBegin();
  }

  @override
  void didUpdateWidget(StoryGroupPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive == oldWidget.isActive) return;

    if (widget.isActive) {
      _scheduleBegin();
    } else {
      _progress.stop();
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _scheduleBegin() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.isActive) _beginStory();
    });
  }

  void _beginStory() {
    _progress
      ..stop()
      ..value = 0;

    setState(() {
      _isReady = false;
      _hasFailed = false;
      _readyCallbackScheduled = false;
    });

    context.read<StoriesCubit>().markViewed(_currentStoryId);
  }

  void _onImageShown(String storyId) {
    if (_isReady || _readyCallbackScheduled || storyId != _currentStoryId) {
      return;
    }
    _readyCallbackScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.isActive || storyId != _currentStoryId) return;

      debugPrint('story shown: $storyId');

      setState(() => _isReady = true);
      _resume();
    });
  }

  void _onImageFailed(String storyId) {
    if (_hasFailed || storyId != _currentStoryId) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || storyId != _currentStoryId) return;
      setState(() => _hasFailed = true);
    });
  }

  void _onProgressStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _goNext();
  }

  void _goNext() {
    if (_index < widget.group.stories.length - 1) {
      _index++;
      _beginStory();
    } else {
      widget.onNextGroup();
    }
  }

  void _goPrevious() {
    if (_index > 0) {
      _index--;
      _beginStory();
    } else if (widget.hasPreviousGroup) {
      widget.onPreviousGroup();
    } else {
      _beginStory(); // أول قصة في أول مجموعة: نبدأها من الأول.
    }
  }

  void _resume() {
    if (_isReady && widget.isActive && !_isHolding && !_isSheetOpen) {
      _progress.forward();
    }
  }

  void _setHolding(bool value) {
    if (_isHolding == value) return;
    setState(() => _isHolding = value);
    if (value) {
      _progress.stop();
    } else {
      _resume();
    }
  }

  void _onTapUp(TapUpDetails details, double width) {
    if (!widget.isActive) return;
    if (details.localPosition.dx < width / 3) {
      _goPrevious();
    } else {
      _goNext();
    }
  }

  Future<void> _openViewers(String storyId) async {
    _isSheetOpen = true;
    _progress.stop();

    await showStoryViewersSheet(context, storyId);

    _isSheetOpen = false;
    if (mounted) _resume();
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final story = group.stories[_index];
    final width = MediaQuery.sizeOf(context).width;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (details) => _onTapUp(details, width),
      onLongPressStart: (_) => _setHolding(true),
      onLongPressEnd: (_) => _setHolding(false),
      onLongPressCancel: () => _setHolding(false),
      onVerticalDragEnd: (details) {
        if ((details.primaryVelocity ?? 0) > 400) widget.onClose();
      },
      child: ColoredBox(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SizedBox.expand(
              child: Image(
                key: ValueKey(story.id),
                image: CachedNetworkImageProvider(story.imageUrl),
                fit: BoxFit.contain,
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  if (frame != null || wasSynchronouslyLoaded) {
                    _onImageShown(story.id);
                  }
                  return child;
                },
                errorBuilder: (context, error, stackTrace) {
                  _onImageFailed(story.id);
                  return const Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white70,
                      size: 48,
                    ),
                  );
                },
              ),
            ),
            if (!_isReady && !_hasFailed)
              const Center(child: CircularProgressIndicator.adaptive()),
            AnimatedOpacity(
              opacity: _isHolding ? 0 : 1,
              duration: const Duration(milliseconds: 150),
              child: SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                      child: StoryProgressBars(
                        count: group.stories.length,
                        currentIndex: _index,
                        progress: _progress,
                      ),
                    ),
                    _StoryHeader(
                      group: group,
                      story: story,
                      onClose: widget.onClose,
                    ),
                    const Spacer(),
                    if (group.isMine)
                      _SeenByButton(
                        count: story.viewsCount,
                        onTap: () => _openViewers(story.id),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoryHeader extends StatelessWidget {
  final StoryGroup group;
  final StoryModel story;
  final VoidCallback onClose;

  const _StoryHeader({
    required this.group,
    required this.story,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final baseStyle = Theme.of(context).textTheme.titleSmall
        ?.copyWith(color: Colors.white);
    final name = group.authorName.isEmpty ? 'Unknown' : group.authorName;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 4, 0),
      child: Row(
        children: [
          UserAvatar(imageUrl: group.authorImageUrl, radius: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: baseStyle,
                children: [
                  TextSpan(
                    text: name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: '  ${shortTimeAgo(story.createdAt)}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            tooltip: 'Close',
            color: Colors.white,
            icon: const Icon(Icons.close),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

class _SeenByButton extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _SeenByButton({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextButton.icon(
        onPressed: onTap,
        style: TextButton.styleFrom(foregroundColor: Colors.white),
        icon: const Icon(Icons.visibility_outlined),
        label: Text('Seen by ${NumberFormat.compact().format(count)}'),
      ),
    );
  }
}
