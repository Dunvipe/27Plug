import 'dart:async';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:challenge/utilities/main_utilities/colors.dart';
import 'package:challenge/widgets/custom_widgets/text_with_tap.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/foundation.dart';

import '../../../models/ChallengeModel.dart';
import '../../../models/UserModel.dart';
import '../../../models/VideoModel.dart';
import '../../../utilities/helper_classes/actions_helper.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../utilities/main_utilities/size.dart';
import '../../../widgets/components_widgets/custom_container.dart';
import '../../../widgets/custom_widgets/container_with_corner.dart';
import '../profile_pages/profile_page.dart';
import '../profile_pages/user_profile_page.dart';
import 'create_normal_challenge_page.dart';

class WatchChallengePage extends StatefulWidget {
  static String route = "challenge/watch";

  final UserModel? currentUser;
  final ChallengeModel? challenge;

  const WatchChallengePage({
    super.key,
    this.currentUser,
    this.challenge,
  });

  @override
  State<WatchChallengePage> createState() => _WatchChallengePageState();
}

class _WatchChallengePageState extends State<WatchChallengePage> {
  List<dynamic> allReplies = [];
  bool noResultFound = false;

  late VideoPlayerController _controller;
  int viewsCount = 0;
  bool isPlaying = true;
  bool hasSelectedWinner = false;

  late ChallengeModel currentChallenge;

  _getAllReplies() async {
    QueryBuilder<ChallengeModel> query =
        QueryBuilder<ChallengeModel>(ChallengeModel());

    query.whereEqualTo(ChallengeModel.keyIsReply, true);
    query.whereEqualTo(
        ChallengeModel.keyStatus, ChallengeModel.approvedChallenge);
    query.whereEqualTo(ChallengeModel.keyHashtag, widget.challenge!.getHashtag);

    /*query.whereValueExists(ChallengeModel.keyChallengerVideo,true);
    query.whereEqualTo(ChallengeModel.keyOriginalChallengeId,
        widget.challenge!.objectId);*/

    query.includeObject([
      ChallengeModel.keyAuthor,
      ChallengeModel.keyChallengeVideo,
    ]);

    ParseResponse response = await query.query();

    if (response.success && response.results != null) {
      setState(() {
        allReplies = response.results!;
      });
    } else {
      setState(() {
        noResultFound = true;
      });
    }
  }

  _setCurrentVideo(ChallengeModel challenge) {
    if (challenge.objectId != widget.challenge!.objectId &&
        _controller.value.isPlaying) {
      _controller.pause();
    }

    setState(() {
      currentChallenge = challenge;
    });

    initController(challenge.getChallengeVideo!);
  }

  void initController(VideoModel video) {
    try {
      _controller = VideoPlayerController.networkUrl(Uri.parse(
        video.getVideo != null ? '${video.getVideo!.url}' : '${video.getUrl}',
      ))
        ..addListener(() {
          setState(() {});
        })
        ..setLooping(true)
        ..initialize().then((_) {
          _controller.play();
          _startViewTimer(video);
        }).catchError((error) {
          if (kDebugMode) {
            print('Error initializing video: $error');
          }
        });
    } catch (e) {
      if (kDebugMode) {
        print('Error creating controller: $e');
      }
    }
  }

  void _startViewTimer(VideoModel video) {
    Timer(
      Duration(seconds: (_controller.value.duration.inSeconds.round() ~/ 2)),
      () {
        if (video.getAuthor!.objectId != widget.currentUser!.objectId) {
          addViews(video);
        }
      },
    );
  }

  addViews(VideoModel video) async {
    if (!video.getViews!.contains(widget.currentUser!.objectId)) {
      video.setViews = widget.currentUser!.objectId.toString();
    }

    viewsCount = video.getViewsCount ?? 0;
    video.setViewsCount = viewsCount + 1;

    await video.save();
  }

  playOrPauseVideo() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
        isPlaying = false;
      } else {
        _controller.play();
        isPlaying = true;
      }
    });
  }

  pauseVideo() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
        isPlaying = false;
      }
    });
  }

  playVideo() {
    setState(() {
      if (!_controller.value.isPlaying) {
        _controller.play();
        isPlaying = true;
      }
    });
  }

  bool _isMe(UserModel author) {
    return author.objectId == widget.currentUser!.objectId;
  }

  bool _isChallengeAuthor() {
    return widget.challenge!.getAuthor!.objectId ==
        currentChallenge.getAuthor!.objectId;
  }

  bool _mayParticipate() {
    return !widget.challenge!.getParticipants
            .contains(widget.currentUser!.objectId) &&
        !(widget.challenge!.getAuthor!.objectId ==
            widget.currentUser!.objectId);
  }

  void _checkWinner() {
    setState(() {
      hasSelectedWinner = widget.challenge!.getHasWinner ?? false;
    });
  }

  void selectWinner(UserModel winner) {
    MainHelper.hideLoadingDialog(context);

    MainHelper.showAvatarOptionAlert(
        context: context,
        message: "challenges.select_winner_message".tr(),
        title: "challenges.select_winner_title".tr(),
        user: winner,
        onPressed: () {
          widget.challenge!.setHasWinner = true;
          widget.challenge!.setWinner = winner;
          widget.challenge!.setWinnerId = winner.objectId!;

          widget.challenge!.save();

          setState(() {
            hasSelectedWinner = true;
          });

          MainHelper.showAppNotificationAdvanced(
            context: context,
            title: "challenges.winner_selected".tr(),
            message: "challenges.winner_selected_description".tr(),
            isError: false,
          );
        });
  }

  @override
  void initState() {
    _getAllReplies();
    _setCurrentVideo(widget.challenge!);
    _checkWinner();
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Stack(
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
              child: ContainerCorner(
                width: screenSize.width,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        const BackButton(color: kContentColorDarkTheme,),
                        Expanded(
                          child: TextWithTap(
                            "#${widget.challenge!.getHashtag!}",
                            color: kContentColorDarkTheme,
                            fontSize: screenSize.height * 0.02,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        IconButton(
                          onPressed: () => showChallengeInfo(),
                          icon: const Icon(
                            Icons.info_outline,
                            color: kContentColorDarkTheme,
                          ),
                        ),
                        Visibility(
                          visible: _isChallengeAuthor() &&
                            allReplies.isNotEmpty &&
                            !hasSelectedWinner &&
                            widget.challenge!.isRewardEnabled == true,
                          child: IconButton(
                            onPressed: () => showAllParticipants(),
                            icon: const Icon(
                              Icons.emoji_events_outlined,
                              color: kContentColorDarkTheme,
                            ),
                          ),
                        ),
                      ],
                    ),
                    _currentChallenge(),
                    if (allReplies.isEmpty && !noResultFound) _loading(),
                    if (noResultFound) _noReplies(),
                    if (allReplies.isNotEmpty) _allRelatedChallenges(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _currentChallenge() {
    return Column(
      children: [
        ContainerCorner(
          height: screenSize.height * 0.55,
          width: screenSize.width * 0.9,
          borderRadius: 10,
          borderColor: kPrimaryColor.withOpacity(0.25),
          child: Stack(
            children: [
              ContainerCorner(
                onTap: () => playOrPauseVideo(),
                borderRadius: 10,
                color: Colors.black.withOpacity(0.99),
                child: GestureDetector(
                  onDoubleTapDown: (details) {
                    final double width = context.size!.width;
                    final double dx = details.globalPosition.dx;

                    if (dx < width / 2) {
                      final Position = _controller.value.position -
                          const Duration(seconds: 10);
                      _controller.seekTo(Position);
                    } else {
                      final Position = _controller.value.position +
                          const Duration(seconds: 10);
                      _controller.seekTo(Position);
                    }
                  },
                  child: Center(
                    child: ContainerCorner(child: videoPlayer()),
                  ),
                ),
              ),
              Visibility(
                visible: !isPlaying,
                child: Align(
                  alignment: Alignment.center,
                  child: ContainerCorner(
                    onTap: () => playOrPauseVideo(),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white.withOpacity(0.6),
                      size: screenSize.width * 0.13,
                    ).animate().fadeIn(),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: screenSize.width * 0.05,
            vertical: screenSize.height * 0.01,
          ),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    ContainerCorner(
                      onTap: () {
                        pauseVideo();

                        MainHelper.goToNavigatorScreen(
                          context,
                          _isMe(currentChallenge.getAuthor!)
                              ? ProfilePage(
                                  currentUser: currentChallenge.getAuthor!,
                                  leadingEnabled: true,
                                )
                              : UserProfilePage(
                                  currentUser: widget.currentUser,
                                  mUser: currentChallenge.getAuthor!),
                          back: true,
                        );
                      },
                      width: screenSize.height * 0.05,
                      height: screenSize.height * 0.05,
                      child: ActionsHelper.avatarWidget(
                        currentChallenge.getAuthor!,
                        height: screenSize.height * 0.05,
                        width: screenSize.height * 0.05,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 6.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextWithTap(
                            "@${currentChallenge.getAuthor!.getUsername}",
                            color: kContentColorDarkTheme,
                            fontSize: screenSize.height * 0.017,
                            textAlign: TextAlign.center,
                          ),
                          TextWithTap(
                            _isChallengeAuthor()
                                ? "challenges.author_".tr()
                                : "challenges.participant_".tr(),
                            color: kContentColorDarkTheme.withOpacity(0.6),
                            fontSize: screenSize.height * 0.015,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Visibility(
                visible: _mayParticipate(),
                child: ContainerCorner(
                  onTap: () {
                    pauseVideo();

                    MainHelper.goToNavigatorScreen(
                      context,
                      CreateNormalChallengePage(
                        currentUser: widget.currentUser,
                        challenge: widget.challenge,
                        isReply: true,
                      ),
                    );
                  },
                  color: kPrimaryColor,
                  borderRadius: 10,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    child: Center(
                      child: TextWithTap(
                        "challenges.participate_".tr(),
                        color: kContentColorDarkTheme,
                        fontSize: screenSize.height * 0.015,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget videoPlayer() {
    return _controller.value.isInitialized
        ? Stack(
            alignment: Alignment.bottomCenter,
            children: [
              AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              ),
              VideoProgressIndicator(
                _controller,
                allowScrubbing: true,
                colors: VideoProgressColors(
                  playedColor: kPrimaryColor,
                  bufferedColor: Colors.white.withOpacity(0.2),
                  backgroundColor: Colors.white.withOpacity(0.1),
                ),
              ),
            ],
          )
        : _videoThumbnail();
  }

  Widget _videoThumbnail() {
    return Stack(
      children: [
        CachedNetworkImage(
            imageUrl: currentChallenge.getChallengeVideo!.getThumbnail!.url!,
            imageBuilder: (context, imageProvider) => Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.rectangle,
                    image: DecorationImage(
                        image: imageProvider, fit: BoxFit.contain),
                  ),
                ),
            placeholder: (context, url) => MainHelper.appLoading(),
            errorWidget: (context, url, error) => MainHelper.appLoading()),
      ],
    );
  }

  Widget playerLoading() {
    return FadeShimmer(
      fadeTheme: FadeTheme.dark,
      height: screenSize.height * 0.6,
      width: screenSize.width * 0.9,
      radius: 10,
      highlightColor: kContentColorDarkTheme.withOpacity(0.25),
      baseColor: kContentColorDarkTheme.withOpacity(0.15),
    );
  }

  Widget _loading() {
    return Padding(
      padding: EdgeInsets.only(
          left: screenSize.height * 0.02, top: screenSize.width * 0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
              right: screenSize.width * 0.02,
              bottom: 10,
            ),
            child: FadeShimmer(
              fadeTheme: FadeTheme.dark,
              width: screenSize.width * 0.5,
              height: 20,
              radius: 5,
              highlightColor: kContentColorDarkTheme.withOpacity(0.25),
              baseColor: kContentColorDarkTheme.withOpacity(0.15),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(4, (index) {
                return Padding(
                  padding: EdgeInsets.only(
                    right: screenSize.width * 0.02,
                  ),
                  child: FadeShimmer(
                    fadeTheme: FadeTheme.dark,
                    height: screenSize.height * 0.17,
                    width: screenSize.height * 0.13,
                    radius: 10,
                    highlightColor: kContentColorDarkTheme.withOpacity(0.25),
                    baseColor: kContentColorDarkTheme.withOpacity(0.15),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _allRelatedChallenges() {
    return Padding(
      padding: EdgeInsets.only(top: screenSize.width * 0.02),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: screenSize.height * 0.025,
              right: screenSize.height * 0.025,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextWithTap(
                    "challenges.replies_".tr(),
                    color: kContentColorDarkTheme,
                    marginBottom: 10,
                    fontSize: screenSize.height * 0.0185,
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    TextWithTap(
                      "${allReplies.length}",
                      fontSize: screenSize.height * 0.019,
                      color: kContentColorDarkTheme.withOpacity(0.85),
                    ),
                    const SizedBox(
                      width: 3,
                    ),
                    Image.asset(
                      "assets/images/ic_participants.png",
                      color: kContentColorDarkTheme.withOpacity(0.85),
                      width: screenSize.height * 0.022,
                    ),
                  ],
                )
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(allReplies.length, (index) {
                ChallengeModel challenge = allReplies[index];

                return Padding(
                  padding: EdgeInsets.only(
                    left: index == 0
                        ? screenSize.width * 0.05
                        : screenSize.width * 0.001,
                  ),
                  child: _challengeWidget(challenge),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _challengeWidget(ChallengeModel challenge) {
    return ContainerCorner(
      onTap: () => _setCurrentVideo(challenge),
      height: screenSize.height * 0.17,
      width: screenSize.height * 0.13,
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
                      height: screenSize.height * 0.05,
                      width: screenSize.height * 0.05,
                      borderRadius: 100,
                      borderColor: kPrimaryColor,
                      child: ActionsHelper.avatarWidget(
                        challenge.getAuthor!,
                        height: screenSize.height * 0.05,
                        width: screenSize.height * 0.05,
                      ),
                    ),
                    SizedBox(
                      width: screenSize.height * 0.03,
                    ),
                    Visibility(
                      visible: challenge.getReplies != null,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          TextWithTap(
                            "${challenge.getReplies}",
                            fontSize: screenSize.height * 0.013,
                            color: kContentColorDarkTheme.withOpacity(0.85),
                          ),
                          const SizedBox(
                            width: 3,
                          ),
                          Image.asset(
                            "assets/images/ic_participants.png",
                            color: kContentColorDarkTheme.withOpacity(0.85),
                            width: screenSize.height * 0.016,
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
              "@${challenge.getAuthor!.getUsername}",
              color: kContentColorDarkTheme,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              fontSize: screenSize.height * 0.014,
              fontWeight: FontWeight.w700,
            ),
          ),
          Positioned(
            top: 2,
            right: 4,
            child: Icon(
              Icons.emoji_events,
              color: kContentColorDarkTheme,
              size: screenSize.height * 0.025,
            ),
          ),
        ],
      ),
    );
  }

  Widget _noReplies() {
    return Padding(
      padding: EdgeInsets.only(top: screenSize.width * 0.22),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextWithTap(
            "challenges.no_replies_message".tr(),
            color: kContentColorDarkTheme,
            fontSize: screenSize.height * 0.0185,
          ),
        ],
      ),
    );
  }

  // ====================== Bottom Sheet with info ===========================
  void showChallengeInfo() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      builder: (context) {
        return SizedBox(
          child: DraggableScrollableSheet(
            initialChildSize: 0.5,
            minChildSize: 0.5,
            maxChildSize: 1.0,
            builder: (BuildContext context, scrollController) {
              return StatefulBuilder(builder: (context, setState) {
                return Stack(
                  children: [
                    CustomContainer(
                      borderWidth: 0,
                      color: kTransparentColor,
                      width: screenSize.width,
                      imageDecoration: "assets/images/app_bg.png",
                    ),
                    ClipRRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                        child: CustomContainer(
                          width: screenSize.width,
                        ),
                      ),
                    ),
                    ContainerCorner(
                      color: kTransparentColor,
                      width: screenSize.width,
                      child: Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _infoTitleAndDescription(
                                    text: "challenges.author_".tr(),
                                    description:
                                        "@${widget.challenge!.getAuthor!.getUsername!}",
                                  ),
                                  _infoTitleAndDescription(
                                    text: "challenges.title_".tr(),
                                    description: widget.challenge!.getTitle!,
                                  ),
                                  _infoTitleAndDescription(
                                    text: "challenges.description_".tr(),
                                    description:
                                        widget.challenge!.getDescription!,
                                  ),
                                  if (widget.challenge!.isRewardEnabled == true)
                                    _infoTitleAndDescription(
                                      text: "challenges.reward_".tr(),
                                      description: widget.challenge!.getReward!,
                                    ),
                                  if (widget.challenge!.isDeadlineEnabled ==
                                      true)
                                    _infoTitleAndDescription(
                                      text: "challenges.deadline_".tr(),
                                      description: DateFormat.yMMMd().format(
                                          widget.challenge!.getDeadline!),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            right: 10,
                            top: 10,
                            child: GestureDetector(
                              onTap: () =>
                                  MainHelper.hideLoadingDialog(context),
                              child: const Icon(
                                Icons.close,
                                color: kContentColorDarkTheme,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              });
            },
          ),
        );
      },
    );
  }

  void showAllParticipants() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      builder: (context) {
        return SizedBox(
          child: DraggableScrollableSheet(
            initialChildSize: 0.5,
            minChildSize: 0.5,
            maxChildSize: 1.0,
            builder: (BuildContext context, scrollController) {
              return StatefulBuilder(builder: (context, setState) {
                return Stack(
                  children: [
                    CustomContainer(
                      borderWidth: 0,
                      color: kTransparentColor,
                      width: screenSize.width,
                      imageDecoration: "assets/images/app_bg.png",
                    ),
                    ClipRRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                        child: CustomContainer(
                          width: screenSize.width,
                        ),
                      ),
                    ),
                    ContainerCorner(
                      color: kTransparentColor,
                      width: screenSize.width,
                      child: Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextWithTap(
                                  "challenges.select_winner".tr(),
                                  color: kContentColorDarkTheme,
                                  fontSize: screenSize.height * 0.02,
                                  fontWeight: FontWeight.bold,
                                ),
                                const SizedBox(height: 20),
                                Expanded(
                                  child: ListView.builder(
                                    itemCount: allReplies.length,
                                    itemBuilder: (context, index) {
                                      ChallengeModel reply = allReplies[index];
                                      return _replyItem(reply);
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            right: 10,
                            top: 10,
                            child: GestureDetector(
                              onTap: () =>
                                  MainHelper.hideLoadingDialog(context),
                              child: const Icon(
                                Icons.close,
                                color: kContentColorDarkTheme,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              });
            },
          ),
        );
      },
    );
  }

  Widget _replyItem(ChallengeModel reply) {
    return ContainerCorner(
      onTap: () => selectWinner(reply.getAuthor!),
      marginBottom: 10,
      child: Row(
        children: [
          CustomContainer(
            height: screenSize.height * 0.06,
            width: screenSize.height * 0.06,
            borderRadius: 100,
            borderColor: kPrimaryColor,
            child: ActionsHelper.avatarWidget(
              reply.getAuthor!,
              height: screenSize.height * 0.06,
              width: screenSize.height * 0.06,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextWithTap(
              "@${reply.getAuthor!.getFullName}",
              color: kContentColorDarkTheme,
              fontSize: screenSize.height * 0.018,
            ),
          ),
          IconButton(
            onPressed: () => selectWinner(reply.getAuthor!),
            icon: Icon(
              widget.challenge!.getWinnerId == reply.getAuthor!.objectId
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: kPrimaryColor,
              size: screenSize.height * 0.03,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTitleAndDescription({
    required String text,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextWithTap(
            text,
            color: kContentColorDarkTheme,
            fontSize: screenSize.height * 0.018,
            fontWeight: FontWeight.w500,
          ),
          TextWithTap(
            description,
            color: kContentColorDarkTheme.withOpacity(0.6),
            fontSize: screenSize.height * 0.018,
          ),
        ],
      ),
    );
  }
}
