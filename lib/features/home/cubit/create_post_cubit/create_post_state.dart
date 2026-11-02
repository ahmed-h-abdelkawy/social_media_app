part of 'create_post_cubit.dart';

enum CreatePostStatus { idle, picking, submitting, success, failure }

class CreatePostState extends Equatable {
  final CreatePostStatus status;
  final XFile? image;
  final XFile? file;
  final String? errorMessage;

  const CreatePostState({
    this.status = CreatePostStatus.idle,
    this.image,
    this.file,
    this.errorMessage,
  });

  bool get isBusy =>
      status == CreatePostStatus.picking || status == CreatePostStatus.submitting;

  CreatePostState copyWith({
    CreatePostStatus? status,
    XFile? image,
    XFile? file,
    String? errorMessage,
    bool clearImage = false,
    bool clearFile = false,
    bool clearError = false,
  }) {
    return CreatePostState(
      status: status ?? this.status,
      image: clearImage ? null : (image ?? this.image),
      file: clearFile ? null : (file ?? this.file),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, image?.path, file?.path, errorMessage];
}
