// ignore_for_file: use_build_context_synchronously

import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:challenge/views/home/challenge_pages/watch_challenge_page.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:challenge/models/ChallengeModel.dart';
import 'package:challenge/models/VideoModel.dart';

import '../../../utilities/helper_classes/actions_helper.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../models/UserModel.dart';
import '../../../widgets/components_widgets/custom_container.dart';
import '../../../widgets/custom_widgets/container_with_corner.dart';
import '../../../utilities/main_utilities/colors.dart';
import '../../../widgets/custom_widgets/text_with_tap.dart';
import '../profile_pages/user_profile_page.dart';
import '../video_pages/watch_video_page.dart';
import '../profile_pages/profile_page.dart';

// ignore: must_be_immutable
class SearchPage extends StatefulWidget {
  UserModel? currentUser;
  static const String route = "/search";
  SearchPage({Key? key, this.currentUser}) : super(key: key);

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> with TickerProviderStateMixin {
  get size => MediaQuery.of(context).size;
  TextEditingController userSearchController = TextEditingController();
  bool isSearchActive = false;
  String searchTerm = '';
  List<String> userIdsList = [];

  List<dynamic> usersList = [];
  List<dynamic> challengesList = [];

  int tabsLength = 2;
  int tabUsers = 0;
  int tabChallenges = 1;
  late TabController _tabController;
  int tabIndex = 0;

  void switchPosition(int index) {
    setState(() {
      tabIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(vsync: this, length: tabsLength)
      ..addListener(() {
        setState(() {
          tabIndex = _tabController.index;
        });
      });
  }

  @override
  void dispose() {
    userSearchController.dispose();
    super.dispose();
  }

  Future<List<dynamic>?> _getUsers() async {
    QueryBuilder<UserModel> usersByUsername =
        QueryBuilder<UserModel>(UserModel.forQuery());

    usersByUsername.whereNotEqualTo(
        UserModel.keyObjectId, widget.currentUser!.objectId);
    usersByUsername.whereNotEqualTo(UserModel.keyUsername, UserModel.roleAdmin);
    usersByUsername.whereStartsWith(UserModel.keyUsername, searchTerm);
    /*usersByUsername.whereNotContainedIn(UserModel.keyObjectId,
          widget.currentUser!.getBlockedUsersIDs!);*/

    QueryBuilder<UserModel> usersByFullName =
        QueryBuilder<UserModel>(UserModel.forQuery());

    usersByFullName.whereNotEqualTo(
        UserModel.keyObjectId, widget.currentUser!.objectId);
    usersByFullName.whereNotEqualTo(UserModel.keyUsername, UserModel.roleAdmin);
    usersByFullName.whereStartsWith(UserModel.keyFullName, searchTerm);
    /*usersByFullName.whereNotContainedIn(UserModel.keyObjectId,
          widget.currentUser!.getBlockedUsersIDs!);*/

    QueryBuilder<UserModel> usersByFullNameParts =
        QueryBuilder<UserModel>(UserModel.forQuery());

    usersByFullNameParts.whereNotEqualTo(
        UserModel.keyObjectId, widget.currentUser!.objectId);
    usersByFullNameParts.whereNotEqualTo(
        UserModel.keyUsername, UserModel.roleAdmin);
    usersByFullNameParts.whereContains(UserModel.keyFullName, searchTerm);
    /*usersByFullNameParts.whereNotContainedIn(UserModel.keyObjectId,
          widget.currentUser!.getBlockedUsersIDs!);*/

    QueryBuilder<ParseObject> users = QueryBuilder.or(
      UserModel.forQuery(),
      [usersByFullName, usersByUsername, usersByFullNameParts],
    );

    ParseResponse apiResponse = await users.query();

    if (apiResponse.success) {
      if (apiResponse.results != null) {
        return apiResponse.results;
      } else {
        return const AsyncSnapshot.nothing() as List<dynamic>;
      }
    } else {
      return apiResponse.error as dynamic;
    }
  }

  Future<List<dynamic>?> _getChallenges() async {
    QueryBuilder<ChallengeModel> query =
        QueryBuilder<ChallengeModel>(ChallengeModel());

    query.whereEqualTo(ChallengeModel.keyIsReply, false);
    query.whereEqualTo(ChallengeModel.keyIsPlugChallenge, false);
    query.whereValueExists(ChallengeModel.keyChallengeVideo, true);
    query.whereNotEqualTo(
        ChallengeModel.keyStatus, ChallengeModel.inReviewChallenge);
    query.orderByDescending(ChallengeModel.keyParticipants);
    query.whereContains(ChallengeModel.keyHashtag, searchTerm);

    query.includeObject([
      ChallengeModel.keyAuthor,
      ChallengeModel.keyChallengeVideo,
    ]);

    ParseResponse response = await query.query();

    if (response.success) {
      if (response.results != null) {
        return response.results;
      } else {
        return const AsyncSnapshot.nothing() as List<dynamic>;
      }
    } else {
      return response.error as dynamic;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => MainHelper.removeFocusOnTextField(context),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        body: getBody(),
      ),
    );
  }

  Widget getBody() {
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
            ),
          ),
        ),
        SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              chatInputField(),
              Visibility(
                visible: isSearchActive,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    tabRow('search_screen.users'.tr(), 0),
                    tabRow('search_screen.challenges'.tr(), 1),
                  ],
                ),
              ),
              !isSearchActive
                  ? Container()
                  : tabIndex == 0
                      ? Flexible(
                          child: showUsers(),
                        )
                      : Flexible(
                          child: showChallenges(),
                        ),
            ],
          ),
        )
      ],
    );
  }

  Widget tabRow(String title, int position) {
    return TextWithTap(
      title.tr(),
      color:
          tabIndex == position ? Colors.white : Colors.white.withOpacity(0.4),
      fontSize: size.height * 0.02,
      onTap: () => switchPosition(position),
    );
  }

  Widget chatInputField() {
    return Row(
      children: [
        Expanded(
          child: ContainerCorner(
            borderWidth: 0,
            borderRadius: 10,
            marginLeft: 10,
            // marginRight: 10,
            marginBottom: 10,
            marginTop: 10,
            color: Colors.white.withOpacity(0.1),
            height: 45,
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: 5,
                      right: 10,
                    ),
                    child: Center(
                      child: TextField(
                        autocorrect: false,
                        autofocus: true,
                        textInputAction: TextInputAction.search,
                        style: GoogleFonts.nunito(
                          color: Colors.white,
                        ),
                        onTap: () {},
                        onSubmitted: (value) {
                          if (value != '') {
                            setState(() {
                              searchTerm = value;
                              isSearchActive = true;
                            });
                          } else {
                            setState(() {
                              searchTerm = value;
                              isSearchActive = false;
                            });
                          }
                        },
                        keyboardType: TextInputType.multiline,
                        maxLines: 2,
                        controller: userSearchController,
                        decoration: InputDecoration(
                          hintText: "group_creation.search".tr(),
                          prefixIcon: Icon(
                            Icons.search,
                            color: Colors.white.withOpacity(0.1),
                          ),
                          border: InputBorder.none,
                          hintStyle: GoogleFonts.nunito(
                            color: Colors.white.withOpacity(0.2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                searchTerm != ''
                    ? IconButton(
                        onPressed: () {
                          clearTextField();
                        },
                        icon: Icon(
                          Icons.close,
                          color: kContentColorDarkTheme,
                          size: size.height * 0.02,
                        ),
                      )
                    : const SizedBox(),
              ],
            ),
          ),
        ),
        ContainerCorner(
          onTap: () {
            MainHelper.removeFocusOnTextField(context);
            MainHelper.goBackToPreviousPage(context);
          },
          width: size.height * 0.03,
          height: size.height * 0.03,
          marginLeft: 10,
          marginRight: 10,
          color: kPrimaryColor,
          borderRadius: 50,
          child: Center(
            child: Icon(
              Icons.close,
              size: size.height * 0.02,
              color: kContentColorDarkTheme,
            ),
          ),
        ),
      ],
    );
  }

  Widget showUsers() {
    return FutureBuilder(
      future: _getUsers(),
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          Center(
            child: MainHelper.appLoading(),
          );
        } else if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.hasData) {
            usersList = snapshot.data as List<dynamic>;
            return ListView.builder(
              itemCount: usersList.length,
              itemBuilder: (context, index) {
                UserModel user = usersList[index];

                return ContainerCorner(
                  onTap: () {
                    MainHelper.goToNavigatorScreen(
                      context,
                      user.objectId == widget.currentUser!.objectId
                          ? ProfilePage(
                              currentUser: widget.currentUser,
                              leadingEnabled: true,
                            )
                          : UserProfilePage(
                              mUser: user,
                              currentUser: widget.currentUser,
                            ),
                    );
                  },
                  width: size.width * 0.80,
                  height: size.height / 12,
                  marginLeft: size.width * 0.02,
                  marginRight: size.width * 0.02,
                  marginTop: size.width * 0.03,
                  child: Row(
                    children: [
                      ContainerCorner(
                        width: size.height * 0.08,
                        height: size.height * 0.08,
                        child: Padding(
                          padding: const EdgeInsets.only(
                              left: 8.0, top: 4.5, bottom: 4.5),
                          child: ActionsHelper.avatarWidget(
                            user,
                            height: size.height * 0.08,
                            width: size.height * 0.08,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(left: size.width * 0.02),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TextWithTap(
                                user.getFullName!,
                                fontSize: size.width / 25,
                                color: kContentColorDarkTheme,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              TextWithTap(
                                '@${user.getUsername}',
                                fontSize: size.width / 35,
                                color: kContentColorDarkTheme,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                );
              },
            );
          } else if (snapshot.hasError) {
            return noResultFound();
          } else {
            return noResultFound();
          }
        } else {
          return noResultFound();
        }

        return Center(
          child: MainHelper.appLoading(),
        );
      },
    );
  }

  Widget showChallenges() {
    return FutureBuilder(
      future: _getChallenges(),
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: MainHelper.appLoading(),
          );
        } else if (snapshot.hasData) {
          challengesList = snapshot.data as List<dynamic>;

          return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 15.0,
                vertical: 10,
              ),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 0,
                  mainAxisSpacing: 10,
                  childAspectRatio: .8,
                ),
                itemCount: challengesList.length,
                itemBuilder: (context, index) {
                  ChallengeModel challenge = challengesList[index];
                  return _challengeWidget(challenge);
                },
              )
           );
        } else {
          return const SizedBox();
        }
      },
    );
  }

  Widget _challengeWidget(ChallengeModel challenge) {
    return ContainerCorner(
      onTap: () => _goToChallengePage(challenge),
      height: size.height * 0.2,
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

  clearTextField() {
    setState(() {
      userSearchController.text = '';
      searchTerm = '';
      isSearchActive = false;
    });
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

  Widget noResultFound() {
    return Center(
      child: TextWithTap(
        'search_screen.no_result'.tr(),
        fontSize: size.height * 0.02,
        textAlign: TextAlign.center,
        color: kContentColorDarkTheme,
        marginRight: size.width / 30,
        marginLeft: size.width / 30,
      ),
    );
  }

  watchChallengeVideo(ChallengeModel challenge) async {
    QueryBuilder<VideoModel> query = QueryBuilder<VideoModel>(VideoModel());
    query.includeObject([
      VideoModel.keyAuthor,
    ]);
    query.whereEqualTo(
        VideoModel.keyObjectId, challenge.getAuthorVideo!.objectId);
    ParseResponse parseResponse = await query.query();

    if (parseResponse.success) {
      if (parseResponse.result != null) {
        VideoModel video = parseResponse.results?.first as VideoModel;

        MainHelper.goToNavigatorScreen(
            context,
            WatchVideoPage(
              video: video,
              currentUser: widget.currentUser,
            ));
      }
    } else {
      MainHelper.showAppNotificationAdvanced(
          title: 'video.bad_connection'.tr(), context: context);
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
