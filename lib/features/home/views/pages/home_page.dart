import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/core/views/widgets/content_constrained.dart';
import 'package:social_media_app/features/home/views/widgets/home_page_header.dart';
import 'package:social_media_app/features/home/views/widgets/post_writing_card.dart';
import 'package:social_media_app/features/posts/cubit/posts_cubit/posts_cubit.dart';
import 'package:social_media_app/features/posts/views/widgets/posts/posts_section.dart';
import 'package:social_media_app/features/stories/cubit/stories_cubit/stories_cubit.dart';
import 'package:social_media_app/features/stories/views/widgets/stories_section.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final padding = EdgeInsets.symmetric(horizontal: context.pagePadding);

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => PostsCubit()..fetchPosts()),
        BlocProvider(create: (_) => StoriesCubit()..load()),
      ],
      child: SafeArea(
        bottom: false,
        child: ContentConstrained(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: padding,
                sliver: const SliverToBoxAdapter(child: HomePageHeader()),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverPadding(
                padding: padding,
                sliver: const SliverToBoxAdapter(child: PostWritingCard()),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              const SliverToBoxAdapter(child: StoriesSection()),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              const PostsSection(),
            ],
          ),
        ),
      ),
    );
  }
}
