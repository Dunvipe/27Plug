// ignore_for_file: use_build_context_synchronously
import 'dart:io';
import 'dart:ui';

import 'package:challenge/utilities/main_utilities/colors.dart';
import 'package:challenge/widgets/custom_widgets/text_with_tap.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_compress/video_compress.dart';

import '../../../configurations/global_config.dart';
import '../../../configurations/global_setup.dart';
import '../../../models/ChallengeModel.dart';
import '../../../models/UserModel.dart';
import '../../../models/VideoModel.dart';
import '../../../utilities/helper_classes/actions_helper.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../utilities/helper_classes/notifications_helper.dart';
import '../../../utilities/main_utilities/size.dart';
import '../../../widgets/components_widgets/custom_text.dart';
import '../../../widgets/components_widgets/form_date_input_widget.dart';
import '../../../widgets/components_widgets/form_input_widget.dart';
import '../../../widgets/components_widgets/option_selection_widget.dart';
import '../../../widgets/components_widgets/primary_gradient_button_widget.dart';
import '../../../widgets/components_widgets/text_form_input_widget.dart';
import '../../../widgets/custom_widgets/container_with_corner.dart';

class CreateNormalChallengePage extends StatefulWidget {
  static const String route = "/Challenge/normal";

  final UserModel? currentUser;
  final bool? isReply;
  final ChallengeModel? challenge;

  const CreateNormalChallengePage({
    super.key,
    this.currentUser,
    this.isReply,
    this.challenge,
  });

  @override
  State<CreateNormalChallengePage> createState() =>
      _CreateNormalChallengePageState();
}

class _CreateNormalChallengePageState extends State<CreateNormalChallengePage> {
  TextEditingController hashtagController = TextEditingController();
  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController categoryController = TextEditingController();
  TextEditingController rewardDescriptionController = TextEditingController();
  TextEditingController deadlineController = TextEditingController();

  final ImagePicker picker = ImagePicker();
  XFile? video;
  File? thumbnailFile;

  bool hasReward = false;
  bool videoUploaded = false;

  List<String> rewardOptions = ["yes".tr(), "no".tr()];
  String selectedOption = "";

  bool isFormValid = false;

  ParseFileBase? videoParseFile;
  ParseFileBase? thumbnailParseFile;

  bool isReply = false;
  bool isPlugChallenge = false;

  selectOption(String option) {
    setState(() {
      hasReward = option == "yes".tr() ? true : false;
    });

    selectedOption = option;
  }

  checkFormValidation() {
    if (hashtagController.text.trim().isNotEmpty &&
        titleController.text.trim().isNotEmpty &&
        descriptionController.text.trim().isNotEmpty &&
        categoryController.text.trim().isNotEmpty &&
        videoUploaded) {
      setState(() {
        isFormValid = true;
      });
    } else {
      setState(() {
        isFormValid = false;
      });
    }
  }

  checkReply() {
    if (widget.isReply != null && widget.isReply == true) {
      isReply = true;

      setState(() {
        hashtagController.text = widget.challenge!.getHashtag ?? "";
        categoryController.text = widget.challenge!.getCategories ?? "";
        descriptionController.text = widget.challenge!.getDescription ?? "";
        titleController.text = widget.challenge!.getTitle ?? "";
      });
    }
  }

  @override
  void initState() {
    checkReply();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => MainHelper.removeFocusOnTextField(context),
      child: Scaffold(
        backgroundColor: kTransparentColor,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: kTransparentColor,
          title: CustomText(
            isReply ? "challenges.reply".tr() : "challenges.create".tr(),
            color: kContentColorDarkTheme,
          ),
          leading: const BackButton(
            color: kContentColorDarkTheme,
          ),
        ),
        body: Stack(
          children: [
            ContainerCorner(
              imageDecoration: "assets/images/app_bg.png",
              width: screenSize.width,
              height: screenSize.height,
              borderWidth: 0,
            ),
            ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                child: ContainerCorner(
                  width: screenSize.width,
                  height: screenSize.height,
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 5.0),
                  child: Column(
                    children: [
                      FormInput(
                        hintText: "new_challenge.hashtag_".tr(),
                        inputController: hashtagController,
                        inputType: TextInputType.text,
                        labelText: "new_challenge.hashtag_".tr(),
                        readyOnly: isReply,
                        controlLabel: false,
                        paddingRight: 35,
                        borderColor: kContentColorDarkTheme,
                        onChanged: (value) => checkFormValidation(),
                      ),
                      FormInput(
                        hintText: "new_challenge.title_".tr(),
                        inputController: titleController,
                        inputType: TextInputType.text,
                        readyOnly: isReply,
                        labelText: "new_challenge.title_".tr(),
                        controlLabel: false,
                        paddingRight: 35,
                        borderColor: kContentColorDarkTheme,
                        onChanged: (value) => checkFormValidation(),
                      ),
                      TextFormInput(
                        hintText: "new_challenge.description_".tr(),
                        inputController: descriptionController,
                        inputType: TextInputType.text,
                        readyOnly: isReply,
                        labelText: "new_challenge.description_".tr(),
                        controlLabel: false,
                        paddingRight: 35,
                        borderColor: kContentColorDarkTheme,
                        onChanged: (value) => checkFormValidation(),
                      ),
                      FormInput(
                        hintText: "new_challenge.category_".tr(),
                        inputController: categoryController,
                        inputType: TextInputType.text,
                        labelText: "new_challenge.category_".tr(),
                        readyOnly: isReply,
                        controlLabel: false,
                        paddingRight: 35,
                        borderColor: kContentColorDarkTheme,
                        onChanged: (value) => checkFormValidation(),
                      ),
                      if (widget.isReply != true) _chooseOption(),
                      Visibility(
                        visible: hasReward,
                        child: TextFormInput(
                          hintText: "new_challenge.reward_".tr(),
                          inputController: rewardDescriptionController,
                          inputType: TextInputType.text,
                          labelText: "new_challenge.reward_".tr(),
                          controlLabel: false,
                          paddingRight: 35,
                          borderColor: kContentColorDarkTheme,
                        ),
                      ),
                      if (widget.isReply != true)
                        FormDateInput(
                          hintText: "new_challenge.deadline_".tr(),
                          inputController: deadlineController,
                          inputType: TextInputType.datetime,
                          labelText: "new_challenge.deadline_".tr(),
                          controlLabel: false,
                          borderColor: kContentColorDarkTheme,
                          onChanged: (value) => checkFormValidation(),
                        ),
                      _uploadVideoField(),
                      PrimaryGradientButton(
                        context: context,
                        buttonText: !isReply
                            ? "challenges.create".tr()
                            : "challenges.reply".tr(),
                        marginVertical: 20,
                        padding: const EdgeInsets.all(30),
                        backgroundColor:
                            isFormValid ? kPrimaryColor : kColorsBlueGrey200,
                        textColor: isFormValid ? kColorsGrey200 : kPrimaryColor,
                        height: screenSize.height * .055,
                        onPressed: () {
                          if (isFormValid) {
                            _createChallenge();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chooseOption() {
    return Padding(
      padding: EdgeInsets.only(top: screenSize.width * 0.02),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextWithTap(
            "new_challenge.has_reward_".tr(),
            color: kContentColorDarkTheme,
            maxLines: 2,
            marginBottom: screenSize.width * 0.02,
          ),
          Row(
            children: List.generate(
              rewardOptions.length,
              (index) => Column(
                children: [
                  OptionSelection(
                    context: context,
                    isSelected: rewardOptions[index] == selectedOption,
                    text: rewardOptions[index],
                    textHorizontalMargin: 20,
                    textVerticalMargin: 6,
                    borderRadius: 10,
                    onTap: () => selectOption(rewardOptions[index]),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _uploadVideoField() {
    return ContainerCorner(
      borderRadius: 10,
      borderColor: kContentColorDarkTheme,
      height: 50,
      marginTop: screenSize.width * 0.04,
      width: screenSize.width,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: TextWithTap(
              videoUploaded ? video!.name : "video.no_video_selected".tr(),
              color: videoUploaded
                  ? kContentColorDarkTheme
                  : kContentColorDarkTheme.withOpacity(0.7),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              marginLeft: 10,
              marginRight: 10,
              fontSize: screenSize.height * 0.016,
            ),
          ),
          ContainerCorner(
            color: kPrimaryColor,
            borderRadius: 5,
            marginRight: 10,
            onTap: () => checkPermission(false),
            child: TextWithTap(
              "video.upload_video".tr(),
              color: kContentColorDarkTheme,
              marginRight: 10,
              marginLeft: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ====================== Upload video methods =========================

  checkPermission(bool record) async {
    MainHelper.removeFocusOnTextField(context);

    if (MainHelper.isMobile()) {
      if (record) {
        if (await Permission.camera.isGranted) {
          //Choose video
          getVideo(record);
        } else if (await Permission.camera.isDenied) {
          MainHelper.showDialogPermission(
              context: context,
              title: "permissions.video_access".tr(),
              confirmButtonText: "permissions.okay_".tr().toUpperCase(),
              message: "permissions.video_access_explain"
                  .tr(namedArgs: {"app_name": Setup.appName}),
              onPressed: () async {
                MainHelper.hideLoadingDialog(context);

                // You can request multiple permissions at once.
                Map<Permission, PermissionStatus> statuses =
                    await [Permission.camera].request();

                if (statuses[Permission.camera]!.isGranted) {
                  //Choose video
                  getVideo(record);
                } else {
                  MainHelper.showAppNotificationAdvanced(
                      title: "permissions.video_access_denied".tr(),
                      message: "permissions.video_access_denied_explain"
                          .tr(namedArgs: {"app_name": Setup.appName}),
                      context: context,
                      isError: true);
                }
              });
        } else if (await Permission.camera.isPermanentlyDenied) {
          openAppSettings();
        }
      } else {
        if (await Permission.storage.isGranted ||
            await Permission.videos.isGranted) {
          getVideo(record);
        } else if (await Permission.storage.isDenied &&
            await Permission.videos.isDenied) {
          MainHelper.showDialogPermission(
              context: context,
              title: "permissions.gallery_access".tr(),
              confirmButtonText: "permissions.okay_".tr().toUpperCase(),
              message: "permissions.gallery_access_explain"
                  .tr(namedArgs: {"app_name": Setup.appName}),
              onPressed: () async {
                MainHelper.hideLoadingDialog(context);

                // You can request multiple permissions at once.
                Map<Permission, PermissionStatus> statuses =
                    await [Permission.storage, Permission.videos].request();

                if (statuses[Permission.storage]!.isGranted ||
                    statuses[Permission.videos]!.isGranted) {
                  getVideo(record);
                } else {
                  MainHelper.showAppNotificationAdvanced(
                      title: "permissions.gallery_access_denied".tr(),
                      message: "permissions.gallery_access_denied_explain"
                          .tr(namedArgs: {"app_name": Setup.appName}),
                      context: context,
                      isError: true);
                }
              });
        } else if (await Permission.storage.isPermanentlyDenied) {
          openAppSettings();
        }
      }
    } else {
      getVideo(record);
    }
  }

  getVideo(bool record) async {
    if (record) {
      video = await picker.pickVideo(
          source: ImageSource.camera,
          maxDuration: const Duration(seconds: Config.videoMaxDuration));
    } else {
      video = await picker.pickVideo(
          source: ImageSource.gallery,
          maxDuration: const Duration(seconds: Config.videoMaxDuration));
    }

    if (video != null) {
      thumbnailFile = await VideoCompress.getFileThumbnail(video!.path);
      compressVideo(video!);
    } else {
      MainHelper.showAppNotificationAdvanced(
        context: context,
        title: "video.cancelled_by_user".tr(),
        message: "video.video_not_selected".tr(),
      );
    }
  }

  void compressVideo(XFile video) {
    MainHelper.showLoadingDialogWithText(context,
        description: "video.optimizing_video".tr(), useLogo: false);

    Future.delayed(const Duration(seconds: 1), () async {
      var result = await MainHelper.compressVideo(video);

      if (result != null) {
        MainHelper.hideLoadingDialog(context);
        MainHelper.showLoadingDialogWithText(context,
            description: "video.optimizing_video_uploading".tr());
        MainHelper.hideLoadingDialog(context);

        setState(() {
          videoUploaded = true;
        });

        checkFormValidation();
      } else {
        MainHelper.hideLoadingDialog(context);

        MainHelper.showAppNotificationAdvanced(
          context: context,
          title: "video.cancelled_by_user".tr(),
          message: "video.video_not_compression_error".tr(),
        );
      }
    });
  }

  // =================== Create challenge methods ========================

  _createChallenge() {
    MainHelper.showLoadingDialog(context);

    ChallengeModel newChallenge = ChallengeModel();

    newChallenge.setAuthor = widget.currentUser!;
    newChallenge.setAuthorId = widget.currentUser!.objectId!;

    newChallenge.setIsPlugChallenge = false;
    newChallenge.setNewChallengeType = true;

    newChallenge.setHashtag = hashtagController.text.trim();
    newChallenge.setTitle = titleController.text.trim();
    newChallenge.setDescription = descriptionController.text.trim();

    newChallenge.setCategories = categoryController.text.trim();
    newChallenge.setRewardEnabled = hasReward;
    newChallenge.setReward = rewardDescriptionController.text.trim();
    newChallenge.setStatus = ChallengeModel.inReviewChallenge;

    if (isReply) {
      newChallenge.setIsReply = true;
      newChallenge.setOriginalChallengeId = widget.challenge!.objectId ?? "";
    } else {
      newChallenge.setIsReply = false;
    }

    if (deadlineController.text.trim().isNotEmpty) {
      newChallenge.setDeadlineEnabled = true;
      DateFormat format = DateFormat("dd-MM-yyyy");
      DateTime dateTime =
          format.parse(deadlineController.text.trim().replaceAll("/", "-"));

      newChallenge.setDeadline = dateTime;
    }

    _uploadVideoAndThumb(newChallenge);
  }

  _uploadVideoAndThumb(ChallengeModel challenge) async {
    setState(() {
      if (video!.path.isNotEmpty) {
        videoParseFile = ParseFile(File(video!.path), name: "video.mp4");
      }

      if (thumbnailFile!.path.isNotEmpty) {
        thumbnailParseFile = ParseFile(thumbnailFile, name: "thumbnail.png");
      }
    });

    ParseResponse parseResponse = await videoParseFile!.save();
    ParseResponse parseTResponse = await thumbnailParseFile!.save();

    if (parseResponse.success && parseTResponse.success) {
      if (parseResponse.results!.isNotEmpty &&
          parseTResponse.results!.isNotEmpty) {
        _saveNewVideo(challenge);
      }
    } else {
      MainHelper.hideLoadingDialog(context);

      MainHelper.showDialogLivEend(
        context: context,
        title: 'video.video'.tr(),
        confirmButtonText: 'ok'.tr(),
        message: 'video.upload_failed'.tr(),
        onPressed: () {
          MainHelper.hideLoadingDialog(context);
          MainHelper.goBackToPreviousPage(context);
        },
      );
    }
  }

  _saveNewVideo(ChallengeModel challenge) async {
    VideoModel newVideo = VideoModel();

    newVideo.setAuthor = widget.currentUser!;
    newVideo.setAuthorId = widget.currentUser!.objectId!;

    newVideo.setVideo = videoParseFile!;
    newVideo.setUrl = videoParseFile!.url!;

    // newVideo.setDuration = _controller.value.duration.toString().substring(2, 7);
    newVideo.setCurrentState = VideoModel.videoCurrentStatePublished;
    newVideo.setThumbnail = thumbnailParseFile!;

    newVideo.setDescription = descriptionController.text.trim();

    // ParseResponse response = await newVideo.save();

    newVideo.save().then((result) => saveChallenge(newVideo, challenge),
        onError: (result) => saveChallenge(newVideo, challenge));

    /*if(response.success){
      print("================= Video saved successfully ====================");

      saveChallenge(newVideo, challenge);
    }*/
  }

  saveChallenge(VideoModel video, ChallengeModel challenge) async {
    challenge.setChallengeVideo = video;
    challenge.setChallengeVideoId = video.objectId!;

    // await challenge.save();
    challenge.save();

    if (isReply == true) {
      updateOriginalChallenge();
    } else {
      goBackHome();
    }
  }

  updateOriginalChallenge() async {
    widget.challenge!.setReplies = widget.challenge!.getReplies != null
        ? 1 + widget.challenge!.getReplies!
        : 1;
    widget.challenge!.setParticipants = widget.currentUser!.objectId!;
    // await widget.challenge!.save();

    widget.challenge!.save().then(
          (result) => _notifyUser()(),
          onError: (result) => _notifyUser()(),
        );
  }

  _notifyUser() {
    ActionsHelper.createOrDeleteNotification(
      widget.challenge!.getAuthor!,
      widget.currentUser!,
      NotificationsHelper.typeNewParticipant,
      description: "push_notifications.new_participant_message"
          .tr(namedArgs: {"name": widget.currentUser!.getFullName!}),
      challenge: widget.challenge,
    );

    goBackHome();
  }

  goBackHome() {
    MainHelper.hideLoadingDialog(context);
    MainHelper.showDialogLivEend(
      context: context,
      title: 'new_challenge.challenge_title_'.tr(),
      confirmButtonText: 'ok'.tr(),
      message: 'new_challenge.challenge_message_'.tr(),
      dismiss: false,
      onPressed: () {
        MainHelper.goBackToPreviousPage(context);
        MainHelper.goBackToPreviousPage(context);
      },
    );
  }
}
