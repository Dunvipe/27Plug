import 'dart:math';

import 'package:challenge/views/home/reels_page/watch_reels_page.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../models/UserModel.dart';
import '../../../models/VideoModel.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../utilities/main_utilities/colors.dart';
import '../../../widgets/custom_widgets/container_with_corner.dart';
import '../../../widgets/custom_widgets/text_with_tap.dart';
import '../home_page.dart';

class AllReelsPage extends StatefulWidget {
  static const String route = "/Reels/all";
  final UserModel? currentUser;

  const AllReelsPage({Key? key,
    this.currentUser,
  }) : super(key: key);

  @override
  _AllReelsPageState createState() => _AllReelsPageState();
}

class _AllReelsPageState extends State<AllReelsPage> {

  get size => MediaQuery.of(context).size;
  List<dynamic> challengesList = [];
  List<dynamic> allMostVideosList = [];
  List<dynamic> allVideosList = [];
  List<dynamic> queryResult = [];
  late final PageController pageController = PageController();
  late final PageController secondPageController = PageController();

  int notifications = 0;
  LiveQuery liveQuery = LiveQuery();
  Subscription? subscription;

  late SharedPreferences sharedPreferences;

  bool noResult = false;
  bool error = false;

  bool noFirstQueryResult = false;
  bool firstQueryError = false;

  // This line shows random videos by default
  bool isRandomActive = true;
  late VideoModel lastVideo;
  late VideoModel video;
  late int lastRandom = 0;

  int lastPosition = 0;
  int currentPosition = 0;
  List<int> reelsPositions = [];

  int lastMostRecentPosition = 0;
  int currentMostRecentPosition = 0;
  List<int> reelsMostRecentPositions = [];

  bool isAutoScrollEnabled = false;

  List<dynamic> blockedContentIds = [];
  List<dynamic> reportedVideos = [];
  List<dynamic> blockedUsersIDs = [];
  List<dynamic> notInterestedAuthorIds = [];
  List<dynamic> allBlockedContentIds = [];

  int currentPageIndex = 0;

  _getBlockedAndReportedContent() async {
    QueryBuilder<UserModel> queryBuilder =
    QueryBuilder<UserModel>(UserModel.forQuery());
    queryBuilder.whereEqualTo(UserModel.keyId, widget.currentUser!.objectId);

    ParseResponse apiResponse = await queryBuilder.query();

    if(apiResponse.success && apiResponse.results != null){
      UserModel user = apiResponse.results?.first as UserModel;

      blockedContentIds = user.getBlockedContentIDs ?? [];
      reportedVideos = user.getReportedVideos ?? [];
      blockedUsersIDs = user.getBlockedUsersIDs ?? [];
      notInterestedAuthorIds = user.getBlockedUsersIDs ?? [];

      if(blockedContentIds.isNotEmpty){
        for(var index = 0; index < blockedContentIds.length;index++){
          allBlockedContentIds.add(blockedContentIds[index]);
        }
      }

      if(reportedVideos.isNotEmpty){
        for(var index = 0; index < reportedVideos.length;index++){
          if(!allBlockedContentIds.contains(reportedVideos[index])){
            allBlockedContentIds.add(reportedVideos[index]);
          }
        }
      }

      if(notInterestedAuthorIds.isNotEmpty){
        for(var index = 0; index < notInterestedAuthorIds.length;index++){
          if(!blockedUsersIDs.contains(notInterestedAuthorIds[index])){
            blockedUsersIDs.add(notInterestedAuthorIds[index]);
          }
        }
      }

      _getUserAllVideos();
    }

  }

  _generateRandomPositions(List<dynamic> list){
    for(var i = 0;i < 10000;i++){
      _addPosition(list);
    }

    setState(() {
      // allVideosList = list;
    });
  }

  _addPosition(List<dynamic> list){
    if(list.length > 1){
      do{
        currentPosition = Random().nextInt(list.length);
      }while(currentPosition == lastPosition);
    }

    reelsPositions.add(currentPosition);
    lastPosition = currentPosition;
  }

  _isUserLoggedIn(){
    return widget.currentUser != null;
  }

  _initPreferences() async {
    sharedPreferences = await SharedPreferences.getInstance();
  }

  _getAllVideos() async {
    QueryBuilder<VideoModel> query = QueryBuilder<VideoModel>(VideoModel());
    query.includeObject([
      VideoModel.keyAuthor,
    ]);

    query.whereEqualTo(VideoModel.keyCurrentState, VideoModel.videoCurrentStatePublished);

    if(_isUserLoggedIn()){
      query.whereNotEqualTo(VideoModel.keyAuthorId, widget.currentUser!.objectId);
    }

    query.orderByDescending(VideoModel.keyCreatedAt);

    ParseResponse apiResponse = await query.query();

    if (apiResponse.success) {
      if (apiResponse.results != null) {
        setState((){

          if(_isUserLoggedIn()){
            _generateRandomPositions(
                _getValidVideos(apiResponse.results as List<dynamic>));
          } else {
            _generateRandomPositions(apiResponse.results as List<dynamic>);
          }

          allVideosList = apiResponse.results as List<dynamic>;
        });

      } else {
        setState((){
          allVideosList = [];
          noResult = true;
        });
      }
    } else {
      setState((){
        error = true;
      });
    }
  }

  List<dynamic> _getValidVideos(List<dynamic> videos){
    late VideoModel video;

    for(var index = 0;index < videos.length;index++){
      video = videos[index];

      if(
      widget.currentUser!.getBlockedContentIDs!.contains(video.objectId) ||
          widget.currentUser!.getReportedVideos!.contains(video.objectId) ||
          widget.currentUser!.getBlockedUsersIDs!.contains(video.getAuthorId)
      ){
        videos.removeAt(index);
      }
    }

    return videos;
  }

  toggleAutoScroll(int index){
    setState(() {
      isAutoScrollEnabled = !isAutoScrollEnabled;
    });

    widget.currentUser!.setAutoScrollStatus= isAutoScrollEnabled;
    widget.currentUser!.save();

    _scrollAutomatically(currentPageIndex: index);
  }

  @override
  void initState() {
    if(_isUserLoggedIn()){
      _getBlockedAndReportedContent();
      isAutoScrollEnabled = widget.currentUser!.getAutoScrollStatus ?? false;
    } else {
      _getAllVideos();
    }

    _initPreferences();

    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: getBody(),
    );
  }

  Widget getBody() {
    return ContainerCorner(
      color: Colors.black,
      borderWidth: 0,
      height: size.height,
      width: size.width,
      child: Stack(
          children: [
            _showAllVideos(),
            Visibility(
              visible: allVideosList.isNotEmpty,
              child: Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: EdgeInsets.only(bottom:size.height * 0.1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _floatingScrollButton(isUp: true),
                      _floatingScrollButton(isUp: false),
                    ],
                  ),
                ),
              ),
            )
          ],
        ),
    );
  }

  _floatingScrollButton({required bool isUp,}){
    return SafeArea(
      child: ContainerCorner(
        onTap: (){
          if(isUp){
            pageController.jumpToPage(++currentPageIndex);
          } else if(currentPageIndex > 0){
            pageController.jumpToPage(--currentPageIndex);
          }
        },
        color: kPrimaryColor.withOpacity(0.8),
        height: size.height * 0.05,//50,
        width: size.height * 0.05,//50,
        borderRadius: 50,
        borderColor: kContentColorLightTheme,
        marginRight: 10,
        marginLeft: 10,
        child: Center(
          child: Image.asset(isUp
            ? "assets/images/ic_up_arrow.png"
            : "assets/images/ic_down_arrow.png",
            height: 25,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  _showAllVideos(){
    if(allVideosList.isNotEmpty /*|| allMostVideosList.isNotEmpty*/){
      return PageView.builder(
        padEnds: false,
        controller: pageController,
        scrollDirection: Axis.vertical,
        itemBuilder: (context, index) {
          // The two lines bellow show all videos randomly
          video = allVideosList[reelsPositions[index]];
          _addPosition(allVideosList);

          currentPageIndex = index;

          return Center(
            child: WatchReelsPage(
              currentUser: widget.currentUser,
              video: video,
              showLeading: false,
              // fitHeight: true, // This line determines if the video will be full screen or not
              isAutoScrollEnabled: isAutoScrollEnabled,
              onToggleAutoScroll: () => toggleAutoScroll(index),
              onReportOrBlock: () => _resetVideosList(index),
              onEndVideoPlay: isAutoScrollEnabled
                  ? () => _scrollAutomatically(currentPageIndex: index)
                  : null,
            ),
          );
        },
      );
    }else if(error || firstQueryError) {
      return showMessage('not_connected'.tr());
    }else if(noResult || noFirstQueryResult){
      return showMessage('video.no_video'.tr());
    } else{
      return Center(
        child: MainHelper.appLoading(),
      );
    }
  }

  _resetVideosList(int index) {

    MainHelper.goToNavigatorScreen(context,
      HomePage(
        currentUser: widget.currentUser,
      ),finish: true,back: false,
    );

  }

  _scrollAutomatically({
    required int currentPageIndex,
  }){
    pageController.jumpToPage(++currentPageIndex);
  }

  // ==== This methods are called when the user logged in ====
  _getUserAllVideos() async {
    QueryBuilder<VideoModel> query = QueryBuilder<VideoModel>(VideoModel());
    query.includeObject([
      VideoModel.keyAuthor,
    ]);

    query.whereEqualTo(VideoModel.keyCurrentState,
        VideoModel.videoCurrentStatePublished);

    query.whereNotContainedIn(VideoModel.keyObjectId, allBlockedContentIds);
    query.whereNotContainedIn(VideoModel.keyAuthorId, blockedUsersIDs);
    query.whereNotEqualTo(VideoModel.keyAuthorId, widget.currentUser!.objectId);

    query.orderByDescending(VideoModel.keyCreatedAt);

    ParseResponse apiResponse = await query.query();

    if (apiResponse.success) {
      if (apiResponse.results != null) {

        setState((){
          allVideosList = apiResponse.results as List<dynamic>;
        });

        if(allVideosList.isEmpty){
          setState((){
            noResult = true;
          });
        } else {
          _generateRandomPositions(allVideosList);
        }

      } else {
        setState((){
          allVideosList = [];
          noResult = true;
        });
      }
    } else {
      setState((){
        error = true;
      });
    }
  }

  Widget showMessage(String msg) {
    return Center(
      child: TextWithTap(
        msg,
        fontSize: size.height * 0.02,
        textAlign: TextAlign.center,
        color: kContentColorDarkTheme,
        marginRight: size.width / 30,
        marginLeft: size.width / 30,
      ),
    );
  }

}
