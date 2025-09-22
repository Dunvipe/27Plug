// ignore_for_file: deprecated_member_use, library_private_types_in_public_api, use_build_context_synchronously
import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_windowmanager/flutter_windowmanager.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lottie/lottie.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

import 'package:agora_rtc_engine/rtc_engine.dart';
import 'package:stop_watch_timer/stop_watch_timer.dart';
import 'package:text_scroll/text_scroll.dart';
import 'package:wakelock/wakelock.dart';

import '../../../configurations/global_setup.dart';
import '../../../configurations/parse_config.dart';
import '../../../models/AdModel.dart';
import '../../../models/AudioChatUsersModel.dart';
import '../../../models/GiftSendersGlobalModel.dart';
import '../../../models/GiftSendersModel.dart';
import '../../../models/GiftsModel.dart';
import '../../../models/GiftsSentModel.dart';
import '../../../models/GroupMessageModel.dart';
import '../../../models/LeadersModel.dart';
import '../../../models/LiveMessagesModel.dart';
import '../../../models/LiveStreamingModel.dart';
import '../../../models/LiveViewersModel.dart';
import '../../../models/NotificationsModel.dart';
import '../../../models/ReportModel.dart';
import '../../../models/UserModel.dart';
import '../../../models/others/user_agora.dart';
import '../../../utilities/helper_classes/actions_helper.dart';
import '../../../utilities/helper_classes/cloud_helper.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../utilities/helper_classes/notifications_helper.dart';
import '../../../utilities/main_utilities/colors.dart';
import '../../../widgets/components_widgets/coins_payment_widget.dart';
import '../../../widgets/custom_widgets/button_rounded.dart';
import '../../../widgets/custom_widgets/container_with_corner.dart';
import '../../../widgets/custom_widgets/text_with_tap.dart';
import '../home_page.dart';
import '../my_ads_page/full_image_ad.dart';
import '../my_ads_page/video_ad.dart';

// ignore: must_be_immutable
class AudioLivePage extends StatefulWidget {
  String channelName;
  bool isBroadcaster;
  bool isUserInvited;
  UserModel currentUser;
  UserModel? mUser;
  LiveStreamingModel? mLiveStreamingModel;
  final GiftsModel? giftsModel;
  SharedPreferences? preferences;
  MessageGroupModel? groupMessage;

  AudioLivePage(
      {Key? key,
        required this.channelName,
        required this.isBroadcaster,
        this.isUserInvited = false,
        required this.currentUser,
        this.mUser,
        this.mLiveStreamingModel,
        this.giftsModel,
        this.preferences,
        this.groupMessage})
      : super(key: key);

  @override
  _AudioLivePageState createState() => _AudioLivePageState();
}

class _AudioLivePageState extends State<AudioLivePage>
    with TickerProviderStateMixin {
  final _users = <int>[];

  List<dynamic> viewersLast = [];

  final joinedLiveUsers = [];
  final usersToInvite = [];

  late RtcEngine _engine;
  bool muted = true;
  bool liveMessageSent = false;
  late int streamId;
  late LiveStreamingModel liveStreamingModel;
  bool liveEnded = false;
  bool following = false;
  bool liveJoined = false;
  LiveQuery liveQuery = LiveQuery();
  Subscription? subscription;
  Subscription? audioChatSubscription;
  String liveCounter = "0";
  String diamondsCounter = "0";
  String mUserDiamonds = "";
  AnimationController? _animationController;
  int bottomSheetCurrentIndex = 0;
  bool liveEndAlerted = false;
  String liveMessageObjectId = "";
  String liveGiftReceivedUrl = "";

  bool warningShows = false;
  bool isPrivateLive = false;
  bool initGift = false;

  bool coHostAvailable = false;
  int coHostUid = 0;
  bool invitationSent = false;

  bool isBroadcaster = false;
  bool isUserInvited = false;

  late AudioPlayer player;

  bool invitationIsShowing = false;

  int invitedToPartyBigIndex = 0;
  int invitedToPartyUidSelected = 0;

  TextEditingController textEditingController = TextEditingController();

  FocusNode chatTextFieldFocusNode = FocusNode();

  GiftsModel? selectedGif;

  final StopWatchTimer _stopWatchTimer = StopWatchTimer();
  String callDuration = "00:00";

  bool showMutedNotice = false;
  bool showUnMutedNotice = false;

  bool showUAudianceMicToggler = false;

  late QueryBuilder<AudioChatUsersModel> queryRoomUsersBuilder;

  KeyboardVisibilityController keyboardVisibilityController =
  KeyboardVisibilityController();

  final queryViewers = QueryBuilder(ParseObject(LiveViewersModel.keyTableName));

  final ScrollController _scrollController = ScrollController();

  final Map<int, User> _userMap = <int, User>{};
  int? _localUid;

  late AdModel ad = AdModel();
  bool isAdInit = false;

  List<dynamic> adsList = [];
  late Timer _timer;

  bool viewerCounted = false;

  ParseConfigParams parseConfig = ParseConfigParams();

  late AudioChatUsersModel currentUserAudioChat;

  _getAllVideoAndFullImageAds() async {
    QueryBuilder<AdModel> query = QueryBuilder<AdModel>(AdModel());
    query.whereNotEqualTo(AdModel.keyType, AdModel.adTypeBanner);
    query.whereEqualTo(AdModel.keyActive, true);

    ParseResponse response = await query.query();

    if(response.success && response.results != null){
      adsList = response.results!;
      ad = response.results![Random().nextInt(response.results!.length)];

      setState(() {
        isAdInit = true;
      });

      // This line will hide the first ad after 10 seconds or the duration set in the dashboard
      if(ad.getType != AdModel.adTypeVideo){
        _hideMyAd(ad.getPresentationDuration ?? 10,ad);
      }

      // This line will show an ad every 10 minutes
      _showAdPeriodically();

    }
  }

  _hideMyAd(int seconds,AdModel ad) {
    Future.delayed( Duration(seconds: seconds), () {
      setState(() {
        isAdInit = false;
      });
    });
  }

  _optOutAd(AdModel ad){
    setState(() {
      isAdInit = false;
    });
  }

  _showAdPeriodically(){
    _timer = Timer.periodic(const Duration(minutes: 5,), (timer) {

      if(liveEnded){
        timer.cancel();
      } else {
        ad = adsList[Random().nextInt(adsList.length)];

        setState(() {
          isAdInit = true;
        });

        if(ad.getType != AdModel.adTypeVideo){
          _hideMyAd(ad.getPresentationDuration ?? 10,ad);
        }
      }

    });
  }

  addUserToRoomList({required int seatIndex, required bool canTalk}) async {
    QueryBuilder<AudioChatUsersModel> queryBuilder =
    QueryBuilder<AudioChatUsersModel>(AudioChatUsersModel());
    queryBuilder.whereEqualTo(AudioChatUsersModel.keySeatIndex, seatIndex);
    queryBuilder.whereEqualTo(AudioChatUsersModel.keyLiveStreamingId,
        widget.mLiveStreamingModel!.objectId!);

    ParseResponse response = await queryBuilder.query();
    if (response.success && response.results != null) {
      AudioChatUsersModel audioChatUser = response.results!.first;

      audioChatUser.setLetTheRoom = false;
      audioChatUser.setCanUserTalk = canTalk;
      audioChatUser.setJoinedUser = widget.currentUser;
      audioChatUser.setJoinedUserId = widget.currentUser.objectId!;
      audioChatUser.setJoinedUserUid = widget.currentUser.getUid!;

      audioChatUser.save();
    }
  }

  checkCoHostPresenceBeforeAdd({required int seatIndex}) async {
    bool canTalk = false;
    QueryBuilder<AudioChatUsersModel> queryBuilder =
    QueryBuilder<AudioChatUsersModel>(AudioChatUsersModel());

    queryBuilder.whereEqualTo(
        AudioChatUsersModel.keyJoinedUserId, widget.currentUser.objectId);

    queryBuilder.whereEqualTo(AudioChatUsersModel.keyLiveStreamingId,
        widget.mLiveStreamingModel!.objectId!);

    queryBuilder.whereEqualTo(
        AudioChatUsersModel.keyJoinedUserUID, widget.currentUser.getUid);

    ParseResponse response = await queryBuilder.query();

    if (response.success && response.results != null) {
      AudioChatUsersModel audioChatUser = response.results!.first;

      canTalk = audioChatUser.getCanUserTalk!;

      audioChatUser.removeJoinedUser();
      audioChatUser.removeJoinedUserId();
      audioChatUser.removeJoinedUserUid();
      audioChatUser.setCanUserTalk = false;
      ParseResponse responseFind = await audioChatUser.save();

      if (responseFind.success) {
        addUserToRoomList(
          seatIndex: seatIndex,
          canTalk: canTalk,
        );
      }
    } else {
      addUserToRoomList(
        seatIndex: seatIndex,
        canTalk: canTalk,
      );
    }
  }

  leaveRoomChair() async {
    QueryBuilder<AudioChatUsersModel> queryBuilder =
    QueryBuilder<AudioChatUsersModel>(AudioChatUsersModel());

    queryBuilder.whereEqualTo(
        AudioChatUsersModel.keyJoinedUserId, widget.currentUser.objectId);

    queryBuilder.whereEqualTo(AudioChatUsersModel.keyLiveStreamingId,
        widget.mLiveStreamingModel!.objectId!);

    queryBuilder.whereEqualTo(
        AudioChatUsersModel.keyJoinedUserUID, widget.currentUser.getUid);

    ParseResponse response = await queryBuilder.query();

    if (response.success && response.results != null) {
      AudioChatUsersModel audioChatUser = response.results!.first;
      audioChatUser.removeJoinedUser();
      audioChatUser.removeJoinedUserId();
      audioChatUser.removeJoinedUserUid();
      audioChatUser.setCanUserTalk = false;
      audioChatUser.save();
    }
  }

  onViewerLeave() async {
    QueryBuilder<LiveViewersModel> queryLiveViewers =
    QueryBuilder<LiveViewersModel>(LiveViewersModel());

    queryLiveViewers.whereEqualTo(
        LiveViewersModel.keyAuthor, widget.currentUser);
    queryLiveViewers.whereEqualTo(
        LiveViewersModel.keyAuthorId, widget.currentUser.objectId);

    queryLiveViewers.whereEqualTo(
        LiveViewersModel.keyLiveId, liveStreamingModel.objectId!);

    ParseResponse parseResponse = await queryLiveViewers.query();
    if (parseResponse.success) {
      if (parseResponse.result != null) {
        LiveViewersModel liveViewers =
        parseResponse.results!.first! as LiveViewersModel;

        liveViewers.setWatching = false;
        await liveViewers.save();
      }
    }
  }

  addOrUpdateLiveViewers() async {
    QueryBuilder<LiveViewersModel> queryLiveViewers =
    QueryBuilder<LiveViewersModel>(LiveViewersModel());

    queryLiveViewers.whereEqualTo(
        LiveViewersModel.keyAuthor, widget.currentUser);
    queryLiveViewers.whereEqualTo(
        LiveViewersModel.keyAuthorId, widget.currentUser.objectId);

    queryLiveViewers.whereEqualTo(
        LiveViewersModel.keyLiveId, liveStreamingModel.objectId!);

    ParseResponse parseResponse = await queryLiveViewers.query();
    if (parseResponse.success) {
      if (parseResponse.results != null) {
        LiveViewersModel liveViewers =
        parseResponse.results!.first! as LiveViewersModel;

        liveViewers.setWatching = true;

        await liveViewers.save();
      } else {
        LiveViewersModel liveViewersModel = LiveViewersModel();

        liveViewersModel.setAuthor = widget.currentUser;
        liveViewersModel.setAuthorId = widget.currentUser.objectId!;

        liveViewersModel.setWatching = true;

        liveViewersModel.setLiveAuthorId =
        widget.mLiveStreamingModel!.getAuthorId!;
        liveViewersModel.setLiveId = liveStreamingModel.objectId!;

        await liveViewersModel.save();
      }
    }
  }

  removeUserFromChair({required AudioChatUsersModel audioChat}) async {

    if(isBroadcaster){
      // muteRemoteUser(audioChat.getJoinedUser!);
      audioChat.setIsAudioEnabled = false;
      audioChat.save();
    }

    QueryBuilder<AudioChatUsersModel> queryBuilder =
    QueryBuilder<AudioChatUsersModel>(AudioChatUsersModel());

    queryBuilder.whereEqualTo(
        AudioChatUsersModel.keyJoinedUserId, audioChat.getJoinedUserId);

    queryBuilder.whereEqualTo(AudioChatUsersModel.keyLiveStreamingId,
        widget.mLiveStreamingModel!.objectId!);

    queryBuilder.whereEqualTo(
        AudioChatUsersModel.keyJoinedUserUID, audioChat.getJoinedUserUid);

    ParseResponse response = await queryBuilder.query();

    if (response.success && response.results != null) {
      AudioChatUsersModel audioChatUser = response.results!.first;
      audioChatUser.removeJoinedUser();
      audioChatUser.removeJoinedUserId();
      audioChatUser.removeJoinedUserUid();
      audioChatUser.setCanUserTalk = false;
      audioChatUser.save();
    }
  }

  removeUserFromLive({required UserModel? user}) async {
    QueryBuilder<AudioChatUsersModel> queryBuilder =
    QueryBuilder<AudioChatUsersModel>(AudioChatUsersModel());

    queryBuilder.whereEqualTo(
        AudioChatUsersModel.keyJoinedUserId, user!.objectId);
    queryBuilder.whereEqualTo(
        AudioChatUsersModel.keyJoinedUserUID, user.getUid);
    queryBuilder.whereEqualTo(AudioChatUsersModel.keyLeftRoom, false);
    queryBuilder.whereEqualTo(AudioChatUsersModel.keyLiveStreamingId,
        widget.mLiveStreamingModel!.objectId);

    ParseResponse response = await queryBuilder.query();
    if (response.success && response.results != null) {
      AudioChatUsersModel audioChatUsers = response.results!.first;

      audioChatUsers.removeJoinedUser();
      audioChatUsers.removeJoinedUserId();
      audioChatUsers.removeJoinedUserUid();
      audioChatUsers.setCanUserTalk = false;
      audioChatUsers.save();
    }
  }

  startTimerToEndLive(BuildContext context, int seconds) {
    Future.delayed(Duration(seconds: seconds), () {
      if (!isLiveJoined()) {
        if (isBroadcaster) {
          MainHelper.showDialogLivEend(
            context: context,
            dismiss: false,
            title: 'live_streaming.cannot_stream'.tr(),
            confirmButtonText: 'live_streaming.finish_live'.tr(),
            message: 'live_streaming.cannot_stream_ask'.tr(),
            onPressed: () {
              //MainHelper.goToPageWithClear(context, HomeScreen(userModel: currentUser)),
              MainHelper.goBackToPreviousPage(context);
              MainHelper.goBackToPreviousPage(context);
              //_onCallEnd(context),
            },
          );
        } else {
          setState(() {
            liveEnded = true;
          });
          _stopWatchTimer.onExecute.add(StopWatchExecute.reset);
          liveStreamingModel.setStreaming = false;
          liveStreamingModel.save();
        }
      }
    });
  }

  startTimerToConnectLive(BuildContext context, int seconds) {
    Future.delayed(Duration(seconds: seconds), () {
      /*if (!liveJoined) {
        MainHelper.showAppNotification(
          context: context,
          title: "can_not_try".tr(),
        );
        MainHelper.goBackToPreviousPage(context);
      }*/

      if (!liveJoined) {
        final snackBar = SnackBar(
          backgroundColor: MainHelper.isDarkModeNoContext()
              ? kContentColorLightTheme
              : kContentColorDarkTheme,
          content: Text(widget.isBroadcaster
              ? "can_not_try".tr()
              : "live_streaming.something_wrong".tr(),
            style: TextStyle(
              color: MainHelper.isDarkModeNoContext()
                  ? kContentColorDarkTheme
                  : kContentColorLightTheme,
            ),
          ),
        );

        MainHelper.showAppNotificationAdvanced(context: context,
          message: "live_streaming.something_wrong".tr(),);
        // ScaffoldMessenger.of(context).showSnackBar(snackBar);
        MainHelper.goBackToPreviousPage(context);
      }
    });
  }

  @override
  void initState() {
    setupControlAudioChatUsersLiveQuery();

    keyboardVisibilityController.onChange.listen((bool visible) {
      if (!visible) {
        setState(() {
          _showChat = false;
        });
        MainHelper.removeFocusOnTextField(context);
      }
    });

    if (widget.mLiveStreamingModel != null) {
      liveStreamingModel = widget.mLiveStreamingModel!;
      liveMessageObjectId = liveStreamingModel.objectId!;
    }

    isBroadcaster = widget.isBroadcaster;
    isUserInvited = widget.isUserInvited;

    liveEndAlerted = false;

    if(isBroadcaster){
      setState(() {
        muted = false;
      });
    }

    if (!isBroadcaster) {
      setState(() {
        mUserDiamonds = widget.mUser!.getPointsTotal.toString();
      });

      Future.delayed(const Duration(seconds: 1), () {
        setState(() {
          viewersLast = liveStreamingModel.getViewersId!;
        });
      });
    }
    initializeAgora();

    _stopWatchTimer.onExecute.add(StopWatchExecute.start);

    _animationController = AnimationController.unbounded(vsync: this);

    Wakelock.enable();
    _secureScreen(true);

    player = AudioPlayer();

    super.initState();
  }

  @override
  void dispose() {
    Wakelock.disable();
    // clear users
    _users.clear();
    // destroy sdk and leave channel
    _engine.destroy();

    _userMap.clear();

    if (subscription != null) {
      liveQuery.client.unSubscribe(subscription!);
    }

    if (audioChatSubscription != null) {
      liveQuery.client.unSubscribe(audioChatSubscription!);
    }

    textEditingController.dispose();

    _secureScreen(false);
    player.dispose();

    super.dispose();
  }

  bool _showChat = false;
  bool visibleKeyBoard = false;
  bool visibleAudianceKeyBoard = false;

  void showChatState() {
    setState(() {
      _showChat = !_showChat;
    });
  }

  String liveTitle = "audio_chat.audio_chat".tr();

  Future<void> initializeAgora() async {
    startTimerToConnectLive(context, 10);

    await _initAgoraRtcEngine();

    if (!isBroadcaster &&
        widget.currentUser.getFollowing!.contains(widget.mUser!.objectId)) {
      following = true;
    }

    _engine.setEventHandler(RtcEngineEventHandler(
      rtmpStreamingEvent: (string, rtmpEvent) {
        if (kDebugMode) {
          print('AgoraLive rtmpStreamingEvent: $string, event: $rtmpEvent');
        }
      },
      joinChannelSuccess: (channel, uid, elapsed) {
        // This line loads all ads

        if(!widget.isBroadcaster){
          // This line loads all ads
          _getAllVideoAndFullImageAds();
        }

        setState(() {
          startTimerToEndLive(context, 5);

          _localUid = uid;
          _userMap.addAll({uid: User(uid, false)});

          if (isBroadcaster && uid == widget.currentUser.getUid) {
            if (kDebugMode) {
              print(
                'AgoraLive isBroadcaster: $channel, uid: $uid,  elapsed $elapsed');
            }
          }
        });
      },
      audioVolumeIndication: (volumeInfo, v) {

        // ignore: avoid_function_literals_in_foreach_calls
        volumeInfo.forEach((speaker) {
          //detecting speaking person whose volume more than 5
          if (speaker.volume > 5) {
            try {
              _userMap.forEach((key, value) {
                //Highlighting local user
                //In this callback, the local user is represented by an uid of 0.
                if ((_localUid?.compareTo(key) == 0) && (speaker.uid == 0)) {
                  setState(() {
                    _userMap.update(key, (value) => User(key, true));
                  });
                }

                //Highlighting remote user
                else if (key.compareTo(speaker.uid) == 0) {
                  setState(() {
                    _userMap.update(key, (value) => User(key, true));
                  });
                } else {
                  setState(() {
                    _userMap.update(key, (value) => User(key, false));
                  });
                }
              });
            } catch (error) {
              if (kDebugMode) {
                print('Error:${error.toString()}');
              }
            }
          }
        });


      },
      firstRemoteAudioFrame: (uid, width) {
        if (kDebugMode) {
          print('AgoraLive firstRemoteAudioFrame: $uid $width');
        }
      },
      firstLocalAudioFrame: (width) {
        if (kDebugMode) {
          print('AgoraLive firstLocalAudioFrame: $width');
        }

        if (isBroadcaster && !liveJoined) {
          createLive(liveStreamingModel);

          setState(() {
            liveJoined = true;
          });
        }
      },
      error: (ErrorCode errorCode) {
        if (kDebugMode) {
          print('AgoraLive error $errorCode');
        }

        // JoinChannelRejected
        if (errorCode == ErrorCode.JoinChannelRejected) {
          _engine.leaveChannel();
          MainHelper.goToPageWithClear(
              context,
              HomePage(
                currentUser: widget.currentUser,
                //preferences: null,
              ));
        }
      },
      leaveChannel: (stats) {
        setState(() {
          if (kDebugMode) {
            print('AgoraLive onLeaveChannel');
          }
          _userMap.clear();
          _users.clear();
        });
      },
      userJoined: (uid, elapsed) {
        setState(() {
          _users.add(uid);
          _userMap.addAll({uid: User(uid, false)});
          liveJoined = true;
          joinedLiveUsers.add(uid);
        });

        if (kDebugMode) {
          print('AgoraLive userJoined: $uid');
        }
        updateViewers(uid, widget.currentUser.objectId!);
      },
      userOffline: (uid, elapsed) {
        if (!isBroadcaster) {
          setState(() {
            if (kDebugMode) {
              print('AgoraLive userOffline: $uid');
            }
            _users.remove(uid);
            _userMap.remove(uid);

            if (uid == widget.mUser!.getUid) {
              liveEnded = true;
              liveJoined = false;
            }
          });
        }
      },
    ));
  }

  Future<void> _initAgoraRtcEngine() async {
    // Create RTC client instance

    RtcEngineContext context = RtcEngineContext(
        parseConfig.parseConfig[ParseConfigParams.agoraAppId]);
    _engine = await RtcEngine.createWithContext(context);

    if (isBroadcaster) {
      await _engine.enableAudio();
    } else {
      addOrUpdateLiveViewers();
      _engine.muteLocalAudioStream(true);
    }

    await _engine.setChannelProfile(ChannelProfile.LiveBroadcasting);

    await _engine.setClientRole(ClientRole.Broadcaster);
    await _engine.enableAudioVolumeIndication(250, 3, true);

    await _engine.joinChannel(
      null,
      widget.channelName,
      widget.currentUser.objectId!,
      widget.currentUser.getUid!,
    );

    if (kDebugMode) {
      print('AgoraLive Broadcaster');
    }
  }

  Widget countViewers() {
    QueryBuilder<LiveViewersModel> query =
    QueryBuilder<LiveViewersModel>(LiveViewersModel());

    query.whereEqualTo(
        LiveViewersModel.keyLiveId, widget.mLiveStreamingModel!.objectId);
    query.whereEqualTo(LiveViewersModel.keyWatching, true);
    query.whereEqualTo(LiveViewersModel.keyLiveAuthorId,
        widget.mLiveStreamingModel!.getAuthorId);

    var viewers = [];
    int? indexToRemove;

    return ParseLiveListWidget<LiveViewersModel>(
      query: query,
      scrollController: _scrollController,
      reverse: false,
      lazyLoading: false,
      shrinkWrap: true,
      scrollDirection: Axis.vertical,
      duration: const Duration(milliseconds: 200),
      childBuilder: (BuildContext context,
          ParseLiveListElementSnapshot<LiveViewersModel> snapshot) {
        if (snapshot.failed) {
          return showViewersCount(amountText: "${viewers.length}");
        }

        if (snapshot.hasData) {
          LiveViewersModel liveViewer = snapshot.loadedData!;

          if (!viewers.contains(liveViewer.getAuthorId)) {
            if (liveViewer.getWatching!) {
              viewers.add(liveViewer.getAuthorId);

              WidgetsBinding.instance.addPostFrameCallback((_) async {
                return await _scrollController.animateTo(
                    _scrollController.position.maxScrollExtent,
                    duration: const Duration(milliseconds: 5),
                    curve: Curves.easeInOut);
              });
            }
          } else {
            if (!liveViewer.getWatching!) {
              for (int i = 0; i < viewers.length; i++) {
                if (viewers[i] == liveViewer.getAuthorId) {
                  indexToRemove = i;
                }
              }

              viewers.removeAt(indexToRemove!);
            }
          }

          return showViewersCount(
              amountText: MainHelper.convertToK(viewers.length));
        } else {
          return showViewersCount(amountText: "${viewers.length}");
        }
      },
      listLoadingElement: showViewersCount(amountText: "${viewers.length}"),
      queryEmptyElement: showViewersCount(amountText: "${viewers.length}"),
    );
  }

  Widget showViewersCount({required String amountText}) {
    return TextWithTap(
      amountText,
      color: Colors.white,
      fontSize: 9,
      marginLeft: 3,
    );
  }

  bool selected = false;

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return PopScope(
      canPop: false,
      child: GestureDetector(
        onTap: () {
          showChatState();
          MainHelper.removeFocusOnTextField(context);
          setState(() {
            _showChat = false;
          });
        },
        child: Stack(
          children: [
            Scaffold(
              backgroundColor: kTransparentColor,
              extendBody: true,
              extendBodyBehindAppBar: true,
              resizeToAvoidBottomInset: false,
              appBar: AppBar(
                automaticallyImplyLeading: false,
                backgroundColor: kTransparentColor,
                leadingWidth: 0,
                title: Visibility(
                  visible: isLiveJoined() && !liveEnded,
                  child: Row(
                    children: [
                      ContainerCorner(
                        height: 30,
                        borderRadius: 50,
                        color: Colors.black.withOpacity(0.5),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ContainerCorner(
                                  marginRight: 5,
                                  color: Colors.black.withOpacity(0.5),
                                  borderRadius: 50,
                                  height: 27,
                                  width: 27,
                                  child: ActionsHelper.polygonAvatarWidget(
                                    currentUser:widget.mLiveStreamingModel!.getAuthor!,
                                    fontSize: 16
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ContainerCorner(
                                      width: 65,
                                      child: TextScroll(
                                        widget.mLiveStreamingModel!.getAuthor!
                                            .getFullName!,
                                        mode: TextScrollMode.endless,
                                        velocity: const Velocity(
                                            pixelsPerSecond: Offset(30, 0)),
                                        delayBefore: const Duration(seconds: 1),
                                        pauseBetween: const Duration(milliseconds: 150),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                        ),
                                        textAlign: TextAlign.left,
                                        selectable: true,
                                        intervalSpaces: 5,
                                        numberOfReps: 9999,
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.person,
                                          color: Colors.white,
                                          size: 10,
                                        ),
                                        Flexible(
                                          child: ContainerCorner(
                                            width: 30,
                                            height: 12,
                                            borderWidth: 0,
                                            marginLeft: 3,
                                            marginBottom: 1,
                                            child: countViewers(),
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                )
                              ],
                            ),
                            Visibility(
                              visible: !isBroadcaster,
                              child: ContainerCorner(
                                marginLeft: 15,
                                marginRight: 6,
                                color:
                                following ? Colors.blueAccent : kPrimaryColor,
                                borderRadius: 50,
                                height: 23,
                                width: 23,
                                onTap: () {
                                  if (!following) {
                                    followOrUnfollow();
                                    sendMessage(LiveMessagesModel.messageTypeFollow,
                                        "", widget.currentUser);
                                  }
                                },
                                child: ContainerCorner(
                                    color: kTransparentColor,
                                    marginAll: 5,
                                    height: 23,
                                    width: 23,
                                    child: Center(
                                      child: Icon(
                                        following
                                            ? Icons.done
                                            : Icons.person_add_alt,
                                        color: Colors.white,
                                        size: 12,
                                      ),
                                    )),
                              ),
                            ),
                            ContainerCorner(
                              marginLeft: isBroadcaster ? 15 : 3,
                              marginRight: 6,
                              color: Colors.white,
                              borderRadius: 50,
                              height: 23,
                              width: 23,
                              child: Padding(
                                padding: const EdgeInsets.all(3.0),
                                child: Lottie.asset(
                                    "assets/loties/ic_live_animation.json"),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ContainerCorner(
                          width: size.width / 3.3,
                          marginLeft: 5,
                          height: 36,
                          child: getTopGifters(),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  Visibility(
                    visible: isLiveJoined() && !liveEnded,
                    child: ContainerCorner(
                      height: 35,
                      width: 35,
                      borderRadius: 50,
                      marginTop: 10,
                      marginBottom: 10,
                      color: Colors.black.withOpacity(0.5),
                      onTap: () => openBottomSheet(_showListOfViewers()),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: SvgPicture.asset("assets/svg/ic_users_online.svg"),
                      ),
                    ),
                  ),
                  Visibility(
                    visible: isLiveJoined() && !liveEnded,
                    child: IconButton(
                      onPressed: () => closeAlert(),
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white,
                        weight: 900,
                      ),
                    ),
                  ),
                ],
              ),
              body: ContainerCorner(
                marginBottom: 0,
                borderWidth: 0,
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      Stack(
                        alignment: AlignmentDirectional.center,
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Visibility(
                                visible: isLiveJoined() && !liveEnded,
                                child: _getRenderViews(),
                              ),
                              Visibility(
                                visible: !isLiveJoined(),
                                child: getLoadingScreen(),
                              ),
                            ],
                          ),
                          Visibility(
                            visible: liveGiftReceivedUrl.isNotEmpty,
                            child: Lottie.network(
                              liveGiftReceivedUrl,
                              width: size.width / 1.3,
                              height: size.width / 1.3,
                              animate: true,
                              repeat: true,
                            ),
                          ),
                          Visibility(
                            visible: showMutedNotice,
                            child: ContainerCorner(
                              borderRadius: 4,
                              color: Colors.white.withOpacity(0.5),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(15.0),
                                    child: Icon(
                                      Icons.mic_off,
                                      color: Colors.red,
                                      size: size.width / 4,
                                    ),
                                  ),
                                  TextWithTap(
                                    "audio_chat.muted_by_host".tr(),
                                    color: Colors.white,
                                    fontSize: 10,
                                    marginLeft: 5,
                                    marginRight: 5,
                                    marginTop: 5,
                                    marginBottom: 5,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Visibility(
                            visible: showUnMutedNotice,
                            child: ContainerCorner(
                              borderRadius: 4,
                              color: Colors.white.withOpacity(0.5),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(15.0),
                                    child: Icon(
                                      Icons.mic,
                                      color: Colors.green,
                                      size: size.width / 4,
                                    ),
                                  ),
                                  TextWithTap(
                                    "audio_chat.enabled_by_host".tr(),
                                    color: Colors.white,
                                    fontSize: 10,
                                    marginLeft: 5,
                                    marginRight: 5,
                                    marginTop: 5,
                                    marginBottom: 5,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_showChat)
                            Align(
                                alignment: Alignment.bottomCenter,
                                child: chatInputField()),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              floatingActionButton: Visibility(
                visible: !isBroadcaster &&
                    isLiveJoined() &&
                    showUAudianceMicToggler,
                child: SafeArea(
                  child: ContainerCorner(
                    height: 40,
                    width: 40,
                    color: Colors.white,
                    borderRadius: 50,
                    onTap: () async {
                      if (muted) {
                        await selfEnableAudio();
                        _onToggleMute();
                      } else {
                        await selfMute();
                        _onToggleMute();
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(5.0),
                      child: Icon(
                        !muted ? Icons.mic : Icons.mic_off,
                        color: !muted ? Colors.green : Colors.red,
                      ),
                    ),
                  ),
                ),
              ),
              bottomNavigationBar: Visibility(
                visible: !liveEnded && isLiveJoined(),
                child: ContainerCorner(
                  borderWidth: 0,
                  width: size.width,
                  marginBottom: 20,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ContainerCorner(
                        height: 35,
                        width: 35,
                        borderWidth: 0,
                        borderRadius: 50,
                        marginLeft: 15,
                        color: Colors.white,
                        onTap: () {
                          chatTextFieldFocusNode.requestFocus();
                          showChatState();
                          setState(() {
                            visibleAudianceKeyBoard = true;
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(3.0),
                          child: Lottie.asset(
                            "assets/loties/ic_comment.json",
                            repeat: false,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          ContainerCorner(
                            height: 35,
                            width: 35,
                            borderWidth: 0,
                            borderRadius: 50,
                            marginRight: 15,
                            color: Colors.white,
                            onTap: () => openSettingsSheet(),
                            child: Padding(
                              padding: const EdgeInsets.all(5.0),
                              child:
                              Lottie.asset("assets/loties/ic_menu_grid.json"),
                            ),
                          ),
                          Visibility(
                            visible: !isBroadcaster,
                            child: ContainerCorner(
                              height: 35,
                              width: 35,
                              borderWidth: 0,
                              borderRadius: 50,
                              marginRight: 15,
                              color: Colors.white,
                              onTap: () {
                                CoinsFlowPayment(
                                  context: context,
                                  currentUser: widget.currentUser,
                                  onCoinsPurchased: (coins) {
                                    if (kDebugMode) {
                                      print(
                                        "onCoinsPurchased: $coins new: ${widget.currentUser.getCredits}");
                                    }
                                  },
                                  onGiftSelected: (gift) {
                                    if (kDebugMode) {
                                      print("onGiftSelected called ${gift.getCoins}");
                                    }

                                    sendGift(
                                      giftsModel: gift,
                                      receiver:
                                      widget.mLiveStreamingModel!.getAuthor!,
                                    );

                                    MainHelper.hideLoadingDialog(context);

                                    //MainHelper.goBackToPreviousPage(context);
                                    /*MainHelper.showAppNotificationAdvanced(
                                      context: context,
                                      user: widget.currentUser,
                                      title: "live_streaming.gift_sent_title".tr(),
                                      message:
                                      "live_streaming.gift_sent_explain".tr(
                                        namedArgs: {
                                          "name": widget.mUser!.getFirstName!
                                        },
                                      ),
                                      isError: false,
                                    );*/
                                  },
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(3.0),
                                child: Lottie.asset("assets/loties/ic_gift.json"),
                              ),
                            ),
                          ),
                          Visibility(
                            visible: false,// isBroadcaster,
                            child: ContainerCorner(
                              height: 35,
                              width: 35,
                              borderWidth: 0,
                              borderRadius: 50,
                              marginRight: 15,
                              color: Colors.white,
                              onTap: () {
                                _onToggleMute();
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(6.0),
                                child: muted
                                    ? const Icon(Icons.mic_off, color: Colors.red)
                                    : Lottie.asset(
                                    "assets/loties/ic_activated_mic.json"),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Visibility( // This widget shows the ads
              visible: isAdInit && isLiveJoined(),
              child: ad.getType == AdModel.adTypeVideo
                  ? VideoAd(
                    ad: ad,
                    onVideoEnd: () => _hideMyAd(0, ad),
                    onOptOut: () => _optOutAd(ad),)
                  : FullImageAd(ad: ad,onOptOut: () => _optOutAd(ad),),
            ),
          ],
        ),
      ),
    );
  }

  var basicOptionsCaption = [
    "audio_chat.message_".tr(),
    "audio_chat.sound_".tr(),
    "audio_chat.share_".tr(),
    "audio_chat.report_".tr(),
  ];

  var basicOptionsIcons = [
    "assets/svg/ic_reward.svg",
    "assets/svg/ic_rank.svg",
    "assets/svg/ic_store.svg",
    "assets/svg/ic_invite.svg",
  ];

  var playStyleOptionsCaption = [
    "audio_chat.rewards_".tr(),
    "audio_chat.store_".tr(),
    "audio_chat.vip_".tr(),
    "audio_chat.guardian_".tr()
  ];

  var playStyleOptionsIcons = [
    "assets/svg/ic_medal.svg",
    "assets/svg/ic_medal.svg",
    "assets/svg/ic_fans_club.svg",
    "assets/svg/ic_fans_club.svg"
  ];

  Widget options({required String caption, required String iconURL}) {
    Size size = MediaQuery.of(context).size;
    return ContainerCorner(
      marginTop: 5,
      marginBottom: 15,
      marginLeft: size.width / 13,
      marginRight: size.width / 20,
      child: Column(
        children: [
          SvgPicture.asset(
            iconURL,
            width: size.width / 13,
            height: size.width / 13,
            //color: kTra,
          ),
          TextWithTap(
            caption,
            marginTop: 10,
            color: Colors.white.withOpacity(0.7),
            fontSize: size.width / 38,
          ),
        ],
      ),
    );
  }

  void openSettingsSheet() async {
    showModalBottomSheet(
        context: (context),
        isScrollControlled: true,
        backgroundColor: Colors.white.withOpacity(0.01),
        enableDrag: true,
        isDismissible: true,
        builder: (context) {
          return _showSettingsSheet();
        });
  }

  Widget _showSettingsSheet() {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: ContainerCorner(
        color: Colors.white.withOpacity(0.01),
        child: DraggableScrollableSheet(
          initialChildSize: 0.4,
          minChildSize: 0.1,
          maxChildSize: 1.0,
          builder: (_, controller) {
            return StatefulBuilder(builder: (context, setState) {
              Size size = MediaQuery.of(context).size;
              return ContainerCorner(
                radiusTopRight: 20,
                radiusTopLeft: 20,
                color: Colors.black.withOpacity(0.8),
                child: Scaffold(
                  backgroundColor: kTransparentColor,
                  appBar: AppBar(
                    leadingWidth: size.width / 2,
                    automaticallyImplyLeading: false,
                    backgroundColor: kTransparentColor,
                    leading: TextWithTap(
                      "audio_chat.basic_tools".tr(),
                      color: Colors.white,
                      fontSize: 10,
                      marginLeft: 20,
                      marginTop: 10,
                    ),
                  ),
                  body: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(
                            basicOptionsCaption.length,
                                (index) => options(
                                caption: basicOptionsCaption[index],
                                iconURL: basicOptionsIcons[index]),
                          ),
                        ),
                        TextWithTap(
                          "audio_chat.playstyle_".tr(),
                          color: Colors.white,
                          marginTop: 5,
                          marginBottom: 5,
                          fontSize: 10,
                          marginLeft: 20,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(
                            basicOptionsCaption.length,
                                (index) => options(
                                caption: playStyleOptionsCaption[index],
                                iconURL: playStyleOptionsIcons[index]),
                          ),
                        ),
                      ],
                    ),
                  ),
                  //bottomNavigationBar: SafeArea(child: builderFooter(selectedBank: selectedBank)),
                ),
              );
            });
          },
        ),
      ),
    );
  }

  bool isLiveJoined() {
    if (liveJoined) {
      return true;
    } else {
      return false;
    }
  }

  bool visibleToolbar() {
    if (isBroadcaster) {
      return true;
    } else if (!isBroadcaster && liveEnded) {
      return false;
    } else {
      return false;
    }
  }

  requestLive() {
    sendMessage(LiveMessagesModel.messageTypeCoHost, "", widget.currentUser);
  }

  closeAlert() {
    if (!isBroadcaster) {
      saveLiveUpdate();
    } else {
      if (liveJoined == false && liveEnded == true) {
        MainHelper.goToPageWithClear(
            context,
            HomePage(
              currentUser: widget.currentUser,
              //preferences: widget.preferences,
            ));
      } else {
        MainHelper.showDialogLivEend(
          context: context,
          title: 'live_streaming.live_'.tr(),
          confirmButtonText: 'live_streaming.finish_live'.tr(),
          message: 'live_streaming.finish_live_ask'.tr(),
          onPressed: () {
            // context.read<CallsProvider>().setUserBusy(false);
            MainHelper.goBackToPreviousPage(context);
            _onCallEnd(context);
          },
        );
      }
    }
  }

  closeAdminAlert() {
    MainHelper.showAppNotificationAdvanced(
      context: context,
      title: 'live_streaming.live_admin_terminated'.tr(),
      message: 'live_streaming.live_admin_terminated_explain'.tr(),
    );

    _onCallEnd(context);
    Future.delayed(const Duration(seconds: 2), () {
      MainHelper.goToNavigatorScreen(
        context,
        HomePage(
          currentUser: widget.currentUser,
          //preferences: widget.preferences,
        ),
        back: false,
        finish: true,
      );
    });
  }

  var usersToPanel = [];

  _getAllUsers() {
    QueryBuilder<AudioChatUsersModel> query =
    QueryBuilder<AudioChatUsersModel>(AudioChatUsersModel());

    query.includeObject([
      AudioChatUsersModel.keyJoinedUser,
      AudioChatUsersModel.keyLiveStreaming,
    ]);

    query.whereEqualTo(AudioChatUsersModel.keyLiveStreamingId,
        widget.mLiveStreamingModel!.objectId);
    query.whereEqualTo(AudioChatUsersModel.keyLeftRoom, false);
    query.orderByAscending(AudioChatUsersModel.keySeatIndex);

    return ParseLiveGridWidget<AudioChatUsersModel>(
      query: query,
      reverse: false,
      lazyLoading: false,
      crossAxisCount: 3,
      crossAxisSpacing: 0,
      scrollPhysics: const NeverScrollableScrollPhysics(),
      primary: false,
      mainAxisSpacing: 0,
      scrollDirection: Axis.vertical,
      shrinkWrap: true,
      duration: const Duration(milliseconds: 200),
      animationController: _animationController,
      childAspectRatio: 1.1,
      listeningIncludes: const [
        AudioChatUsersModel.keyJoinedUser,
        AudioChatUsersModel.keyLiveStreaming,
      ],
      listenOnAllSubItems: true,
      childBuilder: (BuildContext context,
          ParseLiveListElementSnapshot<AudioChatUsersModel> snapshot) {
        if (snapshot.hasData) {
          AudioChatUsersModel joinedUser = snapshot.loadedData!;

          if(joinedUser.getJoinedUserId == widget.currentUser.objectId){
            currentUserAudioChat = joinedUser;
          }

          return userDetails(
            index: joinedUser.getSeatIndex!,
            filled: joinedUser.getJoinedUser != null,
            user: joinedUser.getJoinedUser,
            canTalk: joinedUser.getCanUserTalk!,
            audioChatUsersModel: joinedUser,
          );
        } else {
          return Container();
        }
      },
      queryEmptyElement: Container(),
      gridLoadingElement: Container(),
    );
  }

  Widget _getRenderViews() {
    Size size = MediaQuery.of(context).size;

    return ContainerCorner(
      width: size.width,
      height: size.height,
      borderWidth: 0,
      child: Stack(
        children: [
          ContainerCorner(
            height: size.height,
            width: size.width,
            borderWidth: 0,
            imageDecoration: "assets/images/app_bg.png",
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                flex: 3,
                child: ContainerCorner(
                  width: size.width,
                  borderWidth: 0,
                  color: kTransparentColor,
                  child: _getAllUsers(),
                ),
              ),
              ContainerCorner(
                width: size.width,
                borderWidth: 0,
                color: kTransparentColor,
                marginBottom: 50,
                child: liveMessages(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  givePermissionToUser({required AudioChatUsersModel audioChatUsersModel}) async{
    audioChatUsersModel.setCanUserTalk = true;
    audioChatUsersModel.setIsAudioEnabled = true;
    ParseResponse response = await audioChatUsersModel.save();

    if(response.success && response.results != null) {
      // unMuteRemoteUser(audioChatUsersModel.getJoinedUser!);
    }else{
      MainHelper.showAppNotificationAdvanced(
        title: "audio_chat.failed_to_allow_title".tr(),
        message: "audio_chat.failed_to_allow_explain".tr(),
        context: context,
      );
    }
  }

  denyPermissionToUser({required AudioChatUsersModel audioChatUsersModel}) async{
    audioChatUsersModel.setCanUserTalk = false;
    audioChatUsersModel.removeJoinedUser();
    audioChatUsersModel.removeJoinedUserId();
    audioChatUsersModel.removeJoinedUserUid();

    ParseResponse response = await audioChatUsersModel.save();

    if(response.success && response.results != null) {
      muteRemoteUser(audioChatUsersModel.getJoinedUser!);
    }else{
      MainHelper.showAppNotificationAdvanced(
        title: "audio_chat.error_denying_title".tr(),
        message: "audio_chat.failed_to_allow_explain".tr(),
        context: context,
      );
    }
  }

  Widget userDetails({
    UserModel? user,
    required int index,
    required bool filled,
    required bool canTalk,
    required AudioChatUsersModel audioChatUsersModel,
  }) {
    Size size = MediaQuery.of(context).size;
    if (user == null) {
      return ContainerCorner(
        color: isPar(index)
            ? Colors.white.withOpacity(0.1)
            : Colors.black.withOpacity(0.2),
        onTap: () {
          if (!isBroadcaster) {
            checkCoHostPresenceBeforeAdd(seatIndex: index);
          }
        },
        borderWidth: 0,
        child: Column(
          children: [
            Row(
              children: [
                ContainerCorner(
                  height: 15,
                  width: 20,
                  radiusBottomRight: 10,
                  borderWidth: 0,
                  color: Colors.black.withOpacity(0.5),
                  child: Center(
                    child: TextWithTap(
                      "${index + 1}",
                      color: Colors.white,
                      fontSize: 9,
                    ),
                  ),
                )
              ],
            ),
            Expanded(
              child: SvgPicture.asset(
                "assets/svg/ic_add_sofa.svg",
                width: size.width / 12.5,
                height: size.width / 12.5,
                color: Colors.white.withOpacity(0.4),
              ),
            ),
          ],
        ),
      );
    } else {
      if (canTalk) {
        return ContainerCorner(
          color: isPar(index)
              ? Colors.white.withOpacity(0.1)
              : Colors.black.withOpacity(0.2),
          onTap: () {
            if (audioChatUsersModel.getJoinedUserId !=
                widget.currentUser.objectId) {
              openUserOptions(audioChatUsersModel);
            }
          },
          child: Stack(
            children: [
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ContainerCorner(
                        height: 15,
                        width: 20,
                        radiusBottomRight: 10,
                        colors: filled
                            ? [Colors.amber, Colors.yellow]
                            : [Colors.transparent, Colors.transparent],
                        child: Center(
                          child: index == 0
                              ? const Icon(
                            Icons.home_filled,
                            color: Colors.white,
                            size: 12,
                          )
                              : TextWithTap(
                            "${index + 1}",
                            color: Colors.white,
                            fontSize: 9,
                          ),
                        ),
                      ),
                      ContainerCorner(
                        height: 15,
                        borderRadius: 50,
                        marginRight: 3,
                        marginTop: 3,
                        color: Colors.black.withOpacity(0.3),
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 5),
                              child: SvgPicture.asset(
                                "assets/svg/ic_coin_rose.svg",
                                height: 10,
                                width: 10,
                              ),
                            ),
                            TextWithTap(
                              MainHelper.convertToK(user.getPointsTotal!),
                              color: Colors.white,
                              fontSize: 10,
                              marginRight: 5,
                              marginLeft: 5,
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                  Visibility(
                    visible: filled,
                    child: Expanded(
                      child: Stack(
                        alignment: AlignmentDirectional.center,
                        children: [
                          ActionsHelper.avatarBorder(
                            user,
                            width: size.width / 6.5,
                            height: size.width / 6.5,
                            borderColor: audioChatUsersModel.getIsAudioEnabled!
                              ? kPrimaryColor
                              : Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 3,
                      bottom: 5,
                      right: 3,
                    ),
                    child: TextScroll(
                      hostNames(user: user),
                      mode: TextScrollMode.endless,
                      velocity: const Velocity(pixelsPerSecond: Offset(80, 0)),
                      delayBefore: const Duration(seconds: 1),
                      pauseBetween: const Duration(milliseconds: 50),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.left,
                      selectable: true,
                      intervalSpaces: 1,
                      numberOfReps: 99,
                    ),
                  ),
                ],
              ),
              Visibility(
                visible: audioChatUsersModel.getJoinedUserId
                    == widget.currentUser.objectId,
                child: Positioned(
                  bottom: 5,
                  right: 5,
                  child: ContainerCorner(
                    height: 28,
                    width: 28,
                    borderWidth: 0,
                    borderRadius: 50,
                    color: Colors.white,
                    onTap: () {
                      _onToggleMute();
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: muted
                          ? const Icon(
                            Icons.mic_off,
                            color: Colors.red,
                            size: 17,)
                          : Lottie.asset(
                            "assets/loties/ic_activated_mic.json",
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      } else {
        return ContainerCorner(
          borderWidth: 0,
          onTap: () {
            if (isBroadcaster) {
              openInvitationBottomSheet(
                  audioChatUsersModel: audioChatUsersModel);
            }
          },
          child: Stack(
            children: [
              ActionsHelper.avatarWidget(
                user,
                width: double.infinity,
                height: double.infinity,
              ),
              ClipRRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 35, sigmaY: 35),
                  child: SizedBox(
                    width: double.infinity,
                    height: double.infinity,
                    child: Center(
                      child: TextWithTap(
                        "audio_chat.wait_permission".tr().toLowerCase(),
                        color: Colors.white,
                        fontSize: 8,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }
    }
  }

  String hostNames({required UserModel user}) {
    if(user.objectId == widget.currentUser.objectId) {
      return "audio_chat.me_".tr();
    }else{
      return user.getFullName!;
    }
  }

  bool isPar(int number) {
    if ((number % 2) == 0) {
      return true;
    } else {
      return false;
    }
  }

  Widget showLiveEnded() {
    return SizedBox(
      child: Stack(
        children: [
          Container(
            color: MainHelper.isDarkMode(context)
                ? kContentColorDarkTheme
                : kContentColorLightTheme,
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextWithTap(
                "live_streaming.live_ended".tr().toUpperCase(),
                marginBottom: 20,
                fontSize: 16,
                color: MainHelper.isDarkMode(context)
                    ? kContentColorLightTheme
                    : kContentColorDarkTheme,
              ),
              Container(
                margin: const EdgeInsets.only(bottom: 25),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      "assets/svg/ic_small_viewers.svg",
                      height: 18,
                      color: MainHelper.isDarkMode(context)
                          ? kContentColorLightTheme
                          : kContentColorDarkTheme,
                    ),
                    TextWithTap(
                      liveStreamingModel.getViewers!.length.toString(),
                      color: MainHelper.isDarkMode(context)
                          ? kContentColorLightTheme
                          : kContentColorDarkTheme,
                      fontSize: 15,
                      marginRight: 15,
                      marginLeft: 5,
                    ),
                    SvgPicture.asset(
                      "assets/svg/ic_diamond.svg",
                      height: 28,
                    ),
                    TextWithTap(
                      diamondsCounter,
                      color: MainHelper.isDarkMode(context)
                          ? kContentColorLightTheme
                          : kContentColorDarkTheme,
                      fontSize: 15,
                      marginLeft: 3,
                    ),
                  ],
                ),
              ),
              ActionsHelper.avatarBorder(
                widget.mUser!,
                width: 110,
                height: 110,
                borderWidth: 2,
                borderColor: MainHelper.isDarkMode(context)
                    ? kPrimaryColor
                    : kContentColorDarkTheme,
              ),
              TextWithTap(
                widget.mUser!.getFullName!,
                marginTop: 15,
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: MainHelper.isDarkMode(context)
                    ? kContentColorLightTheme
                    : kContentColorDarkTheme,
              ),
              Visibility(
                visible: !following,
                child: ButtonRounded(
                  text: "live_streaming.live_follow".tr(),
                  fontSize: 17,
                  borderRadius: 20,
                  width: 120,
                  textAlign: TextAlign.center,
                  marginTop: 40,
                  color: kPrimaryColor,
                  textColor: Colors.white,
                  onTap: () => followOrUnfollow(),
                ),
              ),
              Visibility(
                visible: following,
                child: ContainerCorner(
                  height: 30,
                  marginLeft: 40,
                  marginRight: 40,
                  colors: const [kWarninngColor, kPrimaryColor],
                  child: TextWithTap(
                    "live_streaming.you_follow".tr(),
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      //color: Colors.blue,
    );
  }

  Widget getTopGifters() {
    QueryBuilder<GiftsSenderModel> query =
    QueryBuilder<GiftsSenderModel>(GiftsSenderModel());

    query.includeObject([
      GiftsSenderModel.keyAuthor,
    ]);

    query.whereEqualTo(
        GiftsSenderModel.keyLiveId, widget.mLiveStreamingModel!.objectId);
    query.setLimit(3);
    query.orderByDescending(GiftsSenderModel.keyDiamonds);

    return ParseLiveListWidget<GiftsSenderModel>(
      query: query,
      reverse: false,
      lazyLoading: false,
      shrinkWrap: true,
      scrollDirection: Axis.horizontal,
      duration: const Duration(milliseconds: 200),
      childBuilder: (BuildContext context,
          ParseLiveListElementSnapshot<GiftsSenderModel> snapshot) {
        if (snapshot.hasData) {
          GiftsSenderModel giftSender = snapshot.loadedData!;

          return ContainerCorner(
            height: 30,
            width: 30,
            borderWidth: 0,
            borderRadius: 50,
            marginRight: 7,
            child: ActionsHelper.avatarWidget(
              giftSender.getAuthor!,
              height: 30,
              width: 30,
            ),
          );
        } else {
          return const SizedBox();
        }
      },
      listLoadingElement: const SizedBox(),
    );
  }

  Widget getLoadingScreen() {
    Size size = MediaQuery.of(context).size;
    if (liveEnded) {
      return Stack(
        children: [
          ContainerCorner(
            borderWidth: 0,
            color: kTransparentColor,
            width: size.width,
            height: size.height,
            imageDecoration: "assets/images/app_bg.png",
          ),
          ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: ContainerCorner(
            width: size.width,
            height: size.height,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextWithTap(
                  "live_streaming.audio_live_ended".tr(),
                  marginBottom: size.height * 0.15,
                  marginTop: 15,
                  fontSize: 16,
                  color: Colors.white,
                ),
                ContainerCorner(
                  borderWidth: 0,
                  width: 110,
                  height: 110,
                  marginBottom: 10,
                  color: kTransparentColor,
                  child: ActionsHelper.avatarWidget(
                    widget.isBroadcaster
                      ? widget.currentUser
                      : widget.mUser!,
                    height: 110,width: 110,),),
                TextWithTap(
                  widget.isBroadcaster
                      ? widget.currentUser.getFullName!
                      : widget.mUser!.getFullName!,
                  //marginTop: 13,
                  marginBottom: 10,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                Visibility(
                  visible: !widget.isBroadcaster,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Visibility(
                        visible: !following,
                        child: ContainerCorner(
                          radiusBottomRight: 20,
                          borderWidth: 2,
                          imageDecoration: "assets/images/btn_design.png",
                          radiusTopLeft: 20,
                          marginTop: size.width / 15,
                          marginBottom: size.height * 0.07,
                          height: size.height * 0.04,
                          width: size.width * 0.5,
                          onTap: () {
                            followOrUnfollow();
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(left: 20, right: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                TextWithTap(
                                  "live_streaming.live_follow".tr(),
                                  color: Colors.white,
                                  marginLeft: 10,
                                  fontSize: size.height * 0.018,
                                  fontWeight: FontWeight.w700,
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                      Visibility(
                        visible: following,
                        child: ContainerCorner(
                          marginRight: 50,
                          marginLeft: 50,
                          borderRadius: 50,
                          height: 30,
                          child: Center(
                              child: TextWithTap(
                                "live_streaming.you_follow".tr(),
                                color: kPrimaryColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              )),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),),),
          Align(
            alignment: Alignment.topLeft,
            child: SafeArea(
              child: ContainerCorner(
                onTap: () {
                  if(widget.groupMessage != null){
                    widget.groupMessage!.setActiveRoom = false;
                    widget.groupMessage!.save();
                  }

                  MainHelper.goBackToPreviousPage(context);
                },
                width: size.width / 15,
                height: size.width / 15,
                marginLeft: 10,
                marginRight: 10,
                marginTop: 10,
                color: kPrimaryColor,
                borderRadius: 50,
                child: Center(
                  child: Icon(
                    Icons.close,
                    size: size.width / 25,
                    color: kContentColorDarkTheme,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    } else {
      return ContainerCorner(
        borderWidth: 0,
        height: size.height,
        width: size.width,
        imageDecoration: "assets/images/app_bg.png",
        child: ClipRRect(
          child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: ContainerCorner(
          width: size.width,
          height: size.height,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Lottie.asset(
              "assets/loties/ic_live_animation.json",
              width: size.width / 4,
              height: size.width / 4,
            ),
            TextWithTap(
              "audio_chat.audio_room".tr(),
              textAlign: TextAlign.center,
              alignment: Alignment.center,
              color: Colors.white,
            ),
          ]),
        ),),),
        //color: Colors.blue,
      );
    }
  }

  void followOrUnfollow({UserModel? user}) async {
    if (widget.currentUser.getFollowing!.contains(widget.mUser!.objectId)) {
      widget.currentUser.removeFollowing = widget.mUser!.objectId!;

      setState(() {
        following = false;
      });
    } else {
      widget.currentUser.setFollowing = widget.mUser!.objectId!;

      setState(() {
        following = true;
      });
    }

    await widget.currentUser.save();

    ParseResponse parseResponse = await CloudCodeHelper.followUser(
        isFollowing: false,
        author: widget.currentUser,
        receiver: widget.mUser!);

    if (parseResponse.success) {
      ActionsHelper.createOrDeleteNotification(widget.currentUser, widget.mUser!,
          NotificationsModel.notificationTypeFollowers);
    }
  }

  void followOrUnfollowUser(UserModel user) async {
    if (widget.currentUser.getFollowing!.contains(user.objectId)) {
      widget.currentUser.removeFollowing = user.objectId!;

      setState(() {
        following = false;
      });
    } else {
      widget.currentUser.setFollowing = user.objectId!;

      setState(() {
        following = true;
      });
    }

    await widget.currentUser.save();

    ParseResponse parseResponse = await CloudCodeHelper.followUser(
        isFollowing: false, author: widget.currentUser, receiver: user);

    if (parseResponse.success) {
      ActionsHelper.createOrDeleteNotification(widget.currentUser, user,
          NotificationsModel.notificationTypeFollowers);
    }
  }

  void _onCallEnd(BuildContext context) {
    saveLiveUpdate();

    if (subscription != null) {
      liveQuery.client.unSubscribe(subscription!);
    }

    if (audioChatSubscription != null) {
      liveQuery.client.unSubscribe(audioChatSubscription!);
    }

    if (mounted) {
      setState(() {
        liveEnded = true;
        liveJoined = false;
      });
    }
  }

  void saveLiveUpdate() async {
    if (isBroadcaster) {
      liveStreamingModel.setStreaming = false;
      await liveStreamingModel.save();
      _engine.leaveChannel();
    } else {
      MainHelper.showLoadingDialog(context);

      leaveRoomChair();
      sendMessage(LiveMessagesModel.messageTypeLeave, "", widget.currentUser);

      onViewerLeave();

      if (liveJoined) {
        liveStreamingModel.removeViewersCount = 1;

        liveStreamingModel.removeInvitedPartyUid = widget.currentUser.getUid!;
        liveStreamingModel.removeViewersId = widget.currentUser.objectId!;

        await _engine.leaveChannel();
      }

      ParseResponse response = await liveStreamingModel.save();
      if (response.success) {
        MainHelper.hideLoadingDialog(context);

        MainHelper.goToPageWithClear(
            context,
            HomePage(
              currentUser: widget.currentUser,
              //preferences: widget.preferences,
            ));
      } else {
        MainHelper.hideLoadingDialog(context);
        MainHelper.goToPageWithClear(
            context,
            HomePage(
              currentUser: widget.currentUser,
              //preferences: widget.preferences,
            ));
      }
    }
  }

  void _onToggleMute({StateSetter? setState}) {
    bool mute = !muted;

    if (setState != null) {
      setState(() {
        muted = mute;
      });
    }

    this.setState(() {
      muted = mute;
    });

    _engine.muteLocalAudioStream(muted);

    currentUserAudioChat.setIsAudioEnabled = muted ? false : true;
    currentUserAudioChat.save();
  }

  selfMute() async {
    QueryBuilder<AudioChatUsersModel> queryBuilder =
    QueryBuilder<AudioChatUsersModel>(AudioChatUsersModel());
    queryBuilder.whereEqualTo(
        AudioChatUsersModel.keyJoinedUserId, widget.currentUser.objectId);
    queryBuilder.whereEqualTo(AudioChatUsersModel.keyLiveStreamingId,
        widget.mLiveStreamingModel!.objectId);
    ParseResponse response = await queryBuilder.query();

    if (response.success && response.results != null) {
      AudioChatUsersModel audioChatUser = response.results!.first;
      audioChatUser.addUserSelfMutedAudioIds = widget.currentUser.objectId!;
      audioChatUser.save();
    }
  }

  selfEnableAudio() async {

    QueryBuilder<AudioChatUsersModel> queryBuilder =
    QueryBuilder<AudioChatUsersModel>(AudioChatUsersModel());
    queryBuilder.whereEqualTo(
        AudioChatUsersModel.keyJoinedUserId, widget.currentUser.objectId);
    queryBuilder.whereEqualTo(AudioChatUsersModel.keyLiveStreamingId,
        widget.mLiveStreamingModel!.objectId);
    ParseResponse response = await queryBuilder.query();

    if (response.success && response.results != null) {
      AudioChatUsersModel audioChatUser = response.results!.first;
      audioChatUser.removeUserSelfMutedAudioIds = widget.currentUser.objectId!;
      audioChatUser.save();
    }
  }

  updateViewers(int uid, String objectId) async {
    if(!viewerCounted){
      viewerCounted = true;
      if (!isUserInvited) {
        liveStreamingModel.addViewersCount = 1;
        liveStreamingModel.setViewersId = objectId;
        liveStreamingModel.setViewers = uid;
      }

      if (liveStreamingModel.getPrivate!) {
        liveStreamingModel.setPrivateViewersId = objectId;
      }

      ParseResponse parseResponse = await liveStreamingModel.save();

      if (parseResponse.success) {
        setState(() {
          liveCounter = liveStreamingModel.getViewersCount.toString();
          diamondsCounter = liveStreamingModel.getDiamonds.toString();
          viewersLast = liveStreamingModel.getViewersId!;
        });

        if (!isBroadcaster) {
          sendMessage(LiveMessagesModel.messageTypeJoin, "", widget.currentUser);
        }

        setupCounterLive(liveStreamingModel.objectId!);
        setupCounterLiveUser();
        setupLiveMessage(liveStreamingModel.objectId!);
      }
    }
  }

  createLive(LiveStreamingModel liveStreamingModel) async {
    liveStreamingModel.setStreaming = true;
    liveStreamingModel.setLiveType = LiveStreamingModel.liveAudio;
    liveStreamingModel.addInvitedPartyUid = [widget.currentUser.getUid];

    ParseResponse parseResponse = await liveStreamingModel.save();
    if (parseResponse.success) {
      setupCounterLive(liveStreamingModel.objectId!);
      setupCounterLiveUser();
      setupLiveMessage(liveStreamingModel.objectId!);

      NotificationsHelper.sendPush(
        widget.currentUser,
        widget.currentUser,
        widget.groupMessage != null
          ? NotificationsHelper.typeGroupAudioRoomCreated
          : NotificationsHelper.typeLive,
        objectId: liveStreamingModel.objectId!,
        title: widget.groupMessage?.getGroupName,
        groupMembers: widget.groupMessage?.getMembersIDs,
      );
    }
  }

  void openUserOptions(AudioChatUsersModel audioChat) async {
    showModalBottomSheet(
        context: (context),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        enableDrag: true,
        isDismissible: true,
        builder: (context) {
          return _showUserOptions(audioChat);
        });
  }

  Widget _showUserOptions(AudioChatUsersModel audioChat) {
    /*bool isMuted = widget.mLiveStreamingModel!.getMutedUserIds!
        .contains(audioChat.getJoinedUser!.objectId);*/
    bool isFollowed = widget.currentUser.getFollowing!
        .contains(audioChat.getJoinedUser!.objectId);
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        color: Colors.black.withOpacity(0.5),
        child: GestureDetector(
          onTap: () {},
          child: DraggableScrollableSheet(
            initialChildSize: 0.9,
            minChildSize: 0.1,
            maxChildSize: 1.0,
            builder: (_, controller) {
              return StatefulBuilder(builder: (context, setState) {
                Size size = MediaQuery.of(context).size;
                return Container(
                  decoration: const BoxDecoration(
                    color: kTransparentColor,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(25.0),
                      topRight: Radius.circular(25.0),
                    ),
                  ),
                  child: Scaffold(
                    backgroundColor: kTransparentColor,
                    body: SingleChildScrollView(
                      child: Column(
                        children: [
                          ContainerCorner(
                            marginRight: 20,
                            marginLeft: 20,
                            borderRadius: 8,
                            marginBottom: 25,
                            width: size.width,
                            color: Colors.white.withOpacity(0.2),
                            child: Padding(
                              padding:
                              const EdgeInsets.only(left: 10, right: 10),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const SizedBox(
                                    height: 20,
                                  ),
                                  ActionsHelper.avatarWidget(
                                    audioChat.getJoinedUser!,
                                    width: size.width / 3.5,
                                    height: size.width / 3.4,
                                  ),
                                  TextWithTap(
                                    audioChat.getJoinedUser!.getFullName!,
                                    color: Colors.white,
                                    marginTop: 10,
                                    marginBottom: 10,
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      details(
                                        quantity:
                                        "${audioChat.getJoinedUser!.getFollowing!.length}",
                                        legend: "audio_chat.following".tr(),
                                      ),
                                      details(
                                        quantity:
                                        "${audioChat.getJoinedUser!.getFollowers!.length}",
                                        legend: "audio_chat.followers".tr(),
                                      ),
                                      details(
                                        quantity:
                                        "${audioChat.getJoinedUser!.getPointsTotal!}",
                                        legend: "audio_chat.diamonds".tr(),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Visibility(
                            visible: !isFollowed,
                            child: ContainerCorner(
                              marginRight: 20,
                              marginLeft: 20,
                              borderRadius: 8,
                              marginBottom: 25,
                              height: 45,
                              width: size.width,
                              color: Colors.white.withOpacity(0.2),
                              onTap: () {
                                MainHelper.goBackToPreviousPage(context);
                                followOrUnfollowUser(audioChat.getJoinedUser!);
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.add,
                                    color: Colors.red,
                                    size: 17,
                                  ),
                                  TextWithTap(
                                    "audio_chat.start_follow".tr(namedArgs: {
                                      "name":
                                      audioChat.getJoinedUser!.getFullName!
                                    }),
                                    color: Colors.white,
                                    marginLeft: 5,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          ContainerCorner(
                            marginRight: 20,
                            marginLeft: 20,
                            borderRadius: 8,
                            marginBottom: 25,
                            height: 45,
                            width: size.width,
                            color: Colors.white.withOpacity(0.2),
                            onTap: () {
                              //MainHelper.goBackToPreviousPage(context);
                              CoinsFlowPayment(
                                context: context,
                                currentUser: widget.currentUser,
                                onCoinsPurchased: (coins) {
                                  if (kDebugMode) {
                                    print(
                                      "onCoinsPurchased: $coins new: ${widget.currentUser.getCredits}");
                                  }
                                },
                                onGiftSelected: (gift) {
                                  if (kDebugMode) {
                                    print(
                                      "onGiftSelected called ${gift.getCoins}");
                                  }
                                  sendGift(
                                    giftsModel: gift,
                                    receiver: audioChat.getJoinedUser!,
                                  );

                                  //MainHelper.goBackToPreviousPage(context);
                                  MainHelper.showAppNotificationAdvanced(
                                    context: context,
                                    user: widget.currentUser,
                                    title:
                                    "live_streaming.gift_sent_title".tr(),
                                    message:
                                    "live_streaming.gift_sent_explain".tr(
                                      namedArgs: {
                                        "name": widget.mUser!.getFirstName!
                                      },
                                    ),
                                    isError: false,
                                  );
                                },
                              );
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(7.0),
                                  child: Lottie.asset(
                                      "assets/loties/ic_gift.json"),
                                ),
                                TextWithTap(
                                  "audio_chat.send_gift".tr(namedArgs: {
                                    "name":
                                    audioChat.getJoinedUser!.getFirstName!
                                  }),
                                  color: Colors.white,
                                  marginLeft: 5,
                                ),
                              ],
                            ),
                          ),
                          ContainerCorner(
                            marginRight: 20,
                            marginLeft: 20,
                            borderRadius: 8,
                            marginBottom: 25,
                            height: 45,
                            width: size.width,
                            color: Colors.white.withOpacity(0.2),
                            onTap: () {
                              ActionsHelper.showUserProfile(
                                  context,
                                  widget.currentUser,
                                  audioChat.getJoinedUser!);
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.person_pin,
                                  color: Colors.white,
                                  size: 17,
                                ),
                                TextWithTap(
                                  "audio_chat.go_to_profile".tr(namedArgs: {
                                    "name":
                                    audioChat.getJoinedUser!.getFirstName!
                                  }),
                                  color: Colors.white,
                                  marginLeft: 5,
                                ),
                              ],
                            ),
                          ),
                          /*Visibility(
                            visible: isBroadcaster,
                            child: ContainerCorner(
                              marginRight: 20,
                              marginLeft: 20,
                              borderRadius: 8,
                              marginBottom: 15,
                              width: size.width,
                              color: Colors.white.withOpacity(0.2),
                              height: 45,
                              onTap: () {
                                if (audioChat.getUserSelfMutedAudioIds!
                                    .contains(audioChat.getJoinedUserId)) {
                                  MainHelper.showAppNotificationAdvanced(
                                    title:
                                    "audio_chat.cannot_toggle_remote_mic_title"
                                        .tr(),
                                    message:
                                    "audio_chat.cannot_toggle_remote_mic_explain"
                                        .tr(namedArgs: {
                                      "name":
                                      audioChat.getJoinedUser!.getFirstName!
                                    }),
                                    context: context,
                                  );
                                } else {
                                  /*if (isMuted) {
                                    unMuteRemoteUser(audioChat.getJoinedUser!);
                                    hideMutedIcon(audioChat);
                                  } else {
                                    muteRemoteUser(audioChat.getJoinedUser!);
                                    showMutedIcon(audioChat);
                                  }*/
                                }

                                MainHelper.goBackToPreviousPage(context);
                              },
                              /*child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    isMuted ? Icons.mic : Icons.mic_off,
                                    color: isMuted ? Colors.green : Colors.red,
                                    size: 17,
                                  ),
                                  TextWithTap(
                                    isMuted
                                        ? "audio_chat.enable_mic".tr(
                                        namedArgs: {
                                          "name": audioChat.getJoinedUser!
                                              .getFirstName!
                                        })
                                        : "audio_chat.mute_mic".tr(namedArgs: {
                                      "name": audioChat
                                          .getJoinedUser!.getFirstName!
                                    }),
                                    color: Colors.white,
                                    marginLeft: 5,
                                  )
                                ],
                              ),*/
                            ),
                          ),*/
                          Visibility(
                            visible: isBroadcaster,
                            child: ContainerCorner(
                              marginRight: 20,
                              marginLeft: 20,
                              borderRadius: 8,
                              marginBottom: 15,
                              width: size.width,
                              color: Colors.white.withOpacity(0.2),
                              height: 45,
                              onTap: () {
                                MainHelper.goBackToPreviousPage(context);
                                removeUserFromChair(audioChat: audioChat);
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.remove_circle_outline,
                                    color: Colors.red,
                                    size: 17,
                                  ),
                                  TextWithTap(
                                    "audio_chat.remove_as_co_host"
                                        .tr(namedArgs: {
                                      "name":
                                      audioChat.getJoinedUser!.getFirstName!
                                    }),
                                    color: Colors.white,
                                    marginLeft: 5,
                                  )
                                ],
                              ),
                            ),
                          ),
                          Visibility(
                            visible: isBroadcaster,
                            child: ContainerCorner(
                              marginRight: 20,
                              marginLeft: 20,
                              borderRadius: 8,
                              marginBottom: 15,
                              width: size.width,
                              color: Colors.white.withOpacity(0.2),
                              height: 45,
                              onTap: () {
                                MainHelper.goBackToPreviousPage(context);
                                removeRemoteUser(audioChat.getJoinedUser!);
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.remove_circle_outline,
                                    color: Colors.red,
                                    size: 17,
                                  ),
                                  TextWithTap(
                                    "audio_chat.remove_from_live"
                                        .tr(namedArgs: {
                                      "name":
                                      audioChat.getJoinedUser!.getFirstName!
                                    }),
                                    color: Colors.white,
                                    marginLeft: 5,
                                  )
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    //bottomNavigationBar: SafeArea(child: builderFooter(selectedBank: selectedBank)),
                  ),
                );
              });
            },
          ),
        ),
      ),
    );
  }

  removeRemoteUser(UserModel user) async {
    widget.mLiveStreamingModel!.addRemovedUserIds = user.objectId!;
    ParseResponse response = await widget.mLiveStreamingModel!.save();
    if (response.success) {
      sendMessage(
        LiveMessagesModel.messageTypeRemoved,
        "",
        user,
      );
      removeUserFromLive(user: user);
    } else {
      MainHelper.showAppNotificationAdvanced(
          title: "audio_chat.remove_failed_title".tr(),
          context: context,
          message: "audio_chat.remove_failed_explain".tr());
    }
  }

  muteRemoteUser(UserModel user) async {
    widget.mLiveStreamingModel!.addMutedUserIds = user.objectId!;
    widget.mLiveStreamingModel!.removeUnMutedUserIds = user.objectId!;
    ParseResponse response = await widget.mLiveStreamingModel!.save();

    if (response.success) {
      // _engine.muteRemoteAudioStream(user.getUid!, true);
    } else {
      MainHelper.showAppNotificationAdvanced(
          title: "audio_chat.remove_failed_title".tr(),
          context: context,
          message: "audio_chat.remove_failed_explain".tr());
    }
  }

  unMuteRemoteUser(UserModel user) async {
    widget.mLiveStreamingModel!.removeMutedUserIds = user.objectId!;
    widget.mLiveStreamingModel!.addUnMutedUserIds = user.objectId!;
    ParseResponse response = await widget.mLiveStreamingModel!.save();

    if (response.success) {
      // _engine.muteRemoteAudioStream(user.getUid!, false);
    } else {
      MainHelper.showAppNotificationAdvanced(
          title: "audio_chat.remove_failed_title".tr(),
          context: context,
          message: "audio_chat.remove_failed_explain".tr());
    }
  }

  showMutedIcon(AudioChatUsersModel audioChatUser) {
    audioChatUser.addUserMutedByHostIds = audioChatUser.getJoinedUserId!;
    audioChatUser.save();
  }

  hideMutedIcon(AudioChatUsersModel audioChatUser) {
    audioChatUser.removeUserMutedByHostIds = audioChatUser.getJoinedUserId!;
    audioChatUser.save();
  }

  Widget details({required String quantity, required String legend}) {
    return ContainerCorner(
      child: Column(
        children: [
          TextWithTap(
            quantity,
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
          TextWithTap(
            legend,
            color: Colors.white.withOpacity(0.8),
          ),
        ],
      ),
    );
  }

  void openBottomSheet(Widget widget, {bool isDismissible = true}) async {
    showModalBottomSheet(
        context: (context),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        enableDrag: isDismissible,
        isDismissible: isDismissible,
        builder: (context) {
          return widget;
        });
  }

  void openInvitationBottomSheet(
      {required AudioChatUsersModel audioChatUsersModel}) async {
    showModalBottomSheet(
        context: (context),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        enableDrag: true,
        isDismissible: true,
        builder: (context) {
          return _showInvitation(audioChatUsersModel: audioChatUsersModel);
        });
  }

  Widget _showInvitation({required AudioChatUsersModel audioChatUsersModel}) {
    Size size = MediaQuery.of(context).size;
    UserModel user = audioChatUsersModel.getJoinedUser!;
    return ContainerCorner(
      color: Colors.black.withOpacity(0.05),
      child: DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.1,
        maxChildSize: 1.0,
        builder: (_, controller) {
          return StatefulBuilder(
            builder: (context, setState) {
              return ContainerCorner(
                color: Colors.black.withOpacity(0.1),
                child: ContainerCorner(
                  borderWidth: 0,
                  imageDecoration: "assets/images/invite_bg.png",
                  boxFit: BoxFit.fill,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 15, right: 15),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          height: 15,
                        ),
                        ActionsHelper.avatarBorder(
                          user,
                          width: size.width / 3,
                          height: size.width / 3,
                          borderColor: Colors.white,
                        ),
                        TextWithTap(
                          user.getFullName!,
                          color: Colors.white,
                          fontSize: size.width / 20,
                          fontWeight: FontWeight.w600,
                          marginTop: 25,
                        ),
                        TextWithTap(
                          "audio_chat.want_join_live".tr().toLowerCase(),
                          color: Colors.white,
                          fontSize: size.width / 28,
                          alignment: Alignment.center,
                          textAlign: TextAlign.center,
                          marginTop: 15,
                          marginBottom: 25,
                          marginLeft:15,
                          marginRight:15,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ContainerCorner(
                              imageDecoration:
                              "assets/images/ic_live_top_btn.png",
                              height: 45,
                              marginLeft: 30,
                              width: size.width / 3,
                              onTap: () {
                                MainHelper.goBackToPreviousPage(context);
                                denyPermissionToUser(
                                    audioChatUsersModel: audioChatUsersModel);
                              },
                              child: Center(
                                child: TextWithTap(
                                  "deny_".tr(),
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            ContainerCorner(
                              imageDecoration: "assets/images/white_btn.png",
                              height: 45,
                              boxFit: BoxFit.fill,
                              marginRight: 30,
                              width: size.width / 3,
                              onTap: () {
                                MainHelper.goBackToPreviousPage(context);
                                givePermissionToUser(
                                    audioChatUsersModel: audioChatUsersModel);
                              },
                              child: Center(
                                child: TextWithTap(
                                  "accept_".tr(),
                                  color: Colors.purple,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _showUserSettings(UserModel user, bool isStreamer) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        color: const Color.fromRGBO(0, 0, 0, 0.001),
        child: GestureDetector(
          onTap: () {},
          child: DraggableScrollableSheet(
            initialChildSize: 0.2,
            minChildSize: 0.1,
            maxChildSize: 1.0,
            builder: (_, controller) {
              return StatefulBuilder(builder: (context, setState) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(25.0),
                      topRight: Radius.circular(25.0),
                    ),
                  ),
                  child: Column(
                    //crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const ContainerCorner(
                        color: Colors.white,
                        height: 5,
                        width: 50,
                        borderRadius: 20,
                        marginTop: 10,
                        marginBottom: 20,
                      ),
                      TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            openReportMessage(
                                user, liveStreamingModel, isStreamer);
                          },
                          child: Row(
                            children: [
                              Padding(
                                padding:
                                const EdgeInsets.only(left: 10, right: 10),
                                child: SvgPicture.asset(
                                  "assets/svg/ic_blocked_menu.svg",
                                  color: Colors.white,
                                ),
                              ),
                              TextWithTap(
                                "report_".tr(),
                                color: Colors.white,
                                fontSize: 18,
                                marginLeft: 5,
                              )
                            ],
                          )),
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

  void follow(UserModel mUser) async {
    MainHelper.showLoadingDialog(context);

    ParseResponse parseResponseUser;

    widget.currentUser.setFollowing = mUser.objectId!;
    parseResponseUser = await widget.currentUser.save();

    if (parseResponseUser.success) {
      if (parseResponseUser.results != null) {
        MainHelper.hideLoadingDialog(context);

        setState(() {
          widget.currentUser = parseResponseUser.results!.first as UserModel;
        });
      }
    }

    ParseResponse parseResponse;
    parseResponse = await CloudCodeHelper.followUser(
        isFollowing: false, author: widget.currentUser, receiver: mUser);

    if (parseResponse.success) {
      ActionsHelper.createOrDeleteNotification(widget.currentUser, mUser,
          NotificationsModel.notificationTypeFollowers);
    }
  }

  Widget _showTheUser(UserModel user, bool isStreamer) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        color: const Color.fromRGBO(0, 0, 0, 0.001),
        child: GestureDetector(
          onTap: () {},
          child: DraggableScrollableSheet(
            initialChildSize: 0.32,
            minChildSize: 0.1,
            maxChildSize: 1.0,
            builder: (_, controller) {
              return StatefulBuilder(builder: (context, setState) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(25.0),
                      topRight: Radius.circular(25.0),
                    ),
                  ),
                  child: Stack(clipBehavior: Clip.none, children: [
                    Scaffold(
                      backgroundColor: kTransparentColor,
                      appBar: AppBar(
                        backgroundColor: kTransparentColor,
                        leading: IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.close,
                          ),
                        ),
                        actions: [
                          IconButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              openBottomSheet(
                                  _showUserSettings(user, isStreamer));
                            },
                            icon: SvgPicture.asset(
                              "assets/svg/ic_post_config.svg",
                              color: Colors.white,
                            ),
                          ),
                        ],
                        automaticallyImplyLeading: false,
                      ),
                      body: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Center(
                            child: ContainerCorner(
                              height: 25,
                              width: MediaQuery.of(context).size.width,
                              marginLeft: 10,
                              marginRight: 10,
                              child: FittedBox(
                                  child: TextWithTap(
                                    user.getFullName!,
                                    color: Colors.white,
                                  )),
                            ),
                          ),
                          TextWithTap(
                            MainHelper.getGender(user),
                            color: Colors.white,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ContainerCorner(
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                      "assets/svg/ic_diamond.svg",
                                      width: 20,
                                      height: 20,
                                    ),
                                    TextWithTap(
                                      user.getPoints.toString(),
                                      color: Colors.white,
                                      marginLeft: 5,
                                    )
                                  ],
                                ),
                              ),
                              ContainerCorner(
                                marginLeft: 15,
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                      "assets/svg/ic_followers_active.svg",
                                      width: 20,
                                      height: 20,
                                    ),
                                    TextWithTap(
                                      user.getFollowers!.length.toString(),
                                      color: Colors.white,
                                      marginLeft: 5,
                                    )
                                  ],
                                ),
                              ),
                            ],
                          ),
                          ContainerCorner(
                            width: MediaQuery.of(context).size.width - 100,
                            height: 60,
                            borderRadius: 50,
                            marginRight: 10,
                            marginBottom: 20,
                            onTap: () {
                              if (widget.currentUser.getFollowing!
                                  .contains(user.objectId)) {
                                return;
                              }

                              Navigator.of(context).pop();

                              if (isStreamer) {
                                followOrUnfollow();
                              } else {
                                follow(user);
                              }
                            },
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              widget.currentUser.getFollowing!
                                  .contains(user.objectId)
                                  ? Colors.black.withOpacity(0.8)
                                  : kPrimaryColor,
                              widget.currentUser.getFollowing!
                                  .contains(user.objectId)
                                  ? Colors.black.withOpacity(0.8)
                                  : kSecondaryColor
                            ],
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                TextWithTap(
                                  widget.currentUser.getFollowing!
                                      .contains(user.objectId)
                                      ? ""
                                      : "+",
                                  fontSize: 28,
                                  fontWeight: FontWeight.normal,
                                  color: Colors.white,
                                ),
                                TextWithTap(
                                  widget.currentUser.getFollowing!
                                      .contains(user.objectId)
                                      ? "live_streaming.following_".tr()
                                      : "live_streaming.live_follow".tr(),
                                  fontSize: 18,
                                  color: Colors.white,
                                  marginLeft: 5,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: -30,
                      left: 1,
                      right: 1,
                      child: Center(
                        child: ActionsHelper.avatarWidget(user,
                            width: 70, height: 70),
                      ),
                    )
                  ]),
                );
              });
            },
          ),
        ),
      ),
    );
  }

  setupCounterLiveUser() async {
    QueryBuilder<UserModel> query = QueryBuilder(UserModel.forQuery());

    if (isBroadcaster) {
      query.whereEqualTo(UserModel.keyObjectId, widget.currentUser.objectId);
    } else {
      query.whereEqualTo(UserModel.keyObjectId, widget.mUser!.objectId);
    }

    subscription = await liveQuery.client.subscribe(query);

    subscription!.on(LiveQueryEvent.update, (user) async {
      if (kDebugMode) {
        print('*** UPDATE ***');
      }

      if (isBroadcaster) {
        widget.currentUser = user as UserModel;
      } else {
        widget.mUser = user as UserModel;
      }

      if (!isBroadcaster) {
        setState(() {
          mUserDiamonds = widget.mUser!.getPointsTotal!.toString();
          viewersLast = liveStreamingModel.getViewersId!;
        });
      }
    });

    subscription!.on(LiveQueryEvent.enter, (user) {
      if (kDebugMode) {
        print('*** ENTER ***');
      }

      if (isBroadcaster) {
        widget.currentUser = user as UserModel;
      } else {
        widget.mUser = user as UserModel;
      }

      if (!isBroadcaster) {
        setState(() {
          mUserDiamonds = widget.mUser!.getPointsTotal!.toString();
          viewersLast = liveStreamingModel.getViewersId!;
        });
      }
    });
  }

  setupCounterLive(String objectId) async {
    QueryBuilder<LiveStreamingModel> query =
    QueryBuilder<LiveStreamingModel>(LiveStreamingModel());

    query.whereEqualTo(LiveStreamingModel.keyObjectId, objectId);

    query.includeObject([
      LiveStreamingModel.keyPrivateLiveGift,
      LiveStreamingModel.keyGiftSenders,
      LiveStreamingModel.keyGiftSendersAuthor,
      LiveStreamingModel.keyAuthor,
      LiveStreamingModel.keyInvitedPartyLive,
      LiveStreamingModel.keyInvitedPartyLiveAuthor,
      LiveStreamingModel.keyAudioHostsList,
    ]);

    subscription = await liveQuery.client.subscribe(query);

    subscription!.on(LiveQueryEvent.update, (LiveStreamingModel value) async {
      if (kDebugMode) {
        print('*** UPDATE ***');
      }
      liveStreamingModel = value;
      liveStreamingModel = value;

      if (value.getRemovedUserIds!.contains(widget.currentUser.objectId)) {
        _onCallEnd(context);
        MainHelper.showAppNotificationAdvanced(
          title: "audio_chat.notify_removed_user_title".tr(),
          message: "audio_chat.notify_removed_user_explain".tr(),
          context: context,
        );
      }

      _unMuteJoinedUser(value);
      /*if (value.getMutedUserIds!.contains(widget.currentUser.objectId)) {
        showMutedMic();
        setState(() {
          showUAudianceMicToggler = false;
        });
      }*/

      if (value.getUnMutedUserIds!.contains(widget.currentUser.objectId)) {
        _engine.muteLocalAudioStream(false);
        showEnableMic();
        setState(() {
          showUAudianceMicToggler = true;
        });
      }

      if (value.isLiveCancelledByAdmin == true &&
          isBroadcaster &&
          liveEndAlerted == false) {
        if (kDebugMode) {
          print('*** UPDATE *** is isLiveCancelledByAdmin: ${value.getPrivate}');
        }
        closeAdminAlert();

        liveEndAlerted = true;
        return;
      }

      if (isBroadcaster) {
        setState(() {
          liveCounter = value.getViewersCount.toString();
          diamondsCounter = value.getDiamonds.toString();
        });
      }

      QueryBuilder<LiveStreamingModel> query2 =
      QueryBuilder<LiveStreamingModel>(LiveStreamingModel());
      query2.whereEqualTo(LiveStreamingModel.keyObjectId, objectId);
      query2.includeObject([
        LiveStreamingModel.keyPrivateLiveGift,
        LiveStreamingModel.keyGiftSenders,
        LiveStreamingModel.keyGiftSendersAuthor,
        LiveStreamingModel.keyAuthor,
        LiveStreamingModel.keyInvitedPartyLive,
        LiveStreamingModel.keyInvitedPartyLiveAuthor,
        LiveStreamingModel.keyAudioHostsList,
      ]);
      ParseResponse response = await query2.query();

      if (response.success) {
        LiveStreamingModel updatedLive =
        response.results!.first as LiveStreamingModel;

        if (updatedLive.getPrivate == true && !isBroadcaster) {
          if (kDebugMode) {
            print('*** UPDATE *** is Private: ${updatedLive.getPrivate}');
          }
        } else if (updatedLive.getInvitationLivePending != null) {
          if (kDebugMode) {
            print('*** UPDATE *** is not Private: ${updatedLive.getPrivate}');
          }
        }
      }
    });

    subscription!.on(LiveQueryEvent.enter, (LiveStreamingModel value) {
      if (kDebugMode) {
        print('*** ENTER ***');
      }

      liveStreamingModel = value;
      liveStreamingModel = value;

      setState(() {
        liveCounter = liveStreamingModel.getViewersCount.toString();
        diamondsCounter = liveStreamingModel.getDiamonds.toString();
      });
    });
  }

  _unMuteJoinedUser(LiveStreamingModel livestreaming) async {
    QueryBuilder<AudioChatUsersModel> query =
    QueryBuilder<AudioChatUsersModel>(AudioChatUsersModel());

    query.whereEqualTo(AudioChatUsersModel.keyLiveStreamingId,
      livestreaming.objectId);
    query.whereEqualTo(AudioChatUsersModel.keyJoinedUserId,
        widget.currentUser.objectId);

    ParseResponse response = await query.query();

    if(response.success && response.results != null){
      if (livestreaming.getUnMutedUserIds!.contains(widget.currentUser.objectId)
        && !liveEnded
      ){
        _engine.muteLocalAudioStream(false);
        showEnableMic();
        setState(() {
          showUAudianceMicToggler = true;
        });
      }
    }
  }

  showMutedMic() {
    setState(() {
      showMutedNotice = true;
    });
    _hideRemoteMutedNotice();
  }

  showEnableMic() {
    setState(() {
      showUnMutedNotice = true;
    });
    _hideEnableRemoteMicNotice();
  }

  _hideEnableRemoteMicNotice() {
    Future.delayed(const Duration(seconds: 3), () {
      setState(() {
        showUnMutedNotice = false;
      });
    });
  }

  _hideRemoteMutedNotice() {
    Future.delayed(const Duration(seconds: 3), () {
      setState(() {
        showMutedNotice = false;
      });
    });
  }

  Widget chatInputField() {
    return ContainerCorner(
      marginBottom: 0,
      child: Row(
        children: [
          Expanded(
            child: ContainerCorner(
              color: Colors.white,
              borderRadius: 50,
              marginBottom: 0,
              height: 42,
              child: Padding(
                padding: const EdgeInsets.only(left: 10, right: 10),
                child: TextField(
                  keyboardType: TextInputType.multiline,
                  style: const TextStyle(
                    color: Colors.black,
                  ),
                  focusNode: chatTextFieldFocusNode,
                  maxLines: 2,
                  controller: textEditingController,
                  decoration: InputDecoration(
                    hintText: "comment_post.leave_comment".tr(),
                    hintStyle: const TextStyle(color: kGrayColor),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
          ),
          ContainerCorner(
            marginLeft: 10,
            marginBottom: 0,
            color: kButtonTextColor,
            borderRadius: 50,
            height: 45,
            width: 45,
            onTap: () {
              if (textEditingController.text.isNotEmpty) {
                sendMessage(LiveMessagesModel.messageTypeComment,
                    textEditingController.text, widget.currentUser);
                setState(() {
                  textEditingController.text = "";
                  visibleAudianceKeyBoard = false;
                });

                if (FocusScope.of(context).hasFocus) {
                  FocusScope.of(context).unfocus();
                  showChatState();
                  setState(() {
                    visibleKeyBoard = false;
                    visibleAudianceKeyBoard = false;
                  });
                }
              }
            },
            child: ContainerCorner(
              color: kTransparentColor,
              marginAll: 5,
              height: 30,
              width: 30,
              child: SvgPicture.asset(
                "assets/svg/ic_send_message.svg",
                color: Colors.white,
                height: 10,
                width: 30,
              ),
            ),
          ),
        ],
      ),
    );
  }

  sendMessage(
      String messageType,
      String message,
      UserModel author, {
        GiftsSentModel? giftsSent,
        UserModel? giftReceiver
      }) async {
    if (messageType == LiveMessagesModel.messageTypeGift) {
      liveStreamingModel.addDiamonds = MainHelper.getDiamondsForReceiver(
          giftsSent!.getDiamondsQuantity!);

      liveStreamingModel.setCoHostAuthorUid = author.getUid!;
      liveStreamingModel.addAuthorTotalDiamonds =
          MainHelper.getDiamondsForReceiver(
              giftsSent.getDiamondsQuantity!);
      await liveStreamingModel.save();

      addOrUpdateGiftSender(giftsSent.getGift!);

      await CloudCodeHelper.sendGift(
        author: giftReceiver!,
        credits: giftsSent.getDiamondsQuantity!,
        //preferences: widget.preferences,
      );
    }

    LiveMessagesModel liveMessagesModel = LiveMessagesModel();
    liveMessagesModel.setAuthor = author;
    liveMessagesModel.setAuthorId = author.objectId!;

    liveMessagesModel.setLiveStreaming = liveStreamingModel;
    liveMessagesModel.setLiveStreamingId = liveStreamingModel.objectId!;

    if (giftsSent != null) {
      liveMessagesModel.setGiftSent = giftsSent;
      liveMessagesModel.setGiftSentId = giftsSent.objectId!;
      liveMessagesModel.setGiftId = giftsSent.getGiftId!;
    }

    if (messageType == LiveMessagesModel.messageTypeCoHost) {
      liveMessagesModel.setCoHostAuthor = widget.currentUser;
      liveMessagesModel.setCoHostAuthorUid = widget.currentUser.getUid!;
      liveMessagesModel.setCoHostAvailable = false;
    }

    liveMessagesModel.setMessage = message;
    liveMessagesModel.setMessageType = messageType;

    await liveMessagesModel.save();
  }

  Widget liveMessages() {
    if (isBroadcaster && liveMessageSent == false) {
      /*NotificationsHelper.sendPush(
          widget.currentUser, widget.currentUser, NotificationsHelper.typeLive,
          objectId: liveStreamingModel.objectId!);*/
      sendMessage(
          LiveMessagesModel.messageTypeSystem,
          "live_streaming.live_streaming_created_message".tr(),
          widget.currentUser);
      liveMessageSent = true;
    }

    QueryBuilder<LiveMessagesModel> queryBuilder =
    QueryBuilder<LiveMessagesModel>(LiveMessagesModel());
    queryBuilder.whereEqualTo(
        LiveMessagesModel.keyLiveStreamingId, liveMessageObjectId);
    queryBuilder.includeObject([
      LiveMessagesModel.keySenderAuthor,
      LiveMessagesModel.keyLiveStreaming,
      LiveMessagesModel.keyGiftSent,
      LiveMessagesModel.keyGiftSentGift
    ]);
    queryBuilder.orderByDescending(LiveMessagesModel.keyCreatedAt);

    var size = MediaQuery.of(context).size;
    return ContainerCorner(
      color: kTransparentColor,
      marginLeft: 10,
      marginRight: 10,
      height: size.height / 3.2,
      width: size.width / 1.3,
      marginBottom: 15,
      //color: kTransparentColor,
      child: ParseLiveListWidget<LiveMessagesModel>(
        query: queryBuilder,
        reverse: true,
        key: Key(liveMessageObjectId),
        duration: const Duration(microseconds: 500),
        childBuilder: (BuildContext context,
            ParseLiveListElementSnapshot<LiveMessagesModel> snapshot) {
          if (snapshot.failed) {
            return Text('not_connected'.tr());
          } else if (snapshot.hasData) {
            LiveMessagesModel liveMessage = snapshot.loadedData!;

            bool isMe =
                liveMessage.getAuthorId == widget.currentUser.objectId &&
                    liveMessage.getLiveStreaming!.getAuthorId! ==
                        widget.currentUser.objectId;

            return getMessages(liveMessage, isMe);
          } else {
            return Container();
          }
        },
      ),
    );
  }

  Widget getMessages(LiveMessagesModel liveMessages, bool isMe) {
    if (isMe) {
      return messageAvatar(
        "live_streaming.you_".tr(),
        liveMessages.getMessageType == LiveMessagesModel.messageTypeSystem
            ? "live_streaming.live_streaming_created_message".tr()
            : liveMessages.getMessage!,
        liveMessages.getAuthor!.getAvatar!.url!,
      );
    } else {
      if (liveMessages.getMessageType == LiveMessagesModel.messageTypeSystem) {
        return messageAvatar(
            nameOrYou(liveMessages),
            "live_streaming.live_streaming_created_message".tr(),
            liveMessages.getAuthor!.getAvatar!.url!,
            user: liveMessages.getAuthor);
      } else if (liveMessages.getMessageType ==
          LiveMessagesModel.messageTypeJoin) {
        return messageAvatar(
          nameOrYou(liveMessages),
          "live_streaming.live_streaming_watching".tr(),
          liveMessages.getAuthor!.getAvatar!.url!,
          user: liveMessages.getAuthor,
        );
      } else if (liveMessages.getMessageType ==
          LiveMessagesModel.messageTypeComment) {
        return messageAvatar(
          nameOrYou(liveMessages),
          liveMessages.getMessage!,
          liveMessages.getAuthor!.getAvatar!.url!,
          user: liveMessages.getAuthor,
        );
      } else if (liveMessages.getMessageType ==
          LiveMessagesModel.messageTypeFollow) {
        return messageAvatar(
            nameOrYou(liveMessages),
            "live_streaming.new_follower".tr(),
            liveMessages.getAuthor!.getAvatar!.url!,
            user: liveMessages.getAuthor);
      } else if (liveMessages.getMessageType ==
          LiveMessagesModel.messageTypeGift) {
        return messageGift(
            nameOrYou(liveMessages),
            "live_streaming.new_gift".tr(),
            liveMessages.getGiftSent!.getGift!.getFile!.url!,
            liveMessages.getAuthor!.getAvatar!.url!,
            user: liveMessages.getAuthor);
      } else if (liveMessages.getMessageType == LiveMessagesModel.messageTypeLeave) {
        return messageAvatar(
            nameOrYou(liveMessages),
            "audio_chat.user_left_chat".tr(),
            liveMessages.getAuthor!.getAvatar!.url!,
            user: liveMessages.getAuthor);
      } else if (liveMessages.getMessageType ==
          LiveMessagesModel.messageTypeRemoved) {
        return messageAvatar(
          nameOrYou(liveMessages),
          "audio_chat.user_removed_from_chat".tr(),
          liveMessages.getAuthor!.getAvatar!.url!,
          user: liveMessages.getAuthor,
        );
      } else {
        return messageAvatar(nameOrYou(liveMessages), liveMessages.getMessage!,
            liveMessages.getAuthor!.getAvatar!.url!,
            user: liveMessages.getAuthor);
      }
    }
  }

  String nameOrYou(LiveMessagesModel liveMessage) {
    if (liveMessage.getAuthorId == widget.currentUser.objectId) {
      return "live_streaming.you_".tr();
    } else {
      return liveMessage.getAuthor!.getFullName!;
    }
  }

  Widget messageAvatar(String title, String message, avatarUrl,
      {UserModel? user}) {
    return ContainerCorner(
      borderRadius: 50,
      marginBottom: 5,
      colors: [Colors.black.withOpacity(0.5), Colors.black.withOpacity(0.02)],
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ContainerCorner(
            width: 30,
            height: 30,
            color: kRedColor1,
            borderRadius: 50,
            marginRight: 10,
            onTap: () {
              if (user != null &&
                  user.objectId != widget.currentUser.objectId!) {
                openBottomSheet(_showTheUser(user, false));
              }
            },
            child: ActionsHelper.photosWidgetCircle(avatarUrl,
                width: 10, height: 10, boxShape: BoxShape.circle),
          ),
          Flexible(
            child: Column(
              children: [
                RichText(
                    text: TextSpan(children: [
                      TextSpan(
                        text: title,
                        style: const TextStyle(
                          color: kWarninngColor,
                        ),
                      ),
                      const TextSpan(text: " "),
                      TextSpan(
                        text: message,
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget messageNoAvatar(String title, String message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 5),
      child: RichText(
          text: TextSpan(children: [
            TextSpan(
              text: title,
              style: const TextStyle(
                color: kWarninngColor,
              ),
            ),
            const TextSpan(text: " "),
            TextSpan(
              text: message,
              style: const TextStyle(
                color: Colors.white,
              ),
            ),
          ])),
    );
  }

  Widget messageGift(String title, String message, String giftUrl, avatarUrl,
      {UserModel? user}) {
    return ContainerCorner(
      borderRadius: 50,
      marginBottom: 5,
      onTap: () {
        if (user != null && user.objectId != widget.currentUser.objectId!) {
          openBottomSheet(_showTheUser(user, false));
        }
      },
      colors: [Colors.black.withOpacity(0.5), Colors.black.withOpacity(0.02)],
      child: Row(
        children: [
          ContainerCorner(
            width: 40,
            height: 40,
            color: kRedColor1,
            borderRadius: 50,
            marginRight: 10,
            marginLeft: 10,
            child: ActionsHelper.photosWidgetCircle(avatarUrl,
                width: 10, height: 10, boxShape: BoxShape.circle),
          ),
          Flexible(
            child: Column(
              children: [
                RichText(
                    text: TextSpan(children: [
                      TextSpan(
                        text: title,
                        style: const TextStyle(
                          color: kWarninngColor,
                        ),
                      ),
                      const TextSpan(text: " "),
                      TextSpan(
                        text: message,
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ])),
              ],
            ),
          ),
          const SizedBox(
            width: 5,
          ),
          SizedBox(
              width: 50,
              height: 50,
              child: Lottie.network(giftUrl,
                  width: 30, height: 30, animate: true, repeat: true)),
        ],
      ),
    );
  }

  sendGift(
      {required GiftsModel giftsModel, required UserModel receiver}) async {
    GiftsSentModel giftsSentModel = GiftsSentModel();
    giftsSentModel.setAuthor = widget.currentUser;
    giftsSentModel.setAuthorId = widget.currentUser.objectId!;

    giftsSentModel.setReceiver = receiver;
    giftsSentModel.setReceiverId = receiver.objectId!;

    giftsSentModel.setGift = giftsModel;
    giftsSentModel.setGiftId = giftsModel.objectId!;
    giftsSentModel.setCounterDiamondsQuantity = giftsModel.getCoins!;
    await giftsSentModel.save();

    QueryBuilder<LeadersModel> queryBuilder =
    QueryBuilder<LeadersModel>(LeadersModel());

    queryBuilder.whereEqualTo(
        LeadersModel.keyAuthorId, widget.currentUser.objectId!);
    ParseResponse parseResponse = await queryBuilder.query();

    if (parseResponse.success) {
      updateCurrentUser(giftsSentModel.getDiamondsQuantity!);

      if (parseResponse.results != null) {
        LeadersModel leadersModel =
        parseResponse.results!.first as LeadersModel;
        leadersModel.incrementDiamondsQuantity =
        giftsSentModel.getDiamondsQuantity!;
        leadersModel.setGiftsSent = giftsSentModel;
        await leadersModel.save();
      } else {
        LeadersModel leadersModel = LeadersModel();
        leadersModel.setAuthor = widget.currentUser;
        leadersModel.setAuthorId = widget.currentUser.objectId!;
        leadersModel.incrementDiamondsQuantity =
        giftsSentModel.getDiamondsQuantity!;
        leadersModel.setGiftsSent = giftsSentModel;
        await leadersModel.save();
      }

      sendMessage(LiveMessagesModel.messageTypeGift, "", widget.currentUser,
          giftsSent: giftsSentModel, giftReceiver: receiver);
    } else {
      //MainHelper.goBackToPreviousPage(context);
    }
  }

  updateCurrentUser(int coins) async {
    widget.currentUser.removeCredit = coins;
    ParseResponse response = await widget.currentUser.save();
    if (response.success && response.results != null) {
      widget.currentUser = response.results!.first as UserModel;
    }
  }

  updateCurrentUserCredit(int coins) async {
    widget.currentUser.removeCredit = coins;
    ParseResponse response = await widget.currentUser.save();
    if (response.success) {
      widget.currentUser = response.results!.first as UserModel;
    }
  }

  _secureScreen(bool isSecureScreen) async {
    if (isSecureScreen) {
      if (MainHelper.isAndroidPlatform()) {
        await FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
      }
    } else {
      if (MainHelper.isAndroidPlatform()) {
        await FlutterWindowManager.clearFlags(FlutterWindowManager.FLAG_SECURE);
      }
    }
  }

  addOrUpdateGiftSender(GiftsModel giftsModel) async {
    QueryBuilder<GiftsSenderModel> queryGiftSender =
    QueryBuilder<GiftsSenderModel>(GiftsSenderModel());

    queryGiftSender.whereEqualTo(
        GiftsSenderModel.keyAuthor, widget.currentUser);
    queryGiftSender.whereEqualTo(GiftsSenderModel.keyReceiverId,
        widget.mLiveStreamingModel!.getAuthorId);
    queryGiftSender.whereEqualTo(
        GiftsSenderModel.keyLiveId, liveStreamingModel.objectId!);

    ParseResponse parseResponse = await queryGiftSender.query();
    if (parseResponse.success) {
      if (parseResponse.results != null) {
        GiftsSenderModel giftsSenderModel =
        parseResponse.results!.first! as GiftsSenderModel;
        giftsSenderModel.addDiamonds = giftsModel.getCoins!;
        await giftsSenderModel.save();
      } else {
        GiftsSenderModel giftsSenderModel = GiftsSenderModel();
        giftsSenderModel.setAuthor = widget.currentUser;
        giftsSenderModel.setAuthorId = widget.currentUser.objectId!;
        giftsSenderModel.setAuthorName = widget.currentUser.getFullName!;

        giftsSenderModel.setReceiver = widget.mUser!;
        giftsSenderModel.setReceiverId = widget.mUser!.objectId!;

        giftsSenderModel.addDiamonds = giftsModel.getCoins!;

        giftsSenderModel.setLiveId = liveStreamingModel.objectId!;
        await giftsSenderModel.save();

        liveStreamingModel.addGiftsSenders = giftsSenderModel;
        liveStreamingModel.save();
      }
    }

    addOrUpdateGiftSenderGlobal(giftsModel);
  }

  addOrUpdateGiftSenderGlobal(GiftsModel giftsModel) async {
    QueryBuilder<GiftsSenderGlobalModel> queryGiftSender =
    QueryBuilder<GiftsSenderGlobalModel>(GiftsSenderGlobalModel());

    queryGiftSender.whereEqualTo(
        GiftsSenderModel.keyAuthorId, widget.currentUser);
    queryGiftSender.whereEqualTo(
        GiftsSenderModel.keyReceiverId, widget.mUser!.objectId);

    ParseResponse parseResponse = await queryGiftSender.query();
    if (parseResponse.success) {
      if (parseResponse.results != null) {
        GiftsSenderGlobalModel giftsSenderModel =
        parseResponse.results!.first! as GiftsSenderGlobalModel;
        giftsSenderModel.addDiamonds = giftsModel.getCoins!;
        await giftsSenderModel.save();
      } else {
        GiftsSenderGlobalModel giftsSenderModel = GiftsSenderGlobalModel();
        giftsSenderModel.setAuthor = widget.currentUser;
        giftsSenderModel.setAuthorId = widget.currentUser.objectId!;
        giftsSenderModel.setAuthorName = widget.currentUser.getFullName!;

        giftsSenderModel.setReceiver = widget.mUser!;
        giftsSenderModel.setReceiverId = widget.mUser!.objectId!;

        giftsSenderModel.addDiamonds = giftsModel.getCoins!;

        await giftsSenderModel.save();
      }
    }
  }

  setupGiftSendersLiveQuery() async {
    QueryBuilder<GiftsSenderModel> queryGiftSender =
    QueryBuilder<GiftsSenderModel>(GiftsSenderModel());
    queryGiftSender.whereEqualTo(
        GiftsSenderModel.keyLiveId, liveStreamingModel.objectId!);
    queryGiftSender.includeObject(
        [GiftsSenderModel.keyAuthor, GiftsSenderModel.keyAuthor]);

    subscription = await liveQuery.client.subscribe(queryGiftSender);

    subscription!.on(LiveQueryEvent.update, (GiftsSenderModel value) async {
      if (kDebugMode) {
        print('*** UPDATE ***');
      }

      setState(() {});
    });

    subscription!.on(LiveQueryEvent.enter, (GiftsSenderModel value) {
      if (kDebugMode) {
        print('*** ENTER ***');
      }

      setState(() {});
    });
  }

  void openReportMessage(UserModel author,
      LiveStreamingModel liveStreamingModel, bool isStreamer) async {
    showModalBottomSheet(
        context: (context),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        enableDrag: true,
        isDismissible: true,
        builder: (context) {
          return _showReportMessageBottomSheet(
              author, liveStreamingModel, isStreamer);
        });
  }

  Widget _showReportMessageBottomSheet(
      UserModel author, LiveStreamingModel streamingModel, bool isStreamer) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        color: const Color.fromRGBO(0, 0, 0, 0.001),
        child: GestureDetector(
          onTap: () {},
          child: DraggableScrollableSheet(
            initialChildSize: 0.45,
            minChildSize: 0.1,
            maxChildSize: 1.0,
            builder: (_, controller) {
              return StatefulBuilder(builder: (context, setState) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(25.0),
                      topRight: Radius.circular(25.0),
                    ),
                  ),
                  child: ContainerCorner(
                    radiusTopRight: 20.0,
                    radiusTopLeft: 20.0,
                    color: MainHelper.isDarkMode(context)
                        ? kContentColorLightTheme
                        : Colors.white,
                    child: Column(
                      children: [
                        const ContainerCorner(
                          color: kGreyColor1,
                          width: 50,
                          marginTop: 5,
                          borderRadius: 50,
                          marginBottom: 10,
                        ),
                        TextWithTap(
                          isStreamer
                              ? "live_streaming.report_live".tr()
                              : "live_streaming.report_live_user".tr(
                              namedArgs: {"name": author.getFirstName!}),
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                          marginBottom: 50,
                        ),
                        Column(
                          children: List.generate(
                              MainHelper.getReportCodeMessageList().length,
                                  (index) {
                                String code =
                                MainHelper.getReportCodeMessageList()[index];

                                return TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    if (kDebugMode) {
                                      print("Message: ${MainHelper.getReportMessage(code)}");
                                    }
                                    _saveReport(
                                        MainHelper.getReportMessage(code), author,
                                        live: isStreamer ? streamingModel : null);
                                  },
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          TextWithTap(
                                            MainHelper.getReportMessage(code),
                                            color: kGrayColor,
                                            fontSize: 15,
                                            marginBottom: 5,
                                          ),
                                          const Icon(
                                            Icons.arrow_forward_ios,
                                            size: 18,
                                            color: kGrayColor,
                                          ),
                                        ],
                                      ),
                                      const Divider(
                                        height: 1.0,
                                      )
                                    ],
                                  ),
                                );
                              }),
                        ),
                        ContainerCorner(
                          marginTop: 30,
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: TextWithTap(
                              "cancel".tr().toUpperCase(),
                              color: kGrayColor,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              });
            },
          ),
        ),
      ),
    );
  }

  _saveReport(String reason, UserModel? user,
      {LiveStreamingModel? live}) async {
    MainHelper.showLoadingDialog(context);

    ParseResponse response = await ActionsHelper.report(
        type: ReportModel.reportTypeLiveStreaming,
        message: reason,
        accuser: widget.currentUser,
        accused: user!,
        liveStreamingModel: live);
    if (response.success) {
      MainHelper.hideLoadingDialog(context);

      MainHelper.showAppNotificationAdvanced(
          context: context,
          user: widget.currentUser,
          title: "live_streaming.report_done".tr(),
          message: "live_streaming.report_done_explain".tr(),
          isError: false);
    } else {
      MainHelper.hideLoadingDialog(context);
      MainHelper.showAppNotificationAdvanced(
          context: context,
          title: "error".tr(),
          message: "live_streaming.report_live_error".tr(),
          isError: true);
    }
  }

  Widget _showListOfViewers() {
    QueryBuilder<UserModel> query = QueryBuilder(UserModel.forQuery());
    query.whereContainedIn(UserModel.keyObjectId,
        liveStreamingModel.getViewersId as List<dynamic>); //globalList

    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        color: const Color.fromRGBO(0, 0, 0, 0.001),
        child: GestureDetector(
          onTap: () {},
          child: DraggableScrollableSheet(
            initialChildSize: 0.67,
            minChildSize: 0.1,
            maxChildSize: 1.0,
            builder: (_, controller) {
              return StatefulBuilder(builder: (context, setState) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(25.0),
                      topRight: Radius.circular(25.0),
                    ),
                  ),
                  child: Scaffold(
                    backgroundColor: kTransparentColor,
                    appBar: AppBar(
                      backgroundColor: kTransparentColor,
                      title: TextWithTap(
                        isBroadcaster
                            ? "live_streaming.live_viewers".tr().toUpperCase()
                            : "live_streaming.live_viewers_gift"
                            .tr()
                            .toUpperCase(),
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      centerTitle: true,
                      leading: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close,
                        ),
                      ),
                    ),
                    body: ParseLiveListWidget<UserModel>(
                      query: query,
                      reverse: false,
                      lazyLoading: false,
                      shrinkWrap: true,
                      duration: const Duration(milliseconds: 30),
                      childBuilder: (BuildContext context,
                          ParseLiveListElementSnapshot<UserModel> snapshot) {
                        if (snapshot.hasData) {
                          UserModel user = snapshot.loadedData as UserModel;

                          return Padding(
                            padding: const EdgeInsets.only(
                                bottom: 7, left: 10, right: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: ContainerCorner(
                                    onTap: () {
                                      if (widget.currentUser.objectId! ==
                                          user.objectId!) {
                                        return;
                                      }
                                      Navigator.of(context).pop();
                                      openBottomSheet(
                                          _showTheUser(user, false));
                                    },
                                    child: Row(
                                      children: [
                                        ActionsHelper.avatarWidget(
                                          user,
                                          width: 45,
                                          height: 45,
                                        ),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            children: [
                                              TextWithTap(
                                                user.getFullName!,
                                                marginLeft: 10,
                                                fontSize: 17,
                                                fontWeight: FontWeight.w500,
                                                color: Colors.white,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Visibility(
                                                visible:
                                                user.getCreditsSent != null,
                                                //visible:  giftSenderList.contains(user.objectId),
                                                child: Padding(
                                                  padding: const EdgeInsets.only(
                                                      left: 10, right: 10),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                    mainAxisSize:
                                                    MainAxisSize.min,
                                                    crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                    children: [
                                                      ContainerCorner(
                                                        marginTop: 5,
                                                        child: Row(
                                                          children: [
                                                            SvgPicture.asset(
                                                              "assets/svg/ic_coin_with_star.svg",
                                                              height: 16,
                                                            ),
                                                            TextWithTap(
                                                              user.getCreditsSent
                                                                  .toString(),
                                                              //giftSenderAuthor[].getDiamonds.toString(),
                                                              fontSize: 13,
                                                              marginLeft: 5,
                                                              fontWeight:
                                                              FontWeight.bold,
                                                              color: Colors.white,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Visibility(
                                  visible: widget.currentUser.objectId! !=
                                      user.objectId!,
                                  child: ContainerCorner(
                                    marginLeft: 10,
                                    marginRight: 6,
                                    color: widget.currentUser.getFollowing!
                                        .contains(user.objectId)
                                        ? Colors.black.withOpacity(0.4)
                                        : kPrimaryColor,
                                    borderRadius: 50,
                                    height: 35,
                                    width: 35,
                                    onTap: () {
                                      if (widget.currentUser.getFollowing!
                                          .contains(user.objectId)) {
                                        return;
                                      }

                                      follow(user);
                                    },
                                    child: ContainerCorner(
                                        color: kTransparentColor,
                                        marginAll: 5,
                                        height: 35,
                                        width: 35,
                                        child: Center(
                                          child: Icon(
                                            widget.currentUser.getFollowing!
                                                .contains(user.objectId)
                                                ? Icons.done
                                                : Icons.add,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        )),
                                  ),
                                ),
                              ],
                            ),
                          );
                        } else {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                      },
                      queryEmptyElement: Center(
                        child: noViewers(),
                      ),
                      listLoadingElement: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  ),
                );
              });
            },
          ),
        ),
      ),
    );
  }

  Widget noViewers(){
    return Center(
      child: TextWithTap(
        "live_streaming.no_viewer_yet_title".tr(),
        color: Colors.white,
        fontSize: 15,
      ),
    );
  }

  setupLiveMessage(String objectId) async {
    if (kDebugMode) {
      print("Gifts Live init");
    }

    QueryBuilder<LiveMessagesModel> queryBuilder =
    QueryBuilder<LiveMessagesModel>(LiveMessagesModel());
    queryBuilder.whereEqualTo(
        LiveMessagesModel.keyLiveStreamingId, liveMessageObjectId);
    queryBuilder.whereEqualTo(
        LiveMessagesModel.keyMessageType, LiveMessagesModel.messageTypeGift);

    queryBuilder.includeObject(
        [LiveMessagesModel.keyGiftSent, LiveMessagesModel.keyGiftSentGift]);

    subscription = await liveQuery.client.subscribe(queryBuilder);

    subscription!.on(LiveQueryEvent.create,
            (LiveMessagesModel liveMessagesModel) async {
          showGift(liveMessagesModel.getGiftId!);
        });
  }

  showGift(String objectId) async {
    await player.setAsset("assets/audio/shake_results.mp3");

    QueryBuilder<GiftsModel> queryBuilder =
    QueryBuilder<GiftsModel>(GiftsModel());
    queryBuilder.whereEqualTo(GiftsModel.keyObjectId, objectId);
    ParseResponse parseResponse = await queryBuilder.query();

    if (parseResponse.success) {
      GiftsModel gift = parseResponse.results!.first! as GiftsModel;

      setState(() {
        liveGiftReceivedUrl = gift.getFile!.url!;
      });

      player.play();

      Future.delayed(const Duration(seconds: Setup.maxSecondsToShowBigGift), () {
        setState(() {
          liveGiftReceivedUrl = "";
        });

        player.stop();
      });
    }
  }


  // ========= Audio Chat Users LiveQuery ==========
  setupControlAudioChatUsersLiveQuery() async {
    QueryBuilder<AudioChatUsersModel> query =
    QueryBuilder<AudioChatUsersModel>(AudioChatUsersModel());
    query.whereEqualTo(AudioChatUsersModel.keyJoinedUserId,
        widget.currentUser.objectId);
    query.whereEqualTo(AudioChatUsersModel.keyLiveStreamingId ,
      widget.mLiveStreamingModel!.objectId);

    audioChatSubscription = await liveQuery.client.subscribe(query);

    audioChatSubscription!.on(LiveQueryEvent.update, (AudioChatUsersModel value) async {

      _muteOrUnMuteFromMainDevice(value.getIsAudioEnabled!);

    });

    audioChatSubscription!.on(LiveQueryEvent.enter, (LiveStreamingModel value) {
      setState(() {});
    });
  }

  _muteOrUnMuteFromMainDevice(bool isAudioEnabled){
    setState(() {
      muted = isAudioEnabled == true ? false : true;
    });
    _engine.muteLocalAudioStream(muted);
  }

}
