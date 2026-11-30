part of 'create_story_cubit.dart';

enum CreateStoryStatus { idle, picking, publishing, success, failure }

class CreateStoryState extends Equatable {
  final CreateStoryStatus status;
  final XFile? image;
  final String? errorMessage;

  const CreateStoryState({
    this.status = CreateStoryStatus.idle,
    this.image,
    this.errorMessage,
  });

  bool get isBusy =>
      status == CreateStoryStatus.picking || status == CreateStoryStatus.publishing;

  CreateStoryState copyWith({
    CreateStoryStatus? status,
    XFile? image,
    String? errorMessage,
    bool clearImage = false,
    bool clearError = false,
  }) {
    return CreateStoryState(
      status: status ?? this.status,
      image: clearImage ? null : (image ?? this.image),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, image?.path, errorMessage];
}
