import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/core/utils/validators.dart';
import 'package:social_media_app/core/views/widgets/content_constrained.dart';
import 'package:social_media_app/core/views/widgets/main_button.dart';
import 'package:social_media_app/features/auth/models/user_data.dart';
import 'package:social_media_app/features/profile/cubit/edit_profile_cubit/edit_profile_cubit.dart';
import 'package:social_media_app/features/profile/views/widgets/edit_profile_avatar.dart';
import 'package:social_media_app/features/profile/views/widgets/edit_profile_cover.dart';
import 'package:social_media_app/features/profile/views/widgets/profile_cover.dart';

class EditProfilePage extends StatelessWidget {
  final UserData user;

  const EditProfilePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EditProfileCubit(user: user),
      child: _EditProfileView(user: user),
    );
  }
}

class _EditProfileView extends StatefulWidget {
  final UserData user;

  const _EditProfileView({required this.user});

  @override
  State<_EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<_EditProfileView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _titleController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _titleController = TextEditingController(text: widget.user.title ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<EditProfileCubit>().save(
      rawName: _nameController.text,
      rawTitle: _titleController.text,
    );
  }

  void _onStateChanged(BuildContext context, EditProfileState state) {
    switch (state.status) {
      case EditProfileStatus.success:
        context.pop(state.updatedUser);
      case EditProfileStatus.failure:
        final message = state.errorMessage;
        if (message != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        }
      case EditProfileStatus.idle ||
          EditProfileStatus.picking ||
          EditProfileStatus.saving:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.select<EditProfileCubit, bool>(
      (cubit) => cubit.state.status == EditProfileStatus.saving,
    );
    final isBusy = context.select<EditProfileCubit, bool>(
      (cubit) => cubit.state.isBusy,
    );

    return BlocListener<EditProfileCubit, EditProfileState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStateChanged,
      child: PopScope(
        canPop: !isSaving,
        child: Scaffold(
          appBar: AppBar(title: const Text('Edit Profile')),
          body: SafeArea(
            child: ContentConstrained(
              maxWidth: Breakpoints.formMaxWidth,
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.symmetric(
                  horizontal: context.pagePadding,
                  vertical: 24,
                ),
                child: AutofillGroup(
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      children: [
                        _CoverAndAvatar(user: widget.user),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          autofillHints: const [AutofillHints.name],
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(
                              EditProfileCubit.maxNameLength,
                            ),
                          ],
                          decoration: const InputDecoration(labelText: 'Name'),
                          validator: (v) =>
                              Validators.notEmpty(v, 'Please enter your name'),
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _titleController,
                          textInputAction: TextInputAction.done,
                          textCapitalization: TextCapitalization.sentences,
                          onFieldSubmitted: (_) => _submit(),
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(
                              EditProfileCubit.maxTitleLength,
                            ),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Title',
                            hintText: 'e.g. Software Engineer',
                          ),
                        ),
                        const SizedBox(height: 40),
                        MainButton(
                          isLoading: isSaving,
                          onPressed: isBusy ? null : _submit,
                          child: const Text('Save Changes'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CoverAndAvatar extends StatelessWidget {
  const _CoverAndAvatar({required this.user});

  final UserData user;

  static const double _avatarFrame = 4;

  /// قطر الصورة 112 + إطار 4 من كل ناحية = 120، ونصها = 60.
  static const double _avatarOverlap = 60;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final coverHeight = constraints.maxWidth / ProfileCover.aspectRatio;

        return SizedBox(
          height: coverHeight + _avatarOverlap,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: EditProfileCover(currentCoverUrl: user.coverUrl),
              ),
              Positioned(
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).scaffoldBackgroundColor,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(_avatarFrame),
                    child: EditProfileAvatar(currentImageUrl: user.imageUrl),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
