// ignore_for_file: use_build_context_synchronously
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:challenge/views/home/challenge_pages/watch_challenge_page.dart';
import 'package:challenge/widgets/custom_widgets/story_background.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:challenge/utilities/helper_classes/actions_helper.dart';
import 'package:challenge/utilities/helper_classes/main_helper.dart';
import 'package:challenge/views/home/notifications_pages/notifications_page.dart';
import 'package:challenge/views/home/profile_pages/profile_page.dart';
import 'package:challenge/views/home/search_pages/search_user_challenge_page.dart';
import 'package:challenge/models/StoriesAuthorsModel.dart';
import 'package:challenge/models/UserModel.dart';
import 'package:challenge/models/VideoModel.dart';
import 'package:challenge/widgets/custom_widgets/container_with_corner.dart';
import 'package:challenge/utilities/main_utilities/colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../configurations/global_setup.dart';
import '../../../models/ChallengeModel.dart';
import '../../../models/LiveStreamingModel.dart';
import '../../../models/NotificationsModel.dart';
import '../../../models/ReportModel.dart';
import '../../../widgets/components_widgets/custom_container.dart';
import '../../../widgets/components_widgets/custom_text.dart';
import '../../../widgets/custom_widgets/button_with_icon.dart';
import '../../../widgets/custom_widgets/text_with_tap.dart';
import '../../../widgets/custome_drawer.dart';
import '../audio_live_page/audio_live_page.dart';
import '../home_page.dart';
import '../livestreaming_pages/live_creation_page.dart';
import '../livestreaming_pages/live_streaming_page.dart';
import '../livestreaming_pages/multi_camera_live_streaming_page.dart';
import '../profile_pages/profile_edit_page.dart';
import '../settings_pages/settings_page.dart';
import '../stories_page/see_stories_page.dart';
import '../stories_page/story_type_chooser_page.dart';

// This is the type used by the popup menu below.
enum Items { report, block }

class FriendsVideoPage extends StatefulWidget {
  static const String route = "/Video/Friends";
  final UserModel? currentUser;

  const FriendsVideoPage({Key? key, this.currentUser}) : super(key: key);

  @override
  // ignore: library_private_types_in_public_api
  _FriendsVideoPageState createState() => _FriendsVideoPageState();
}

class _FriendsVideoPageState extends State<FriendsVideoPage> {
  get size => MediaQuery.of(context).size;
  Items? selectedMenu;

  int notifications = 0;
  LiveQuery liveQuery = LiveQuery();
  Subscription? subscription;

  late SharedPreferences sharedPreferences;

  List<dynamic> videoLiveList = [];
  List<dynamic> audioLiveList = [];

  bool noResult = false;
  bool error = false;

  List<dynamic> allStatusList = [];
  List<StoriesAuthorsModel> authorsList = [];
  int startIndex = 0;

  bool noStatusResult = false;
  bool statusError = false;

  List<dynamic> plugChallenges = [];
  List<dynamic> challenges = [];

  _initPreferences() async {
    sharedPreferences = await SharedPreferences.getInstance();
  }

  _getAllAuthors() async {
    QueryBuilder<StoriesAuthorsModel> query =
        QueryBuilder<StoriesAuthorsModel>(StoriesAuthorsModel());

    query.includeObject([
      StoriesAuthorsModel.keyAuthor,
      StoriesAuthorsModel.keyLastStory,
      StoriesAuthorsModel.keyStoriesList,
    ]);

    query.whereGreaterThan(
        StoriesAuthorsModel.keyLastStoryExpiration, DateTime.now());
    query.orderByAscending(StoriesAuthorsModel.keyLastStorySeen);

    ParseResponse parseResponse = await query.query();

    if (parseResponse.success) {
      if (parseResponse.result != null) {
        for (StoriesAuthorsModel storyAuthorModel in parseResponse.results!) {
          if (!authorsList.contains(storyAuthorModel)) {
            authorsList.add(storyAuthorModel);
          }
        }
      }
    }
  }

  _getAllStatus() async {
    QueryBuilder<StoriesAuthorsModel> query =
        QueryBuilder<StoriesAuthorsModel>(StoriesAuthorsModel());

    query.whereGreaterThan(
        StoriesAuthorsModel.keyLastStoryExpiration, DateTime.now());
    query.orderByAscending(StoriesAuthorsModel.keyLastStorySeen);

    query.includeObject([
      StoriesAuthorsModel.keyAuthor,
      StoriesAuthorsModel.keyLastStory,
      StoriesAuthorsModel.keyStoriesList,
    ]);

    ParseResponse apiResponse = await query.query();

    if (apiResponse.success) {
      if (apiResponse.results != null) {
        setState(() {
          allStatusList = apiResponse.results as List<dynamic>;
        });
      } else {
        setState(() {
          allStatusList = [];
          noStatusResult = true;
        });
      }
    } else {
      setState(() {
        statusError = true;
      });
    }
  }

  _getActivePlugChallenge() async {
    QueryBuilder<ChallengeModel> query =
        QueryBuilder<ChallengeModel>(ChallengeModel());

    query.whereEqualTo(ChallengeModel.keyIsReply, false);
    query.whereEqualTo(ChallengeModel.keyIsPlugChallenge, true);
    query.whereEqualTo(ChallengeModel.keyActivePlugChallenge, true);
    query.setLimit(1);

    query.includeObject([
      ChallengeModel.keyAuthor,
      ChallengeModel.keyChallengeVideo,
      ChallengeModel.keyPlugChallenge,
    ]);

    ParseResponse response = await query.query();

    if (response.success && response.results != null) {
      setState(() {
        // plugChallenges = response.results!;
        plugChallenges.add(response.results!.first);
      });
    }
  }

  _getChallenges() async {
    QueryBuilder<ChallengeModel> query =
        QueryBuilder<ChallengeModel>(ChallengeModel());

    query.whereEqualTo(ChallengeModel.keyIsReply, false);
    query.whereEqualTo(ChallengeModel.keyIsPlugChallenge, false);
    query.whereValueExists(ChallengeModel.keyChallengeVideo, true);
    query.whereNotEqualTo(
        ChallengeModel.keyStatus, ChallengeModel.inReviewChallenge);
    //query.orderByDescending(ChallengeModel.keyReplies);
    query.orderByDescending(ChallengeModel.keyParticipants);

    query.includeObject([
      ChallengeModel.keyAuthor,
      ChallengeModel.keyChallengeVideo,
    ]);

    ParseResponse response = await query.query();

    if (response.success && response.results != null) {
      setState(() {
        challenges = response.results!;
      });
    }
  }

  @override
  void initState() {
    _initPreferences();

    _getAllAuthors();
    _getAllStatus();
    getAllLives();

    _getActivePlugChallenge();
    _getChallenges();

    super.initState();

    checkUserNotifications();
    setupControlLiveQuery();
  }

  @override
  void dispose() {
    super.dispose();
  }

  getAllLives() async {
    QueryBuilder<LiveStreamingModel> queryBuilder =
        QueryBuilder<LiveStreamingModel>(LiveStreamingModel());

    queryBuilder.includeObject([
      LiveStreamingModel.keyAuthor,
      LiveStreamingModel.keyAuthorInvited,
      LiveStreamingModel.keyPrivateLiveGift
    ]);

    queryBuilder.whereEqualTo(LiveStreamingModel.keyStreaming, true);
    queryBuilder.whereNotEqualTo(
        LiveStreamingModel.keyAuthorUid, widget.currentUser!.getUid);
    queryBuilder.whereNotContainedIn(LiveStreamingModel.keyAuthorId,
        widget.currentUser!.getBlockedUsersIDs!);
    queryBuilder.whereValueExists(LiveStreamingModel.keyAuthor, true);
    queryBuilder.whereNotEqualTo(LiveStreamingModel.keyGroupLive, true);

    ParseResponse parseResponse2 = await queryBuilder.query();

    if (parseResponse2.success) {
      if (parseResponse2.result != null) {
        print("===== Lives and Audio lives: ${parseResponse2.results} ======");
        for (LiveStreamingModel liveStreamingModel in parseResponse2.results!) {
          if (liveStreamingModel.getLiveType == LiveStreamingModel.liveVideo) {
            setState(() {
              videoLiveList.add(liveStreamingModel);
            });
          } else {
            setState(() {
              audioLiveList.add(liveStreamingModel);
            });
          }
        }
      } else {
        setState(() {
          noResult = true;
        });
      }
    }
  }

  Future<void> checkPermissionAudio(bool isBroadcaster,
      {String? channel, LiveStreamingModel? liveStreamingModel}) async {
    if (MainHelper.isAndroidPlatform()) {
      // PermissionStatus status = await Permission.storage.status;
      PermissionStatus status2 = await Permission.camera.status;
      PermissionStatus status3 = await Permission.microphone.status;
      if (kDebugMode) {
        print('Permission android');
      }

      checkStatusAudio(status2, status3, isBroadcaster,
          channel: channel, liveStreamingModel: liveStreamingModel);
    } else if (MainHelper.isIOSPlatform()) {
      // PermissionStatus status = await Permission.photos.status;
      PermissionStatus status2 = await Permission.camera.status;
      PermissionStatus status3 = await Permission.microphone.status;
      if (kDebugMode) {
        print('Permission ios');
      }

      checkStatusAudio(status2, status3, isBroadcaster,
          channel: channel, liveStreamingModel: liveStreamingModel);
    } else {
      if (kDebugMode) {
        print('Permission other device');
      }
      _gotoLiveScreenAudio(isBroadcaster,
          channel: channel, liveStreamingModel: liveStreamingModel);
    }
  }

  void checkStatusAudio(/*PermissionStatus status,*/ PermissionStatus status2,
      PermissionStatus status3, bool isBroadcaster,
      {String? channel, LiveStreamingModel? liveStreamingModel}) {
    if (status2.isDenied || status3.isDenied) {
      // We didn't ask for permission yet or the permission has been denied before but not permanently.

      MainHelper.showDialogPermission(
          context: context,
          title: "permissions.photo_access".tr(),
          confirmButtonText: "permissions.okay_".tr().toUpperCase(),
          message: "permissions.photo_access_explain"
              .tr(namedArgs: {"app_name": Setup.appName}),
          onPressed: () async {
            MainHelper.hideLoadingDialog(context);
            //if (await Permission.camera.request().isGranted) {
            // Either the permission was already granted before or the user just granted it.
            //}
            // You can request multiple permissions at once.
            Map<Permission, PermissionStatus> statuses = await [
              Permission.camera,
              Permission.photos,
              Permission.storage,
              Permission.microphone,
            ].request();

            if (statuses[Permission.camera]!.isGranted &&
                    statuses[Permission.photos]!.isGranted ||
                statuses[Permission.storage]!.isGranted ||
                statuses[Permission.microphone]!.isGranted) {
              _gotoLiveScreenAudio(isBroadcaster,
                  channel: channel, liveStreamingModel: liveStreamingModel);
            }
          });
    } else if (status2.isPermanentlyDenied || status3.isPermanentlyDenied) {
      MainHelper.showDialogPermission(
          context: context,
          title: "permissions.photo_access_denied".tr(),
          confirmButtonText: "permissions.okay_settings".tr().toUpperCase(),
          message: "permissions.photo_access_denied_explain"
              .tr(namedArgs: {"app_name": Setup.appName}),
          onPressed: () {
            MainHelper.hideLoadingDialog(context);

            openAppSettings();
          });
    } else if (status2.isGranted && status3.isGranted) {
      //_uploadPhotos(ImageSource.gallery);
      _gotoLiveScreenAudio(isBroadcaster,
          channel: channel, liveStreamingModel: liveStreamingModel);
    }

    if (kDebugMode) {
      // print('Permission $status');
      print('Permission $status2');
      print('Permission $status3');
    }
  }

  _gotoLiveScreenAudio(bool isBroadcaster,
      {String? channel, LiveStreamingModel? liveStreamingModel}) async {
    if (widget.currentUser!.getAvatar == null) {
      MainHelper.showDialogLivEend(
        context: context,
        dismiss: true,
        title: 'live_streaming.photo_needed'.tr(),
        confirmButtonText: 'live_streaming.add_photo'.tr(),
        message: 'live_streaming.photo_needed_explain'.tr(),
        onPressed: () {
          MainHelper.goBackToPreviousPage(context);
          MainHelper.goToNavigatorScreen(
              context,
              ProfileEditPage(
                currentUser: widget.currentUser,
              ));
        },
      );
    } else {
      if (isBroadcaster) {
        // createLiveAudio();
      } else {
        if (liveStreamingModel!.getPrivate!) {
          if (!liveStreamingModel.getPrivateViewersId!
              .contains(widget.currentUser!.objectId!)) {
            // openPayPrivateLiveSheet(liveStreamingModel);
          } else {
            MainHelper.goToNavigatorScreen(
                context,
                AudioLivePage(
                  channelName: channel!,
                  isBroadcaster: false,
                  currentUser: widget.currentUser!,
                  mUser: liveStreamingModel.getAuthor,
                  isUserInvited: liveStreamingModel.getInvitedPartyUid!
                      .contains(widget.currentUser!.getUid!),
                  mLiveStreamingModel: liveStreamingModel,
                  preferences: sharedPreferences,
                ));
          }
        } else {
          MainHelper.goToNavigatorScreen(
              context,
              AudioLivePage(
                channelName: channel!,
                isBroadcaster: false,
                currentUser: widget.currentUser!,
                mUser: liveStreamingModel.getAuthor,
                isUserInvited: liveStreamingModel.getInvitedPartyUid!
                    .contains(widget.currentUser!.getUid!),
                mLiveStreamingModel: liveStreamingModel,
                preferences: sharedPreferences,
              ));
        }
      }
    }
  }

  Future<void> checkPermission(bool isBroadcaster,
      {String? channel, LiveStreamingModel? liveStreamingModel}) async {
    if (MainHelper.isAndroidPlatform()) {
      PermissionStatus status2 = await Permission.camera.status;
      PermissionStatus status3 = await Permission.microphone.status;

      checkStatus(status2, status3, isBroadcaster,
          channel: channel, liveStreamingModel: liveStreamingModel);
    } else if (MainHelper.isIOSPlatform()) {
      PermissionStatus status2 = await Permission.camera.status;
      PermissionStatus status3 = await Permission.microphone.status;

      checkStatus(status2, status3, isBroadcaster,
          channel: channel, liveStreamingModel: liveStreamingModel);
    } else {
      _gotoLiveScreen(isBroadcaster,
          channel: channel, liveStreamingModel: liveStreamingModel);
    }
  }

  void checkStatus(
      PermissionStatus status2, PermissionStatus status3, bool isBroadcaster,
      {String? channel, LiveStreamingModel? liveStreamingModel}) {
    if (status2.isDenied || status3.isDenied) {
      // We didn't ask for permission yet or the permission has been denied before but not permanently.

      MainHelper.showDialogPermission(
          context: context,
          title: "permissions.photo_access".tr(),
          confirmButtonText: "permissions.okay_".tr().toUpperCase(),
          message: "permissions.photo_access_explain"
              .tr(namedArgs: {"app_name": Setup.appName}),
          onPressed: () async {
            MainHelper.hideLoadingDialog(context);

            //if (await Permission.camera.request().isGranted) {
            // Either the permission was already granted before or the user just granted it.
            //}

            // You can request multiple permissions at once.
            Map<Permission, PermissionStatus> statuses = await [
              Permission.camera,
              Permission.microphone,
            ].request();

            if (statuses[Permission.camera]!.isGranted &&
                statuses[Permission.microphone]!.isGranted) {
              _gotoLiveScreen(isBroadcaster,
                  channel: channel, liveStreamingModel: liveStreamingModel);
            }
          });
    } else if (status2.isPermanentlyDenied || status3.isPermanentlyDenied) {
      MainHelper.showDialogPermission(
          context: context,
          title: "permissions.photo_access_denied".tr(),
          confirmButtonText: "permissions.okay_settings".tr().toUpperCase(),
          message: "permissions.photo_access_denied_explain"
              .tr(namedArgs: {"app_name": Setup.appName}),
          onPressed: () {
            MainHelper.hideLoadingDialog(context);

            openAppSettings();
          });
    } else if (status2.isGranted && status3.isGranted) {
      _gotoLiveScreen(isBroadcaster,
          channel: channel, liveStreamingModel: liveStreamingModel);
    }
  }

  checkUserNotifications() async {
    QueryBuilder<NotificationsModel> query =
        QueryBuilder<NotificationsModel>(NotificationsModel());
    query.includeObject([
      VideoModel.keyAuthor,
    ]);

    query.whereEqualTo(NotificationsModel.keyRead, false);
    query.whereEqualTo(
        NotificationsModel.keyReceiverId, widget.currentUser!.objectId);

    ParseResponse parseResponse = await query.query();

    if (parseResponse.success) {
      if (parseResponse.result != null) {
        setState(() {
          notifications = parseResponse.results!.length;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      //endDrawer: CustomDrawer(currentUser: widget.currentUser),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: kTransparentColor,
        leading: ContainerCorner(
          onTap: () {
            MainHelper.goToNavigatorScreen(
              context,
              ProfilePage(
                currentUser: widget.currentUser!,
                leadingEnabled: true,
              ),
              back: true,
            );
          },
          width: size.height * 0.065,
          height: size.height * 0.065,
          child: Padding(
            padding: const EdgeInsets.only(left: 8.0, top: 4.5, bottom: 4.5),
            child: ActionsHelper.avatarWidget(
              widget.currentUser!,
              height: size.height * 0.065,
              width: size.height * 0.065,
            ),
          ),
        ),
        titleSpacing: 2.0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ContainerCorner(
              onTap: () {
                MainHelper.goToNavigatorScreen(
                    context,
                    SearchPage(
                      currentUser: widget.currentUser,
                    ));
              },
              borderRadius: 50,
              height: size.height * 0.035,
              width: size.width * 0.58,
              borderColor: kContentColorDarkTheme,
              borderWidth: 1.3,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 10, right: 6),
                    child: Image.asset(
                      'assets/images/ic_search_icon.png',
                      color: Colors.white,
                      width: size.height * 0.014,
                      height: size.height * 0.014,
                    ),
                  ),
                  TextWithTap(
                    "Search",
                    fontSize: size.height * 0.016,
                    color: kContentColorDarkTheme,
                    fontWeight: FontWeight.w200,
                  )
                ],
              ),
            ),
          ],
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                onPressed: () {
                  MainHelper.goToNavigatorScreen(
                    context,
                    NotificationsPage(currentUser: widget.currentUser!),
                  );
                },
                icon: SvgPicture.asset(
                  'assets/svg/ic_notifications.svg',
                  width: 22,
                  height: 22,
                  color: Colors.white,
                ),
              ),
              Visibility(
                visible: notifications != 0,
                child: const Positioned(
                    top: 11,
                    right: 13,
                    child: ContainerCorner(
                      width: 9.5,
                      height: 9.5,
                      borderRadius: 50,
                      color: Colors.red,
                    )),
              ),
            ],
          ),
          Builder(builder: (ctx) {
            return ContainerCorner(
              //onTap: () => Scaffold.of(ctx).openEndDrawer(),
              onTap: () => MainHelper.goToNavigatorScreen(context,
                  SettingsPage(currentUser: widget.currentUser,)),
              imageDecoration: "assets/images/top_btn.png",
              width: size.height / 15,
              height: size.height / 4,
            );
          }),
        ],
      ),
      body: getBody(),
    );
  }

  Widget getBody() {
    return ContainerCorner(
      borderWidth: 0,
      height: size.height,
      width: size.width,
      imageDecoration: "assets/images/app_bg.png",
      child: noResult
          ? SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _pageTitle(title: "story_title".tr()),
                  _allStatus(),
                  if (challenges.isNotEmpty || plugChallenges.isNotEmpty)
                    _pageTitle(title: "challenge_title".tr()),
                  _allChallenges(),
                ],
              ),
            )
          : videoLiveList.isNotEmpty || audioLiveList.isNotEmpty
              ? showAllLives()
              : Center(
                  child: MainHelper.appLoading(),
                ),
    );
  }

  Widget _statusArea({
    required Widget child,
  }) {
    return CustomContainer(
      color: kTransparentColor,
      borderColor: kTransparentColor,
      borderWidth: 0,
      child: Padding(
        padding: const EdgeInsets.only(top: 15),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: CustomContainer(
            width: size.width,
            borderWidth: 0,
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _allStatus() {
    if (allStatusList.isNotEmpty) {
      return _statusArea(
          child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(allStatusList.length, (index) {
            StoriesAuthorsModel storyAuthor = allStatusList[index];

            if (index == 0) {
              return Row(
                children: [
                  _createMyStatus(),
                  _allStatusListElement(
                    storyAuthor: storyAuthor,
                  ),
                ],
              );
            } else {
              return _allStatusListElement(
                storyAuthor: storyAuthor,
              );
            }
          }),
        ),
      ));
    } else if (error) {
      return _statusArea(
          child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _createMyStatus(),
        ],
      ));
    } else if (noResult) {
      return _statusArea(
          child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _createMyStatus(),
        ],
      ));
    } else {
      return _statusArea(
          child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _createMyStatus(),
        ],
      ));
    }
  }

  Widget _createMyStatus() {
    return GestureDetector(
      onTap: () => MainHelper.goToNavigatorScreen(
          context,
          StoryTypeChooserPage(
            currentUser: widget.currentUser,
          )),
      child: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: ContainerCorner(
          height: size.height * 0.17,
          width: size.height * 0.11,
          color: Colors.grey.withOpacity(0.9),
          borderRadius: 10,
          child: Stack(
            alignment: AlignmentDirectional.center,
            children: [
              Positioned(
                top: 4,
                left: 4,
                child: CustomContainer(
                  height: size.height * 0.057,
                  width: size.height * 0.057,
                  child: Stack(
                    children: [
                      CustomContainer(
                        height: size.height * 0.05,
                        width: size.height * 0.05,
                        borderRadius: 100,
                        borderColor: kContentColorDarkTheme,
                        child: ActionsHelper.avatarWidget(
                          widget.currentUser!,
                          height: size.height * 0.05,
                          width: size.height * 0.05,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: CustomContainer(
                          height: 28,
                          width: 28,
                          borderRadius: 50,
                          borderWidth: 2,
                          borderColor: Colors.grey.withOpacity(0.9),
                          child: CustomContainer(
                            color: kPrimaryColor,
                            height: 2,
                            width: 28,
                            borderRadius: 50,
                            borderColor: Colors.grey.withOpacity(0.9),
                            child: const Center(
                              child: Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 17,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 2,
                left: 3,
                child: CustomContainer(
                  width: size.width * 0.22,
                  child: CustomText(
                    "your_status".tr(),
                    color: kContentAboveRounderContainerColor,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    fontSize: size.height * 0.013,
                    textAlign: TextAlign.start,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _allStatusListElement({
    required StoriesAuthorsModel storyAuthor,
  }) {
    return GestureDetector(
      onTap: () {
        for (int i = 0; i < authorsList.length; i++) {
          if (authorsList[i].objectId == storyAuthor.objectId) {
            startIndex = i;
          }
        }

        goToStatusPage(storyAuthor: storyAuthor);
      },
      child: Padding(
        padding: const EdgeInsets.only(left: 10.0),
        child: CustomContainer(
          height: size.height * 0.17,
          width: size.height * 0.11,
          borderRadius: 10,
          child: Stack(
            children: [
              StoryBackground(storyAuthor: storyAuthor),
              Positioned(
                top: 4,
                left: 4,
                child: CustomContainer(
                  height: size.height * 0.057,
                  width: size.height * 0.057,
                  child: CustomContainer(
                    borderRadius: 100,
                    borderWidth: 3,
                    borderColor: _markStory(storyAuthor: storyAuthor)
                        ? kPrimaryColor
                        : kTransparentColor,
                    height: size.height * 0.05,
                    width: size.height * 0.05,
                    child: ActionsHelper.avatarWidget(
                      storyAuthor.getAuthor!,
                      height: size.height * 0.05,
                      width: size.height * 0.05,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 2,
                left: 3,
                child: CustomContainer(
                  width: size.height * 0.1,
                  child: CustomText(
                    "@${storyAuthor.getAuthor!.getUsername!}",
                    color: kContentAboveRounderContainerColor,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    fontSize: size.height * 0.013,
                    textAlign: TextAlign.start,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _markStory({required StoriesAuthorsModel storyAuthor}) {
    if (widget.currentUser!.objectId != storyAuthor.getAuthorId) {
      if (storyAuthor.getLastStory!.geViewsIDs!
          .contains(widget.currentUser!.objectId)) {
        return false;
      } else {
        return true;
      }
    } else {
      return false;
    }
  }

  Widget _allChallenges() {
    return Visibility(
      visible: challenges.isNotEmpty || plugChallenges.isNotEmpty,
      child: ContainerCorner(
        width: size.width,
        marginTop: 15,
        child: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(challenges.length, (index) {
                late ChallengeModel activePlugChallenge;
                ChallengeModel challenge = challenges[index];

                if (plugChallenges.isNotEmpty && index == 0) {
                  activePlugChallenge = plugChallenges[index];
                }

                return index == 0 && plugChallenges.isNotEmpty
                    ? Row(
                        children: [
                          _challengeWidget(activePlugChallenge),
                          _challengeWidget(challenge)
                        ],
                      )
                    : _challengeWidget(challenge);
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _challengeWidget(ChallengeModel challenge) {
    return ContainerCorner(
      onTap: () => _goToChallengePage(challenge),
      height: size.height * 0.17,
      width: size.height * 0.13,
      color: kTransparentColor,
      borderRadius: 10,
      marginRight: 10,
      child: Stack(
        children: [
          CachedNetworkImage(
            imageUrl: challenge.getChallengeVideo!.getThumbnail!.url!,
            imageBuilder: (context, imageProvider) => Container(
              decoration: BoxDecoration(
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.circular(10),
                image: DecorationImage(
                  image: imageProvider,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          ContainerCorner(
            borderRadius: 10,
            color: Colors.black.withOpacity(0.3),
          ),
          Positioned(
            bottom: 4,
            left: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    CustomContainer(
                      height: size.height * 0.05,
                      width: size.height * 0.05,
                      borderRadius: 100,
                      borderColor: kPrimaryColor,
                      child: ActionsHelper.avatarWidget(
                        challenge.getAuthor!,
                        height: size.height * 0.05,
                        width: size.height * 0.05,
                      ),
                    ),
                    SizedBox(
                      width: size.height * 0.04,
                    ),
                    Visibility(
                      visible: challenge.getParticipants.isNotEmpty,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          TextWithTap(
                            "${challenge.getParticipants.length}",
                            fontSize: size.height * 0.013,
                            color: kContentColorDarkTheme.withOpacity(0.85),
                          ),
                          const SizedBox(
                            width: 3,
                          ),
                          Image.asset(
                            "assets/images/ic_participants.png",
                            color: kContentColorDarkTheme.withOpacity(0.85),
                            width: size.height * 0.016,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            top: 2,
            left: 4,
            child: TextWithTap(
              "#${challenge.getHashtag}",
              color: kContentColorDarkTheme,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              fontSize: size.height * 0.014,
              fontWeight: FontWeight.w700,
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Visibility(
              visible: challenge.isRewardEnabled ?? false,
              child: ContainerCorner(
                // color: Colors.white,
                height: 30,
                width: 23,
                child: Center(
                  child: Image.asset(
                    "assets/images/ic_reward.png",
                    width: 22,
                    height: 25,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget showAllLives() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(right: 10.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _pageTitle(title: "story_title".tr()),
              _allStatus(),
              if (challenges.isNotEmpty || plugChallenges.isNotEmpty)
                _pageTitle(title: "challenge_title".tr()),
              _allChallenges(),
              if (videoLiveList.isNotEmpty)
                _pageTitle(title: "live_title".tr()),
              const SizedBox(
                height: 10,
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: List.generate(videoLiveList.length, (index) {
                    LiveStreamingModel liveStreaming = videoLiveList[index];
                    return liveThumbnailWidget(liveStreaming);
                  }),
                ),
              ),
              if (audioLiveList.isNotEmpty)
                _pageTitle(title: "audio_room_title".tr()),
              const SizedBox(
                height: 10,
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: List.generate(audioLiveList.length, (index) {
                    LiveStreamingModel liveStreaming = audioLiveList[index];
                    return liveThumbnailWidget(liveStreaming);
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget liveThumbnailWidget(LiveStreamingModel liveStreaming) {
    return GestureDetector(
      onTap: () {
        if (liveStreaming.getLiveType == LiveStreamingModel.liveVideo) {
          checkPermission(false,
              channel: liveStreaming.getStreamingChannel,
              liveStreamingModel: liveStreaming);
        } else {
          if (liveStreaming.getRemovedUserIds!
              .contains(widget.currentUser!.objectId)) {
            MainHelper.showAppNotificationAdvanced(
              title: "audio_chat.cannot_access_room_title".tr(),
              context: context,
              message: "audio_chat.cannot_access_room_explain".tr(),
            );
          } else {
            checkPermissionAudio(false,
                channel: liveStreaming.getStreamingChannel,
                liveStreamingModel: liveStreaming);
          }
        }
      },
      child: ContainerCorner(
        height: size.height * 0.3,
        width: size.height * 0.22,
        marginLeft: 10,
        borderRadius: 1,
        child: Stack(children: [
          ContainerCorner(
            borderWidth: 0,
            color: kTransparentColor,
            child: ActionsHelper.photosWidget(liveStreaming.getImage!.url!,
                width: double.infinity,
                height: size.height * 0.59,
                borderRadius: 10),
          ),
          Positioned(
            top: 5,
            left: 4,
            child: Row(
              children: [
                ContainerCorner(
                  width: 50,
                  height: 25,
                  color: kButtonTextColor,
                  borderRadius: 5,
                  marginRight: 5,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextWithTap(
                        MainHelper.getViewersNumberFormated(
                            liveStreaming.getViewers!.length),
                        color: Colors.white,
                        fontSize: 12,
                        marginRight: size.width / 70,
                      ),
                      SvgPicture.asset(
                        "assets/svg/ic_live_viewer.svg",
                        width: 12,
                        height: 12,
                      ),
                    ],
                  ),
                ),
                ContainerCorner(
                  width:
                      liveStreaming.getLiveType == LiveStreamingModel.liveVideo
                          ? 60
                          : 105,
                  height: 25,
                  color: kPrimaryColor,
                  borderRadius: 5,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const ContainerCorner(
                        height: 8,
                        width: 8,
                        color: Colors.white,
                        borderRadius: 50,
                        marginRight: 5,
                      ),
                      TextWithTap(
                        liveStreaming.getLiveType ==
                                LiveStreamingModel.liveVideo
                            ? "live_streaming.live_".tr().toUpperCase()
                            : "live_streaming.audio_".tr().toUpperCase(),
                        color: Colors.white,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        fontSize: 12,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 5,
            left: 4,
            child: ContainerCorner(
              width: size.width * 0.5,
              borderRadius: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ContainerCorner(
                    marginRight: 8,
                    color: Colors.black.withOpacity(0.1),
                    child: TextWithTap(
                      "@${liveStreaming.getAuthor!.getUsername}",
                      color: Colors.white,
                      fontSize: size.height * 0.018,
                      fontWeight: FontWeight.w600,
                      marginRight: 8,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      marginTop: 5,
                      marginLeft: 5,
                    ),
                  ),
                  Visibility(
                    visible: liveStreaming.getLiveType ==
                        LiveStreamingModel.liveVideo,
                    child: ContainerCorner(
                      marginRight: 8,
                      color: Colors.black.withOpacity(0.1),
                      child: TextWithTap(
                        liveStreaming.getLiveTitle ?? "",
                        color: Colors.white.withOpacity(0.9),
                        fontSize: size.height * 0.016,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        marginRight: 8,
                        marginBottom: 5,
                        marginTop: 5,
                        marginLeft: 5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }

  /*_getAllAuthors() async {
    QueryBuilder<StoriesAuthorsModel> query =
        QueryBuilder<StoriesAuthorsModel>(StoriesAuthorsModel());

    query.includeObject([
      StoriesAuthorsModel.keyAuthor,
      StoriesAuthorsModel.keyLastStory,
      StoriesAuthorsModel.keyStoriesList,
    ]);

    query.whereGreaterThan(
        StoriesAuthorsModel.keyLastStoryExpiration, DateTime.now());
    query.orderByAscending(StoriesAuthorsModel.keyLastStorySeen);

    ParseResponse parseResponse = await query.query();

    if (parseResponse.success) {
      if (parseResponse.result != null) {
        for (StoriesAuthorsModel storyAuthorModel in parseResponse.results!) {
          if (!authorsList.contains(storyAuthorModel)) {
            authorsList.add(storyAuthorModel);
          }
        }
      }
    }
  }

  Widget _getAllStories() {
    QueryBuilder<StoriesAuthorsModel> query =
        QueryBuilder<StoriesAuthorsModel>(StoriesAuthorsModel());

    query.whereGreaterThan(
        StoriesAuthorsModel.keyLastStoryExpiration, DateTime.now());
    query.orderByAscending(StoriesAuthorsModel.keyLastStorySeen);

    query.includeObject([
      StoriesAuthorsModel.keyAuthor,
      StoriesAuthorsModel.keyLastStory,
      StoriesAuthorsModel.keyStoriesList,
    ]);

    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ContainerCorner(
          width: size.width,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => MainHelper.goToNavigatorScreen(
                    context,
                    StoryTypeChooserPage(
                      currentUser: widget.currentUser,
                    )),
                child: Stack(
                  alignment: AlignmentDirectional.center,
                  children: [
                    ContainerCorner(
                      height: size.height * 0.08,
                      width: size.height * 0.08,
                      child: ActionsHelper.polygonAvatarWidget(
                          currentUser:widget.currentUser!),
                    ),
                    ContainerCorner(
                      height: size.height * 0.08,
                      width: size.height * 0.08,
                      child: FlutterClipPolygon(
                        sides: 6,
                        borderRadius: 0.0, // Defaults to 0.0 degrees
                        rotate: 0.0, // Defaults to 0.0 degree,
                        child: ContainerCorner(
                          alignment: Alignment.topCenter,
                          borderWidth: 0,
                          color: Colors.black45,
                          height: size.height * 0.06,
                          width: size.height * 0.06,
                          borderColor: kPrimaryColor,
                          child: Center(
                              child: TextWithTap("+",
                                  color: kContentColorDarkTheme, fontSize: 28)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ContainerCorner(
                  width: size.width * 0.7,
                  height: 80,
                  child: ParseLiveListWidget<StoriesAuthorsModel>(
                    query: query,
                    reverse: false,
                    lazyLoading: false,
                    scrollDirection: Axis.horizontal,
                    shrinkWrap: true,
                    duration: const Duration(milliseconds: 200),
                    childBuilder: (BuildContext context,
                        ParseLiveListElementSnapshot<StoriesAuthorsModel>
                            snapshot) {
                      if (snapshot.hasData) {
                        StoriesAuthorsModel storyAuthor = snapshot.loadedData!;

                        return GestureDetector(
                          onTap: () {
                            for (int i = 0; i < authorsList.length; i++) {
                              if (authorsList[i].objectId ==
                                  storyAuthor.objectId) {
                                startIndex = i;
                              }
                            }

                            MainHelper.goToNavigatorScreen(
                                context,
                                SeeStoriesPage(
                                  currentUser: widget.currentUser,
                                  storyAuthorPre: storyAuthor,
                                  authorsList: authorsList,
                                  firstUserIndex: startIndex,
                                  backPageIndex: 1,
                                ));
                          },
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8.0, 0, 8.0, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                ContainerCorner(
                                    height: size.height * 0.08,
                                    width: size.height * 0.08,
                                    child: ActionsHelper.polygonAvatarWidget(
                                        currentUser:storyAuthor.getAuthor!,
                                        fontSize: 20,
                                        width: size.height * 0.06,
                                        height: size.height * 0.06
                                    ),
                                ),
                              ],
                            ),
                          ),
                        );
                      } else {
                        return Center(
                          child: MainHelper.appLoading(),
                        );
                      }
                    },
                    listLoadingElement: Center(
                      child: ContainerCorner(
                          width: 30, height: 30, child: MainHelper.appLoading()),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _getAllVideosFromFriends() {
    QueryBuilder<VideoModel> query = QueryBuilder<VideoModel>(VideoModel());

    query.includeObject([
      VideoModel.keyAuthor,
    ]);

    query.whereEqualTo(
        VideoModel.keyCurrentState, VideoModel.videoCurrentStatePublished);
    query.whereNotEqualTo(VideoModel.keyAuthor, widget.currentUser);
    query.whereContainedIn(
        VideoModel.keyAuthorId, widget.currentUser!.getFollowing!);
    query.orderByDescending(VideoModel.keyCreatedAt);
    query.whereNotContainedIn(VideoModel.keyObjectId, widget.currentUser!.getReportedVideos!);
    query.whereNotContainedIn(VideoModel.keyObjectId, widget.currentUser!.getBlockedContentIDs!);
    query.whereNotContainedIn(VideoModel.keyAuthorId, widget.currentUser!.getBlockedUsersIDs!);

    return ParseLiveListWidget<VideoModel>(
      query: query,
      reverse: false,
      scrollPhysics: const NeverScrollableScrollPhysics(),
      lazyLoading: false,
      shrinkWrap: true,
      duration: const Duration(milliseconds: 200),
      childBuilder: (BuildContext context,
          ParseLiveListElementSnapshot<VideoModel> snapshot) {
        if (snapshot.failed) {
          return ContainerCorner(
              height: size.height * 0.6, child: noConnectedMessage());
        } else if (snapshot.hasData) {
          VideoModel video = snapshot.loadedData!;
          return ContainerCorner(
            color: kButtonTextColor.withOpacity(0.2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () => MainHelper.goToNavigatorScreen(
                    context,
                    video.getAuthor!.getUid == widget.currentUser!.getUid
                        ? ProfilePage(
                            currentUser: widget.currentUser!,
                          )
                        : UserProfilePage(
                            currentUser: widget.currentUser,
                            mUser: video.getAuthor!,
                          ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(
                        left: size.width / 35, right: size.width / 35,
                      top:10,
                    ),
                    child: SizedBox(
                      height: size.height * 0.075,
                      width: size.width,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          ActionsHelper.polygonAvatarWidget(
                              currentUser:video.getAuthor!,
                              fontSize: 27),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                  left: size.width / 70, bottom: size.width / 60),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextWithTap(
                                    video.getAuthor!.username.toString(),
                                    fontSize: size.height * 0.02,
                                    marginBottom: 3.0,
                                    color: kContentColorDarkTheme,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              PopupMenuButton<Items>(
                                icon: Icon(
                                  Icons.more_horiz,
                                  color: Colors.white,
                                  size: size.height * 0.03,
                                ),
                                position: PopupMenuPosition.under,
                                itemBuilder: (BuildContext context) => <PopupMenuEntry<Items>>[
                                  PopupMenuItem<Items>(
                                    value: Items.report,
                                    child: GestureDetector(
                                      onTap: () {
                                        MainHelper.hideLoadingDialog(context);
                                        report(video);
                                      },
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.start,
                                        children: [
                                          Icon(Icons.flag,
                                            color:MainHelper.getColorStandard(),),
                                          TextWithTap(
                                            'video.report_content'.tr(),
                                            marginLeft: 10,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  PopupMenuItem<Items>(
                                    value: Items.block,
                                    child: GestureDetector(
                                      onTap: (){
                                        MainHelper.hideLoadingDialog(context);
                                        showBlockContentAlert(video);
                                      },
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.start,
                                        children: [
                                          Icon(Icons.block,
                                            color:MainHelper.getColorStandard(),),
                                          TextWithTap(
                                            'video.block_content'.tr(),
                                            marginLeft: 10,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ]
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => MainHelper.goToNavigatorScreen(
                    context,
                    WatchVideoPage(
                      currentUser: widget.currentUser!,
                      video: video,
                    ),
                  ),
                  child: Stack(
                    children: [
                      ContainerCorner(
                        width: double.infinity,
                        height: size.height * 0.53,
                        /*marginLeft: size.width / 35,
                        marginRight: size.width / 35,*/
                        marginTop: size.height / 60,
                        marginBottom: size.width / 18,
                        child: ActionsHelper.videoThumbnailWidget(
                            video, double.infinity, size.height * 0.62),
                      ),
                      ContainerCorner(
                        width: double.infinity,
                        height: size.height * 0.53,
                        /*marginLeft: size.width / 35,
                        marginRight: size.width / 35,*/
                        marginTop: 16,
                        marginBottom: size.width / 18,
                        color: Colors.black.withOpacity(0.15),
                        child: Center(
                          child: Icon(
                            Icons.play_arrow,
                            color: kContentColorDarkTheme.withOpacity(0.6),
                            size: size.width / 7,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          );
        } else {
          return ContainerCorner(
            width: size.width,
            height: size.height * 0.6,
            child: Center(
              child: MainHelper.appLoading(),
            ),
          );
        }
      },
      queryEmptyElement:
          ContainerCorner(height: size.height * 0.6, child: noVideosMessage()),
      listLoadingElement: ContainerCorner(
        width: size.width,
        height: size.height * 0.6,
        child: Center(
          child: MainHelper.appLoading(),
        ),
      ),
    );
  }*/

  Widget noConnectedMessage() {
    return Center(
      child: TextWithTap(
        'not_connected'.tr(),
        fontSize: size.height * 0.02,
        textAlign: TextAlign.center,
        color: kContentColorDarkTheme,
      ),
    );
  }

  Widget noVideosMessage() {
    return Center(
      child: TextWithTap(
        'video.no_friends_videos'.tr(),
        fontSize: size.height * 0.02,
        textAlign: TextAlign.center,
        color: kContentColorDarkTheme,
        marginRight: size.width / 30,
        marginLeft: size.width / 30,
      ),
    );
  }

  setupControlLiveQuery() async {
    QueryBuilder<NotificationsModel> query =
        QueryBuilder<NotificationsModel>(NotificationsModel());

    query.includeObject([
      VideoModel.keyAuthor,
    ]);

    query.whereEqualTo(NotificationsModel.keyRead, false);
    query.whereEqualTo(
        NotificationsModel.keyReceiverId, widget.currentUser!.objectId);

    subscription = await liveQuery.client.subscribe(query);

    subscription!.on(LiveQueryEvent.update,
        (List<NotificationsModel> value) async {
      if (value.isNotEmpty) {
        setState(() {
          notifications = value.length;
        });
      }
    });

    subscription!.on(LiveQueryEvent.enter, (List<NotificationsModel> value) {
      setState(() {});
    });
  }

  // ------- Report and block content methods ----------
  showBlockContentAlert(VideoModel video) {
    return showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: kButtonTextColor.withOpacity(0.6),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextWithTap(
                  "video.block_content_confirm".tr(),
                  textAlign: TextAlign.center,
                  color: Colors.white,
                ),
                const SizedBox(
                  height: 35,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ContainerCorner(
                      color: kButtonTextColor,
                      borderRadius: 10,
                      marginLeft: 5,
                      width: size.width * 0.27,
                      child: TextButton(
                        child: TextWithTap(
                          "cancel".tr().toUpperCase(),
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                    ContainerCorner(
                      color: kPrimaryColor,
                      borderRadius: 10,
                      marginRight: 5,
                      width: size.width * 0.27,
                      child: TextButton(
                        child: TextWithTap(
                          "confirm_".tr().toUpperCase(),
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        onPressed: () {
                          blockContent(video);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        });
  }

  blockContent(VideoModel video) async {
    MainHelper.hideLoadingDialog(context);
    MainHelper.showLoadingDialog(context);

    widget.currentUser!.setBlockedContentIds = video.objectId!;
    ParseResponse response = await widget.currentUser!.save();

    if (response.success) {
      MainHelper.hideLoadingDialog(context);

      MainHelper.goToNavigatorScreen(
        context,
        HomePage(
          currentUser: widget.currentUser,
          showPageWithIndex: 1,
        ),
        back: false,
        finish: true,
      );
    } else {
      MainHelper.hideLoadingDialog(context);

      MainHelper.showAppNotificationAdvanced(
        title: 'video.something_wrong'.tr(),
        context: context,
        isError: false,
      );
    }
  }

  report(VideoModel video) {
    showModalBottomSheet(
        context: (context),
        isScrollControlled: true,
        backgroundColor: kTransparentColor, // Colors.black.withOpacity(0.4),
        enableDrag: true,
        isDismissible: true,
        builder: (context) {
          return _showPostOptionsAndReportAuthor(video);
        });
  }

  Widget _showPostOptionsAndReportAuthor(VideoModel video) {
    List<dynamic> reportReason = [
      ReportModel.thisPosHasSexualContents,
      ReportModel.fakeProfileSpan,
      ReportModel.inappropriateMessage,
      ReportModel.someoneIsInDanger,
    ];

    return GestureDetector(
      onTap: () => MainHelper.goBackToPreviousPage(context),
      child: Container(
        color: const Color.fromRGBO(0, 0, 0, 0.001),
        height: size.height,
        child: GestureDetector(
          onTap: () {},
          child: DraggableScrollableSheet(
            initialChildSize: size.height <= 570 ? 0.6 : 0.5,
            minChildSize: 0.1,
            maxChildSize: 1.0,
            builder: (_, controller) {
              return StatefulBuilder(builder: (context, setState) {
                var size = MediaQuery.of(context).size;
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(25.0),
                      topRight: Radius.circular(25.0),
                    ),
                  ),
                  child: Stack(
                    children: [
                      ContainerCorner(
                        borderWidth: 0,
                        color: Colors.black.withOpacity(0.4),
                        width: size.width,
                        height: size.height,
                        radiusTopRight: 25,
                        radiusTopLeft: 25,
                        imageDecoration: "assets/images/app_bg.png",
                      ),
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(25),
                          topLeft: Radius.circular(25),
                        ),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                          child: ContainerCorner(
                              color: kTransparentColor,
                              height: size.height,
                              width: size.width),
                        ),
                      ),
                      Scaffold(
                        backgroundColor: kTransparentColor,
                        appBar: AppBar(
                          automaticallyImplyLeading: false,
                          backgroundColor: kTransparentColor,
                          centerTitle: true,
                          actions: [
                            IconButton(
                                onPressed: () =>
                                    MainHelper.goBackToPreviousPage(context),
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 25,
                                ))
                          ],
                          title: TextWithTap(
                            "video.report_reason_title".tr(),
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        body: ContainerCorner(
                          radiusTopRight: 20.0,
                          radiusTopLeft: 20.0,
                          color: kTransparentColor,
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: List.generate(
                                  reportReason.length,
                                  (index) => Column(
                                        children: [
                                          ButtonWithIcon(
                                            text: MainHelper.getReportMessage(
                                                reportReason[index]),
                                            iconColor: kPrimaryColor,
                                            height: 50,
                                            marginLeft: 10,
                                            marginRight: 10,
                                            backgroundColor:
                                                Colors.white.withOpacity(0.1),
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            textColor: Colors.white,
                                            fontSize: 17,
                                            fontWeight: FontWeight.w500,
                                            onTap: () {
                                              createReport(
                                                  video: video,
                                                  message: MainHelper
                                                      .getReportMessage(
                                                          reportReason[index]));
                                            },
                                          ),
                                          const Divider(),
                                        ],
                                      )),
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                );
              });
            },
          ),
        ),
      ),
    );
  }

  createReport({String? message, VideoModel? video}) async {
    MainHelper.hideLoadingDialog(context);
    MainHelper.showLoadingDialog(context);

    ReportModel report = ReportModel();

    report.setAccuser = widget.currentUser!;
    report.setAccusedId = widget.currentUser!.objectId!;

    report.setAccused = video!.getAuthor!;
    report.setAccuserId = video.getAuthor!.objectId!;

    report.setVideo = video;
    report.setVideoId = video.objectId!;

    report.setMessage = message!;

    ParseResponse response = await report.save();

    if (response.success) {
      widget.currentUser!.setReportedVideos = video.objectId!;
      widget.currentUser!.save();

      MainHelper.hideLoadingDialog(context);
      MainHelper.showAppNotificationAdvanced(
        title: 'report_message'.tr(),
        context: context,
        isError: false,
      );
    } else {
      MainHelper.hideLoadingDialog(context);
      MainHelper.showAppNotificationAdvanced(
        title: 'video.report_failed_title'.tr(),
        message: 'video.report_failed_message'.tr(),
        context: context,
        isError: true,
      );
    }
  }

  _gotoLiveScreen(bool isBroadcaster,
      {String? channel, LiveStreamingModel? liveStreamingModel}) async {
    if (widget.currentUser!.getAvatar == null) {
      MainHelper.showDialogLivEend(
        context: context,
        dismiss: true,
        title: 'live_streaming.photo_needed'.tr(),
        confirmButtonText: 'live_streaming.add_photo'.tr(),
        message: 'live_streaming.photo_needed_explain'.tr(),
        onPressed: () {
          MainHelper.goBackToPreviousPage(context);
          MainHelper.goToNavigatorScreen(
              context,
              ProfileEditPage(
                currentUser: widget.currentUser!,
              ));
        },
      );
    } else {
      if (isBroadcaster) {
        MainHelper.goToNavigatorScreen(
            context, LiveCreationPage(currentUser: widget.currentUser!));
      } else {
        if (liveStreamingModel!.getPrivate!) {
          if (!liveStreamingModel.getPrivateViewersId!
              .contains(widget.currentUser!.objectId!)) {
            // openPayPrivateLiveSheet(liveStreamingModel);
          } else {
            MainHelper.goToNavigatorScreen(
                context,
                liveStreamingModel.isMultiCameraLive != null &&
                        liveStreamingModel.isMultiCameraLive == true
                    ? MultiCameraLiveStreamingPage(
                        channelName: channel!,
                        isBroadcaster: false,
                        currentUser: widget.currentUser!,
                        mUser: liveStreamingModel.getAuthor,
                        mLiveStreamingModel: liveStreamingModel,
                      )
                    : LiveStreamingPage(
                        channelName: channel!,
                        isBroadcaster: false,
                        currentUser: widget.currentUser!,
                        mUser: liveStreamingModel.getAuthor,
                        mLiveStreamingModel: liveStreamingModel,
                      ));
          }
        } else {
          MainHelper.goToNavigatorScreen(
              context,
              liveStreamingModel.isMultiCameraLive != null &&
                      liveStreamingModel.isMultiCameraLive == true
                  ? MultiCameraLiveStreamingPage(
                      channelName: channel!,
                      isBroadcaster: false,
                      currentUser: widget.currentUser!,
                      mUser: liveStreamingModel.getAuthor,
                      mLiveStreamingModel: liveStreamingModel,
                    )
                  : LiveStreamingPage(
                      channelName: channel!,
                      isBroadcaster: false,
                      currentUser: widget.currentUser!,
                      mUser: liveStreamingModel.getAuthor,
                      mLiveStreamingModel: liveStreamingModel,
                    ));
        }
      }
    }
  }

  Widget noResultFound() {
    return Center(
      child: TextWithTap(
        'live_streaming.no_live_available'.tr(),
        fontSize: size.height * 0.02,
        textAlign: TextAlign.center,
        color: kContentColorDarkTheme,
        marginRight: size.width / 30,
        marginLeft: size.width / 30,
      ),
    );
  }

  Widget _pageTitle({required String title}) {
    return TextWithTap(
      title,
      color: kContentColorDarkTheme,
      fontWeight: FontWeight.w600,
      fontSize: size.height * 0.02,
      textAlign: TextAlign.start,
      marginLeft: 8,
      marginTop: 10,
    );
  }

  goToStatusPage({
    required StoriesAuthorsModel storyAuthor,
  }) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SeeStoriesPage(
          currentUser: widget.currentUser,
          storyAuthorPre: storyAuthor,
          authorsList: authorsList,
          firstUserIndex: startIndex,
          backPageIndex: 1,
        ),
      ),
    );

    if (result == null) {
      _getAllStatus();
    }
  }

  _goToChallengePage(ChallengeModel challenge) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WatchChallengePage(
          currentUser: widget.currentUser,
          challenge: challenge,
        ),
      ),
    );

    if (result == null) {
      _getChallenges();
    }
  }
}
