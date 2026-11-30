part of 'edit_profile_cubit.dart';

enum EditProfileStatus { idle, picking, saving, success, failure }

/// أنهي صورة بتتغير: صورة البروفايل ولا الكفر.
enum EditProfileImageSlot { avatar, cover }

class EditProfileState extends Equatable {
  final EditProfileStatus status;
  final EditProfileImageSlot? pickingSlot;
  final XFile? pickedImage;
  final XFile? pickedCover;
  final UserData? updatedUser;
  final String? errorMessage;

  const EditProfileState({
    this.status = EditProfileStatus.idle,
    this.pickingSlot,
    this.pickedImage,
    this.pickedCover,
    this.updatedUser,
    this.errorMessage,
  });

  bool get isBusy =>
      status == EditProfileStatus.picking || status == EditProfileStatus.saving;

  bool isPicking(EditProfileImageSlot slot) =>
      status == EditProfileStatus.picking && pickingSlot == slot;

  EditProfileState copyWith({
    EditProfileStatus? status,
    EditProfileImageSlot? pickingSlot,
    XFile? pickedImage,
    XFile? pickedCover,
    UserData? updatedUser,
    String? errorMessage,
    bool clearPickingSlot = false,
    bool clearError = false,
  }) {
    return EditProfileState(
      status: status ?? this.status,
      pickingSlot: clearPickingSlot ? null : (pickingSlot ?? this.pickingSlot),
      pickedImage: pickedImage ?? this.pickedImage,
      pickedCover: pickedCover ?? this.pickedCover,
      updatedUser: updatedUser ?? this.updatedUser,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    pickingSlot,
    pickedImage?.path,
    pickedCover?.path,
    updatedUser,
    errorMessage,
  ];
}
