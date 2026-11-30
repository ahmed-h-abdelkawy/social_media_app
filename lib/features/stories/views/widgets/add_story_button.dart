import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_app/core/router/app_routes.dart';
import 'package:social_media_app/features/stories/cubit/stories_cubit/stories_cubit.dart';

Future<void> openCreateStory(BuildContext context) async {
  final published = await context.pushNamed<bool>(AppRoutes.createStoryName);
  if (published == true && context.mounted) {
    context.read<StoriesCubit>().refresh();
  }
}

class AddStoryButton extends StatelessWidget {
  const AddStoryButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Add to your story',
      iconSize: 30,
      icon: const Icon(Icons.add_circle_outline),
      onPressed: () => openCreateStory(context),
    );
  }
}
