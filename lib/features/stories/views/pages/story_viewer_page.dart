import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/features/stories/cubit/stories_cubit/stories_cubit.dart';
import 'package:social_media_app/features/stories/models/story_group.dart';
import 'package:social_media_app/features/stories/views/widgets/story_group_player.dart';

Future<void> showStoryViewer(
  BuildContext context,
  List<StoryGroup> groups,
  int initialIndex,
) {
  final storiesCubit = context.read<StoriesCubit>();

  return Navigator.of(context, rootNavigator: true).push<void>(
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, _, _) => BlocProvider.value(
        value: storiesCubit,
        child: StoryViewerPage(groups: groups, initialIndex: initialIndex),
      ),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

class StoryViewerPage extends StatefulWidget {
  final List<StoryGroup> groups;
  final int initialIndex;

  const StoryViewerPage({
    super.key,
    required this.groups,
    required this.initialIndex,
  });

  @override
  State<StoryViewerPage> createState() => _StoryViewerPageState();
}

class _StoryViewerPageState extends State<StoryViewerPage> {
  static const Duration _pageDuration = Duration(milliseconds: 280);

  late final PageController _pageController;
  late int _pageIndex;

  @override
  void initState() {
    super.initState();
    _pageIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).pop();

  void _nextGroup() {
    if (_pageIndex >= widget.groups.length - 1) {
      _close();
      return;
    }
    _pageController.nextPage(duration: _pageDuration, curve: Curves.easeOut);
  }

  void _previousGroup() {
    if (_pageIndex <= 0) return;
    _pageController.previousPage(duration: _pageDuration, curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: PageView.builder(
          controller: _pageController,
          itemCount: widget.groups.length,
          onPageChanged: (index) => setState(() => _pageIndex = index),
          itemBuilder: (context, index) {
            final group = widget.groups[index];
            return StoryGroupPlayer(
              key: ValueKey(group.authorId),
              group: group,
              isActive: index == _pageIndex,
              hasPreviousGroup: index > 0,
              onNextGroup: _nextGroup,
              onPreviousGroup: _previousGroup,
              onClose: _close,
            );
          },
        ),
      ),
    );
  }
}
