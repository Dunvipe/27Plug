// ignore_for_file: must_be_immutable
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:challenge/views/home/settings_pages/settings_page.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:challenge/utilities/helper_classes/actions_helper.dart';
import 'package:challenge/utilities/helper_classes/main_helper.dart';
import 'package:challenge/models/CategoryModel.dart';
import 'package:challenge/models/ChallengeModel.dart';
import 'package:challenge/models/UserModel.dart';
import 'package:challenge/models/VideoModel.dart';
import 'package:challenge/widgets/custom_widgets/container_with_corner.dart';
import 'package:challenge/utilities/main_utilities/colors.dart';
import 'package:challenge/widgets/custome_drawer.dart';
import 'package:expandable_text/expandable_text.dart';

import '../../../configurations/global_config.dart';
import '../../../widgets/components_widgets/custom_text.dart';
import '../../../widgets/custom_widgets/button_with_icon.dart';
import '../../../widgets/custom_widgets/text_with_tap.dart';
import '../challenge_pages/watch_challenge_page.dart';
import '../reels_page/watch_reels_page.dart';
import '../stories_page/story_type_chooser_page.dart';
import 'followers_page.dart';
import 'followings_page.dart';

class ProfilePage extends StatefulWidget {
  static String route = '/profile';
  UserModel? currentUser; // receive the current user's data
  bool? leadingEnabled;

  ProfilePage({Key? key, this.currentUser, this.leadingEnabled})
      : super(key: key);

  @override
  // ignore: library_private_types_in_public_api
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with TickerProviderStateMixin {
  get size => MediaQuery.of(context).size;
  AnimationController? _animationController;

  int challenges = 0;
  List<dynamic> allCategories = [];

  int _pageIndex = 0;

  _togglePageIndex(int index) {
    setState(() {
      _pageIndex = index;
    });
  }

  @override
  void initState() {
    _animationController = AnimationController.unbounded(vsync: this);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      /*endDrawer: CustomDrawer(
        currentUser: widget.currentUser,
      ),*/
      appBar: AppBar(
        elevation: 0,
        automaticallyImplyLeading: false,
        backgroundColor: kTransparentColor,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Visibility(
              visible: widget.leadingEnabled == true ? true : false,
              child: const BackButton(
                color: kContentColorDarkTheme,
              ),
            ),
            ContainerCorner(
              width: size.height * 0.08,
              height: size.height * 0.08,
              marginRight: 5,
              child: Padding(
                padding: const EdgeInsets.only(top: 4.5, bottom: 4.5),
                child: ActionsHelper.avatarWidget(
                  widget.currentUser!,
                  height: size.height * 0.08,
                  width: size.height * 0.08,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextWithTap(
                    "${widget.currentUser!.getFirstName ?? ""} "
                    "${widget.currentUser!.getLastName ?? ""} ",
                    fontSize: size.height * 0.018,
                    color: kContentColorDarkTheme,
                    fontWeight: FontWeight.w600,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  TextWithTap(
                    "@${widget.currentUser!.getUsername ?? ""}",
                    fontSize: size.height * 0.013,
                    color: kContentColorDarkTheme,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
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
    return Container(
      height: size.height,
      width: size.width,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/images/app_bg.png"),
          fit: BoxFit.cover,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            right: size.width / 20,
            left: size.width / 20,
          ),
          child: /*widget.currentUser!.getIsViewer!
              ? _displayViewersInfo()
              : */
              _displayPluggersInfo(),
        ),
      ),
    );
  }

  Widget _displayPluggersInfo() {
    return ListView(
      children: [
        showUserInfo(),
        displayTabs(),
      ],
    );
  }

  Widget line() {
    return ContainerCorner(
      borderWidth: 0.5,
      marginBottom: 7.0,
      marginTop: 7.0,
      borderColor: Colors.white,
      width: size.width,
    );
  }

  Widget button(String label,
      {double? fontSize,
      FontWeight? fontWeight,
      Widget? page,
      String? route,
      String? message,
      bool? isPoPup}) {
    return GestureDetector(
      onTap: () {
        if (page != null) {
          MainHelper.goToNavigatorScreen(
            context,
            page,
          );
        } else if (route != null) {
          MainHelper.goToNavigator(context, route);
        } else if (message != null) {
          MainHelper.showAppNotificationAdvanced(
            title: message,
            context: context,
            isError: false,
          );
        } else if (isPoPup!) {
          MainHelper.showDialogLivEend(
            context: context,
            title: 'profile_screen.market'.tr(),
            confirmButtonText: 'ok'.tr(),
            message: 'profile_screen.market_unavailable'.tr(),
            onPressed: () {
              MainHelper.hideLoadingDialog(context);
            },
          );
        }
      },
      child: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/white_btn.png'),
            fit: BoxFit.cover,
          ),
        ),
        height: size.height / 30,
        width: double.infinity,
        child: SizedBox(
          width: double.infinity,
          height: size.height / 30,
          child: TextWithTap(
            label,
            fontSize: fontSize ?? 10,
            fontWeight: fontWeight ?? FontWeight.w600,
            textAlign: TextAlign.center,
            marginTop: 7,
            color: kButtonTextColor,
          ),
        ),
      ),
    );
  }

  double getProgressPercentage(int? amount) {
    if (amount! > Config.progressBarLimit) {
      return double.parse(Config.progressBarLimit.toString());
    } else {
      var coin = amount;
      return (size.width - (size.width / 10 * 2)) *
          coin /
          Config.progressBarLimit;
    }
  }

  Widget showUserInfo() {
    return Column(
      children: [
        /*Row(
          children: [
            ContainerCorner(
              width: size.height * 0.11,
              height: size.height * 0.11,
              marginRight: 10,
              child: Stack(
                children: [
                  ContainerCorner(
                    width: size.height * 0.11,
                    height: size.height * 0.11,
                    child: ActionsHelper.avatarWidget(
                      widget.currentUser!,
                      height: size.height * 0.11,
                      width: size.height * 0.11,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 10,
                    child: ContainerCorner(
                      onTap: () => openCreateSheet(),
                      width: 20,
                      height: 20,
                      color: kPrimaryColor,
                      borderRadius: 50,
                      child: const Center(
                        child: Icon(
                          Icons.add,
                          color: kContentColorDarkTheme,
                          size: 16,
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextWithTap(
                    "${widget.currentUser!.getFirstName ?? ""} "
                    "${widget.currentUser!.getLastName ?? ""} ",
                    fontSize: size.height * 0.022,
                    color: kContentColorDarkTheme,
                    fontWeight: FontWeight.w600,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  TextWithTap(
                    "@${widget.currentUser!.getUsername ?? ""}",
                    fontSize: size.height * 0.015,
                    color: kContentColorDarkTheme,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(
          height: 10,
        ),*/
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding:
                  const EdgeInsets.only(right: 0, top: 10, bottom: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  TextWithTap(
                    'profile_screen.follower'.tr(namedArgs: {
                      'number': MainHelper.formatNumber(
                          widget.currentUser!.getFollowers!.length)
                    }),
                    fontSize: size.height * 0.015,
                    marginRight: 25,
                    color: kContentColorDarkTheme,
                    onTap: () => MainHelper.goToNavigatorScreen(
                        context,
                        FollowersPage(
                          currentUser: widget.currentUser,
                          user: widget.currentUser,
                        )),
                  ),
                  TextWithTap(
                    'profile_screen.following'.tr(namedArgs: {
                      'number': MainHelper.formatNumber(
                          widget.currentUser!.getFollowing!.length)
                    }),
                    fontSize: size.height * 0.015,
                    marginRight: 25,
                    color: kContentColorDarkTheme,
                    onTap: () => MainHelper.goToNavigatorScreen(
                        context,
                        FollowingsPage(
                          currentUser: widget.currentUser,
                          user: widget.currentUser,
                        )),
                  ),
                  TextWithTap(
                    'profile_screen.challenge'.tr(namedArgs: {
                      'number': MainHelper.formatNumber(challenges)
                    }),
                    fontSize: size.height * 0.015,
                    color: kContentColorDarkTheme,
                  ),
                ],
              ),
            ),
            /*Padding(
              padding: const EdgeInsets.only(top: 10.0),
              child: Row(
                mainAxisAlignment: widget.currentUser!.getIsViewer!
                    ? MainAxisAlignment.start
                    : MainAxisAlignment.spaceBetween,
                children: [
                  widget.currentUser!.getIsViewer!
                      ? const SizedBox()
                      : TextWithTap(
                          'profile_screen.point'.tr(namedArgs: {
                            'number': widget.currentUser!.getPoints.toString()
                          }),
                          fontSize: size.height * 0.011,
                          color: kContentColorDarkTheme,
                        ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextWithTap(
                        'CREDITS',
                        fontSize: size.height * 0.011,
                        marginRight: size.width / 17,
                        color: kContentColorDarkTheme,
                      ),
                      TextWithTap(
                        MainHelper.formatNumber(
                            widget.currentUser!.getCredits),
                        fontSize: size.height * 0.011,
                        textAlign: TextAlign.end,
                        color: kContentColorDarkTheme,
                      ),
                      Image(
                        image: const AssetImage('assets/images/coin.png'),
                        width: size.height * 0.018,
                        height: size.height * 0.018,
                      ),
                    ],
                  )
                ],
              ),
            )*/
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            TextWithTap(
              'coins_'.tr(),
              fontSize: size.height * 0.014,
              marginRight: 10,
              color: kContentColorDarkTheme,
            ),
            TextWithTap(
              MainHelper.formatNumber(widget.currentUser!.getCredits),
              fontSize: size.height * 0.014,
              textAlign: TextAlign.end,
              color: kContentColorDarkTheme,
              fontWeight: FontWeight.w700,
            ),
            const SizedBox(width: 2,),
            Image(
              image: const AssetImage('assets/images/tokens.png'),
              width: size.height * 0.018,
              height: size.height * 0.018,
            ),
          ],
        ),
        _showWelcomeMessage(),
        const SizedBox(height: 10)
      ],
    );
  }

  Widget _showWelcomeMessage(){
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: 15
      ),
      child: ExpandableText(
        widget.currentUser!.getBio ?? '',
        linkColor: MainHelper.getColorStandard(),
        linkStyle: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
        expandText: 'profile_screen.see_more'.tr(),
        collapseText: 'profile_screen.see_less'.tr(),
        expandOnTextTap: true,
        collapseOnTextTap: true,
        animation: true,
        textAlign: TextAlign.start,
        style: TextStyle(
          color: MainHelper.getColorStandard(),
          fontSize: size.height * 0.015,
          height: 1.5,
        ),
        maxLines: 2,
        linkEllipsis: false,
        prefixStyle: const TextStyle(
            color: kColorsGrey
        ),
      ),
    );
  }

  Widget showProgressBar() {
    return Padding(
      padding: const EdgeInsets.only(top: 13),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(right: size.width / 52, bottom: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextWithTap(
                  '0',
                  fontSize: size.height * 0.011,
                  color: kContentColorDarkTheme,
                ),
                TextWithTap(
                  'profile_screen.classe'.tr(),
                  fontSize: size.height * 0.011,
                  color: kContentColorDarkTheme,
                ),
                TextWithTap(
                  Config.progressBarLimit.toString(),
                  fontSize: size.height * 0.011,
                  color: kContentColorDarkTheme,
                ),
              ],
            ),
          ),
          ContainerCorner(
            borderColor: kProfileProgressbarColor,
            borderWidth: 2,
            color: kTransparentColor,
            height: size.height * 0.02,
            child: Row(
              children: [
                ContainerCorner(
                  alignment: Alignment.centerLeft,
                  color: kProfileProgressbarColor,
                  height: size.height * 0.02,
                  width: getProgressPercentage(widget.currentUser!.getPoints),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget showMedalsAndTrophies() {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              TextWithTap(
                'profile_screen.medals'.tr(),
                fontSize: 13,
                marginRight: size.width / 15,
                fontWeight: FontWeight.bold,
                color: kContentColorDarkTheme,
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: size.width * 0.64,
                      height: size.height / 20,
                      child: ListView.builder(
                        itemCount: widget.currentUser!.getMedals ?? 0,
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: EdgeInsets.only(right: size.width / 25),
                            child: SvgPicture.asset(
                              'assets/svg/medal.svg',
                              width: size.width / 16,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 4.0,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              TextWithTap(
                'profile_screen.trophy'.tr(),
                fontSize: 13,
                marginRight: size.width / 15,
                fontWeight: FontWeight.bold,
                color: kContentColorDarkTheme,
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: size.width * 0.64,
                      height: size.height / 20,
                      child: ListView.builder(
                        itemCount: widget.currentUser!.getTrophy ?? 0,
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: EdgeInsets.only(right: size.width / 25),
                            child: SvgPicture.asset(
                              'assets/svg/trophy.svg',
                              width: size.width / 16,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tabBarRow({required List<Widget> tabs}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: tabs,
    );
  }

  Widget _tabBar({
    required String image,
    required int index,
  }) {
    return ContainerCorner(
      onTap: () => _togglePageIndex(index),
      width: size.height * 0.045,
      height: size.height * 0.045,
      marginBottom: 9,
      marginTop: 10,
      child: Image.asset(
        image,
        color: kContentColorDarkTheme,
        width: size.height * 0.045,
        height: size.height * 0.045,
      ),
    );
  }

  Widget displayTabs() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _tabBarRow(tabs: [
          _tabBar(image: 'assets/images/tab-1.png', index: 0),
          _tabBar(image: 'assets/images/tab-3-reels.png', index: 1),
          _tabBar(image: 'assets/images/tab-2.png', index: 2),
        ]),
        IndexedStack(
          index: _pageIndex,
          children: [
            allUserChallenges(),
            allUserVideos(),
            moreUserInfo(),
          ],
        ),
      ],
    );
  }

  Widget displayViewerTabs() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _tabBarRow(tabs: [
          _tabBar(image: 'assets/images/tab-2.png', index: 0),
          _tabBar(image: 'assets/images/ic_saved_video.png', index: 1),
        ]),
        _pageIndex == 0 ? moreUserInfo() : allSavedVideos(),
      ],
    );
  }

  Widget allSavedVideos() {
    QueryBuilder<VideoModel> query = QueryBuilder<VideoModel>(VideoModel());

    query.includeObject([
      VideoModel.keyAuthor,
    ]);

    query.whereContainedIn(
        VideoModel.keyObjectId, widget.currentUser!.getSaves!);
    query.orderByDescending(VideoModel.keyCreatedAt);

    return ParseLiveGridWidget<VideoModel>(
      query: query,
      crossAxisCount: 3,
      reverse: false,
      crossAxisSpacing: 2,
      mainAxisSpacing: 2,
      lazyLoading: false,
      childAspectRatio: .7,
      scrollPhysics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      duration: const Duration(milliseconds: 200),
      animationController: _animationController,
      childBuilder: (BuildContext context,
          ParseLiveListElementSnapshot<VideoModel> snapshot) {
        if (snapshot.failed) {
          return noConnectedMessage();
        } else if (snapshot.hasData) {
          VideoModel video = snapshot.loadedData!;
          return GestureDetector(
            onTap: () => MainHelper.goToNavigatorScreen(
              context,
              WatchReelsPage(
                currentUser: widget.currentUser!,
                video: video,
                showLeading: true,
              ),
            ),
            child: Stack(children: [
              ActionsHelper.videoThumbnailWidget(
                  video, size.width * 0.5, size.height * 0.6),
              ContainerCorner(
                height: size.height * 0.6,
                width: size.width * 0.5,
                color: Colors.black.withOpacity(0.5),
              ),
              Center(
                child: SvgPicture.asset(
                  'assets/svg/ic_video_play.svg',
                  width: size.width / 4.5,
                  height: size.width / 4.5,
                  color: Colors.white,
                ),
              ),
              Positioned(
                bottom: 2.0,
                left: 5.0,
                right: 5.0,
                child: SizedBox(
                  child:
                      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    TextWithTap(
                      MainHelper.formatNumber(video.getViewsCount),
                      color: Colors.white,
                      fontSize: 14,
                      marginRight: 0,
                    ),
                    const Icon(
                      Icons.play_arrow_outlined,
                      size: 18,
                      color: Colors.white,
                    )
                  ]),
                ),
              ),
            ]),
          );
        } else {
          return Center(
            child: MainHelper.appLoading(),
          );
        }
      },
      queryEmptyElement: noVideosMessage(),
      gridLoadingElement: Center(
        child: MainHelper.appLoading(),
      ),
    );
  }

  Widget allUserChallenges() {
    QueryBuilder<ChallengeModel> query = QueryBuilder(ChallengeModel());

    query.includeObject([
      ChallengeModel.keyAuthor,
      ChallengeModel.keyChallengeVideo,
    ]);

    query.whereEqualTo(
        ChallengeModel.keyAuthorId, widget.currentUser!.objectId);
    query.whereEqualTo(ChallengeModel.keyNewChallengeType, true);
    query.whereEqualTo(ChallengeModel.keyIsReply, false);

    return ParseLiveGridWidget<ChallengeModel>(
      query: query,
      crossAxisCount: 3,
      reverse: false,
      crossAxisSpacing: 2,
      mainAxisSpacing: 2,
      lazyLoading: false,
      childAspectRatio: .7,
      scrollPhysics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      duration: const Duration(milliseconds: 200),
      animationController: _animationController,
      childBuilder: (BuildContext context,
          ParseLiveListElementSnapshot<ChallengeModel> snapshot) {
        if (snapshot.failed) {
          return noConnectedMessage();
        } else if (snapshot.hasData) {
          ChallengeModel challenge = snapshot.loadedData!;

          return _challengeWidget(challenge);
        } else {
          return Center(
            child: MainHelper.appLoading(),
          );
        }
      },
      queryEmptyElement: noChallengesMessage(),
      gridLoadingElement: Center(
        child: MainHelper.appLoading(),
      ),
    );
  }

  Widget _challengeWidget(ChallengeModel challenge) {
    return ContainerCorner(
      onTap: () => MainHelper.goToNavigatorScreen(
        context,
        WatchChallengePage(
          currentUser: widget.currentUser,
          challenge: challenge,
        ),
      ),
      height: size.height * 0.6,
      width: size.width * 0.5,
      color: kTransparentColor,
      borderRadius: 5,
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
                    Visibility(
                      visible: challenge.getParticipants.isNotEmpty,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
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

  Widget allUserVideos() {
    QueryBuilder<VideoModel> query = QueryBuilder<VideoModel>(VideoModel());

    query.includeObject([
      VideoModel.keyAuthor,
    ]);

    query.whereEqualTo(
        VideoModel.keyCurrentState, VideoModel.videoCurrentStatePublished);
    query.whereEqualTo(VideoModel.keyAuthor, widget.currentUser);
    query.orderByDescending(VideoModel.keyCreatedAt);

    return ParseLiveGridWidget<VideoModel>(
      query: query,
      crossAxisCount: 3,
      reverse: false,
      crossAxisSpacing: 2,
      mainAxisSpacing: 2,
      lazyLoading: false,
      childAspectRatio: .7,
      scrollPhysics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      duration: const Duration(milliseconds: 200),
      animationController: _animationController,
      childBuilder: (BuildContext context,
          ParseLiveListElementSnapshot<VideoModel> snapshot) {
        if (snapshot.failed) {
          return noConnectedMessage();
        } else if (snapshot.hasData) {
          VideoModel video = snapshot.loadedData!;
          return GestureDetector(
            onTap: () => MainHelper.goToNavigatorScreen(
              context,
              WatchReelsPage(
                currentUser: widget.currentUser!,
                video: video,
                showLeading: true,
              ),
            ),
            onLongPress: () => openSheet(video),
            child: Stack(children: [
              ActionsHelper.videoThumbnailWidget(
                  video, size.width * 0.5, size.height * 0.6,
                  radius: 5),
              ContainerCorner(
                height: size.height * 0.6,
                width: size.width * 0.5,
                color: Colors.black.withOpacity(0.5),
              ),
              Center(
                child: SvgPicture.asset(
                  'assets/svg/ic_video_play.svg',
                  width: size.width / 4.5,
                  height: size.width / 4.5,
                  color: Colors.white,
                ),
              ),
              Positioned(
                bottom: 2.0,
                left: 5.0,
                right: 5.0,
                child: SizedBox(
                  child:
                      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    TextWithTap(
                      MainHelper.formatNumber(video.getViewsCount ?? 0),
                      color: Colors.white,
                      fontSize: 14,
                      marginRight: 0,
                    ),
                    const Icon(
                      Icons.play_arrow_outlined,
                      size: 18,
                      color: Colors.white,
                    )
                  ]),
                ),
              ),
              Positioned(
                top: 2.0,
                right: 3.0,
                child: GestureDetector(
                  onTap: () => openSheet(video),
                  child: const Icon(
                    Icons.more_vert,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ]),
          );
        } else {
          return Center(
            child: MainHelper.appLoading(),
          );
        }
      },
      queryEmptyElement: noVideosMessage(),
      gridLoadingElement: Center(
        child: MainHelper.appLoading(),
      ),
    );
  }

  Widget noVideosMessage() {
    return Center(
      child: TextWithTap(
        'profile_screen.no_videos'.tr(),
        fontSize: size.height * 0.02,
        marginTop: size.height * 0.2,
        color: kContentColorDarkTheme,
      ),
    );
  }

  Widget noChallengesMessage() {
    return Center(
      child: TextWithTap(
        'profile_screen.no_challenges'.tr(),
        fontSize: size.height * 0.02,
        marginTop: size.height * 0.2,
        color: kContentColorDarkTheme,
      ),
    );
  }

  Widget moreUserInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextWithTap(
          widget.currentUser!.getAboutYou == ''
              ? widget.currentUser!.getBio.toString()
              : widget.currentUser!.getAboutYou.toString(),
          color: kContentColorDarkTheme,
          fontSize: 17,
          fontWeight: FontWeight.bold,
          marginBottom: 30,
        ),
        TextWithTap(
          widget.currentUser!.getFullName.toString(),
          color: kContentColorDarkTheme,
          fontSize: 15,
          marginBottom: 10,
        ),
        Visibility(
          visible: false, //allCategories.isNotEmpty,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: List.generate(allCategories.length, (index) {
                CategoryModel category = allCategories[index];
                return TextWithTap(
                  widget.currentUser!.getCategories!
                              .contains(category.objectId) ||
                          widget.currentUser!.getCategories!
                              .contains(category.getCode)
                      ? '${category.getName!} '
                      : '',
                  color: kContentColorDarkTheme,
                  fontSize: 15,
                );
              }),
            ),
          ),
        ),
        TextWithTap(
          MainHelper.getFilmList(widget.currentUser!.getFavoriteFilm ?? ""),
          color: kContentColorDarkTheme,
          fontSize: 15,
          marginTop: 10,
        ),
        TextWithTap(
          MainHelper.getHobbyList(widget.currentUser!.getHobby ?? ""),
          color: kContentColorDarkTheme,
          fontSize: 15,
          marginTop: 10,
        ),
        TextWithTap(
          widget.currentUser!.getJobTitle != null
              ? widget.currentUser!.getJobTitle.toString()
              : "",
          color: kContentColorDarkTheme,
          fontSize: 15,
          marginTop: 10,
        ),
      ],
    );
  }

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

  // ============== Video deletion bottomSheet =================
  void openSheet(VideoModel video) async {
    showModalBottomSheet(
        context: (context),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        enableDrag: true,
        isDismissible: true,
        builder: (context) {
          return _showOptions(video);
        });
  }

  Widget _showOptions(VideoModel video) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        color: const Color.fromRGBO(0, 0, 0, 0.001),
        child: GestureDetector(
          onTap: () {},
          child: DraggableScrollableSheet(
            initialChildSize: 0.25,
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
                          /*title: TextWithTap(
                            "more_options".tr(),
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),*/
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
                        ),
                        body: ContainerCorner(
                          radiusTopRight: 20.0,
                          radiusTopLeft: 20.0,
                          color: kTransparentColor,
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                ButtonWithIcon(
                                  text: "delete_".tr(),
                                  icon: Icons.delete,
                                  iconColor: Colors.white,
                                  height: 60,
                                  backgroundColor:
                                      Colors.white.withOpacity(0.1),
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  textColor: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  onTap: () {
                                    MainHelper.goBackToPreviousPage(context);
                                    showVideoDeletionMessage(video);
                                  },
                                ),
                              ],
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

  showVideoDeletionMessage(VideoModel video) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: kButtonTextColor.withOpacity(0.6),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  "video.delete_video_".tr(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(
                  height: 35,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ContainerCorner(
                      height: 50,
                      width: size.width * 0.3,
                      borderRadius: 10,
                      color: kButtonTextColor,
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      child: Center(
                        child: TextWithTap(
                          "cancel".tr(),
                          color: Colors.white,
                        ),
                      ),
                    ),
                    ContainerCorner(
                      height: 50,
                      width: size.width * 0.3,
                      borderRadius: 10,
                      color: kPrimaryColor,
                      onTap: () => deleteVideo(video),
                      child: Center(
                        child: TextWithTap(
                          "ok".tr(),
                          color: Colors.white,
                        ),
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

  deleteVideo(VideoModel video) async {
    MainHelper.hideLoadingDialog(context);
    MainHelper.showLoadingDialog(context, isDismissible: false);

    ParseResponse response = await video.delete();

    if (response.success) {
      MainHelper.hideLoadingDialog(context);
    }
  }

  // ============== Create bottomSheet =================
  void openCreateSheet() async {
    showModalBottomSheet(
        context: (context),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        enableDrag: true,
        isDismissible: true,
        builder: (context) {
          return _showCreateOptions();
        });
  }

  Widget _showCreateOptions() {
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
                        ),
                        body: ContainerCorner(
                          radiusTopRight: 20.0,
                          radiusTopLeft: 20.0,
                          color: kTransparentColor,
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                ButtonWithIcon(
                                  text: "profile_screen.create_story".tr(),
                                  icon: Icons.access_time_rounded,
                                  iconColor: Colors.white,
                                  height: 60,
                                  backgroundColor:
                                      Colors.white.withOpacity(0.1),
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  textColor: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  onTap: () => MainHelper.goToNavigatorScreen(
                                      context,
                                      StoryTypeChooserPage(
                                        currentUser: widget.currentUser,
                                      )),
                                ),
                              ],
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
}
