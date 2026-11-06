import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/views/widgets/user_avatar.dart';
import 'package:social_media_app/features/auth/cubit/current_user_cubit/current_user_cubit.dart';

class CreatePostAuthorRow extends StatelessWidget {
  const CreatePostAuthorRow({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CurrentUserCubit, CurrentUserState>(
      builder: (context, state) {
        final user = switch (state) {
          CurrentUserLoaded(:final user) => user,
          _ => null,
        };

        return Row(
          children: [
            UserAvatar(imageUrl: user?.imageUrl),
            if (user != null) ...[
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  user.name,
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
