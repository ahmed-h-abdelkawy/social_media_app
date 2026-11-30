import 'package:equatable/equatable.dart';
import 'package:social_media_app/features/stories/models/story_model.dart';

class StoryGroup extends Equatable {
  final String authorId;
  final String authorName;
  final String? authorImageUrl;
  final List<StoryModel> stories;
  final bool isMine;

  const StoryGroup({
    required this.authorId,
    required this.authorName,
    required this.stories,
    required this.isMine,
    this.authorImageUrl,
  });

  String get authorFirstName {
    final trimmed = authorName.trim();
    return trimmed.isEmpty ? '' : trimmed.split(RegExp(r'\s+')).first;
  }

  bool get hasUnseen => !isMine && stories.any((story) => !story.isViewedByMe);

  int get firstUnseenIndex {
    final index = stories.indexWhere((story) => !story.isViewedByMe);
    return index == -1 ? 0 : index;
  }

  DateTime get latestAt => stories.last.createdAt;

  StoryGroup withStoryViewed(String storyId) {
    return StoryGroup(
      authorId: authorId,
      authorName: authorName,
      authorImageUrl: authorImageUrl,
      isMine: isMine,
      stories: [
        for (final story in stories)
          story.id == storyId ? story.copyWith(isViewedByMe: true) : story,
      ],
    );
  }

  static List<StoryGroup> fromStories(
    List<StoryModel> stories, {
    required String? myId,
  }) {
    final byAuthor = <String, List<StoryModel>>{};
    for (final story in stories) {
      byAuthor.putIfAbsent(story.authorId, () => []).add(story);
    }

    final groups = <StoryGroup>[];
    for (final entry in byAuthor.entries) {
      final sorted = [...entry.value]
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      final latest = sorted.last;

      groups.add(
        StoryGroup(
          authorId: entry.key,
          authorName: latest.authorName,
          authorImageUrl: latest.authorImageUrl,
          stories: sorted,
          isMine: entry.key == myId,
        ),
      );
    }

    groups.sort((a, b) {
      if (a.isMine != b.isMine) return a.isMine ? -1 : 1;
      if (a.hasUnseen != b.hasUnseen) return a.hasUnseen ? -1 : 1;
      return b.latestAt.compareTo(a.latestAt);
    });

    return groups;
  }

  @override
  List<Object?> get props => [authorId, authorName, authorImageUrl, stories, isMine];
}
