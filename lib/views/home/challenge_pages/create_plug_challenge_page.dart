import 'dart:io';
import 'dart:ui';

import 'package:challenge/utilities/main_utilities/colors.dart';
import 'package:challenge/widgets/custom_widgets/container_with_corner.dart';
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
import '../../../models/PlugChallengeModel.dart';
import '../../../models/UserModel.dart';
import '../../../models/VideoModel.dart';
import '../../../utilities/helper_classes/actions_helper.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../utilities/helper_classes/notifications_helper.dart';
import '../../../utilities/main_utilities/size.dart';
import '../../../widgets/components_widgets/check_box_selection_widget.dart';
import '../../../widgets/components_widgets/form_input_widget.dart';
import '../../../widgets/components_widgets/primary_gradient_button_widget.dart';
import '../../../widgets/components_widgets/text_form_input_widget.dart';
import '../web_view_pages/web_url_page.dart';

class CreatePlugChallengePage extends StatefulWidget {
  static const String route = "/Challenge/plug";

  final UserModel? currentUser;
  final PlugChallengeModel? hashtag;

  const CreatePlugChallengePage({
    super.key,
    this.currentUser,
    this.hashtag,
  });

  @override
  State<CreatePlugChallengePage> createState() =>
      _CreatePlugChallengePageState();
}

class _CreatePlugChallengePageState extends State<CreatePlugChallengePage> {
  TextEditingController locationController = TextEditingController();
  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();

  final ImagePicker picker = ImagePicker();
  XFile? video;
  File? thumbnailFile;

  bool hasReward = false;
  bool videoUploaded = false;
  bool guidelineAccepted = false;

  bool isFormValid = false;

  bool isReply = true;
  bool isPlugChallenge = true;

  ParseFileBase? videoParseFile;
  ParseFileBase? thumbnailParseFile;

  late ChallengeModel mainPlugChallenge;
  bool mainChallengeExists = false;

  bool termsAndConditionsAccepted = false;

  _getOriginalChallenge() async {
    QueryBuilder<ChallengeModel> query =
        QueryBuilder<ChallengeModel>(ChallengeModel());

    query.whereEqualTo(ChallengeModel.keyHashtag, widget.hashtag!.getHashtag);
    query.orderByAscending(ChallengeModel.keyCreatedAt);

    ParseResponse response = await query.query();

    if (response.success && response.results != null) {
      setState(() {
        mainPlugChallenge = response.results!.first;
      });

      mainChallengeExists = true;
    }
  }

  toggleTermsAndConditionsStatus() {
    setState(() {
      termsAndConditionsAccepted = !termsAndConditionsAccepted;
    });

    checkFormValidation();
  }

  checkFormValidation() {
    if (locationController.text.trim().isNotEmpty &&
        titleController.text.trim().isNotEmpty &&
        descriptionController.text.trim().isNotEmpty &&
        videoUploaded &&
        termsAndConditionsAccepted) {
      setState(() {
        isFormValid = true;
      });
    } else {
      setState(() {
        isFormValid = false;
      });
    }
  }

  @override
  void initState() {
    _getOriginalChallenge();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: kTransparentColor,
      appBar: AppBar(
        backgroundColor: kTransparentColor,
        leading: const BackButton(
          color: kContentColorDarkTheme,
        ),
        title: TextWithTap(
          "challenges.plug_challenge_submission_title_".tr(),
          color: kContentColorDarkTheme,
          fontSize: screenSize.height * 0.019,
        ),
        centerTitle: true,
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
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  FormInput(
                    hintText: "new_challenge.project_title_".tr(),
                    inputController: titleController,
                    inputType: TextInputType.text,
                    labelText: "new_challenge.project_title_".tr(),
                    controlLabel: false,
                    paddingRight: 35,
                    borderColor: kContentColorDarkTheme,
                    onChanged: (value) => checkFormValidation(),
                  ),
                  TextFormInput(
                    hintText: "new_challenge.description_".tr(),
                    inputController: descriptionController,
                    inputType: TextInputType.text,
                    labelText: "new_challenge.description_".tr(),
                    controlLabel: false,
                    paddingRight: 35,
                    borderColor: kContentColorDarkTheme,
                    onChanged: (value) => checkFormValidation(),
                  ),
                  FormInput(
                    hintText: "new_challenge.location_".tr(),
                    inputController: locationController,
                    inputType: TextInputType.text,
                    labelText: "new_challenge.location_".tr(),
                    controlLabel: false,
                    paddingRight: 35,
                    borderColor: kContentColorDarkTheme,
                    onChanged: (value) => checkFormValidation(),
                  ),
                  _uploadVideoField(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextWithTap(
                            "new_challenge.guidelines_".tr(),
                            color: kContentColorDarkTheme,
                            fontSize: screenSize.height * 0.018,
                          ),
                          TextWithTap(
                            "new_challenge.guidelines_link".tr(),
                            color: kPrimaryColor,
                            fontWeight: FontWeight.w700,
                            fontSize: screenSize.height * 0.016,
                            onTap: () => MainHelper.goToNavigatorScreen(
                              context,
                              WebViewPage(
                                pageUrl: widget.hashtag!.getGuidelineUrl,
                                pageType: MainHelper.pageTypeGuideline,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      CheckBoxSelection(
                        context: context,
                        isSelected: termsAndConditionsAccepted,
                        text: "new_challenge.guidelines_message_".tr(),
                        textHorizontalMargin: 10,
                        textFontSize: screenSize.height * 0.016,
                        width: screenSize.width * 0.95,
                        onTap: () => toggleTermsAndConditionsStatus(),
                      ),
                    ],
                  ),
                  PrimaryGradientButton(
                    context: context,
                    buttonText: "challenges.submit".tr(),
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

    newChallenge.setIsPlugChallenge = true;
    newChallenge.setNewChallengeType = true;

    newChallenge.setHashtag = widget.hashtag!.getHashtag!;
    newChallenge.setTitle = titleController.text.trim();
    newChallenge.setDescription = descriptionController.text.trim();

    newChallenge.setCategories = widget.hashtag!.getCategory ?? "";
    newChallenge.setRewardEnabled = hasReward;
    newChallenge.setReward = widget.hashtag!.getReward!;
    newChallenge.setIsReply = true;
    newChallenge.setStatus = ChallengeModel.inReviewChallenge;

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

    newVideo.save().then((result) => saveChallenge(newVideo, challenge),
        onError: (result) => saveChallenge(newVideo, challenge));
  }

  saveChallenge(VideoModel video, ChallengeModel challenge) async {
    challenge.setChallengeVideo = video;
    challenge.setChallengeVideoId = video.objectId!;
    challenge.save();

    goBackHome();

    /*if(mainChallengeExists){
      updateMainChallenge();
    } else {
      goBackHome();
    }*/
  }

  updateMainChallenge() async {
    mainPlugChallenge.setReplies = mainPlugChallenge.getReplies != null
        ? 1 + mainPlugChallenge.getReplies!
        : 1;
    mainPlugChallenge.setParticipants = widget.currentUser!.objectId!;
    // await mainPlugChallenge.save();

    mainPlugChallenge.save().then(
          (result) => _notifyUser()(),
          onError: (result) => _notifyUser()(),
        );
  }

  _notifyUser() {
    ActionsHelper.createOrDeleteNotification(
      mainPlugChallenge.getAuthor!,
      widget.currentUser!,
      NotificationsHelper.typeNewParticipant,
      challenge: mainPlugChallenge,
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
