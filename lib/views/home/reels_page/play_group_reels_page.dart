// ignore_for_file: library_private_types_in_public_api

import 'package:challenge/views/home/reels_page/watch_reels_page.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock/wakelock.dart';

import '../../../models/UserModel.dart';
import '../../../models/VideoModel.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../utilities/main_utilities/colors.dart';
import '../../../widgets/custom_widgets/container_with_corner.dart';
import '../../../widgets/custom_widgets/text_with_tap.dart';

class PlayGroupReelsPage extends StatefulWidget {
  static const String route = "/Reels/group";

  final UserModel? currentUser;
  final int? initialVideoPosition;
  final List<dynamic>? videosList;

  const PlayGroupReelsPage({Key? key,
    this.currentUser,this.initialVideoPosition,this.videosList}) : super(key: key);

  @override
  _PlayGroupReelsPageState createState() => _PlayGroupReelsPageState();
}

class _PlayGroupReelsPageState extends State<PlayGroupReelsPage> {
  get size => MediaQuery.of(context).size;
  List<dynamic> challengesList = [];
  List<dynamic> allVideosList = [];
  late PageController pageController;

  int notifications = 0;

  late SharedPreferences sharedPreferences;

  bool noResult = false;
  bool error = false;

  bool isAutoScrollEnabled = false;

  _initPreferences() async {
    sharedPreferences = await SharedPreferences.getInstance();
  }

  _getVideos() {
    setState((){
      allVideosList = widget.videosList!;
    });
  }

  _isUserLoggedIn(){
    return widget.currentUser != null;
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
    super.initState();
    _getVideos();

    pageController = PageController(
        initialPage: widget.initialVideoPosition ?? 0
    );

    if(_isUserLoggedIn()){
      isAutoScrollEnabled = widget.currentUser!.getAutoScrollStatus ?? false;
    }

    _initPreferences();
    Wakelock.enable();
  }

  @override
  void dispose(){
    Wakelock.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: kTransparentColor,
        leading: BackButton(
          onPressed: () => MainHelper.goBackToPreviousPage(context),
        ),
      ),
      body: getBody(),
    );
  }

  Widget getBody(){
    return ContainerCorner(
      borderWidth: 0,
      height: size.height,
      width: size.width,
      child: _showAllVideos(),// _getRandomVideos(),
    );
  }

  _showAllVideos(){
    if(allVideosList.isNotEmpty){
      return PageView(
        padEnds: false,
        controller: pageController,
        scrollDirection: Axis.vertical,
        children: List.generate(allVideosList.length,
                (index) {
              VideoModel video = allVideosList[index];

              return WatchReelsPage(
                currentUser: widget.currentUser,
                video: video,
                showLeading: true,
                isAutoScrollEnabled: isAutoScrollEnabled,
                onToggleAutoScroll: () => toggleAutoScroll(index),
                onReportOrBlock: () => _resetVideosList(index),
                onEndVideoPlay: isAutoScrollEnabled
                    ? () => _scrollAutomatically(currentPageIndex: index)
                    : null,
              );
            }),
      );
    }else if(error) {
      return showMessage('not_connected'.tr());
    }else if(noResult){
      return showMessage('video.no_video'.tr());
    } else{
      return Center(
        child: MainHelper.appLoading(),
      );
    }
  }

  _resetVideosList(int index){
    MainHelper.hideLoadingDialog(context);

    setState(() {
      allVideosList.removeAt(index);

      if(index < allVideosList.length - 1){
        pageController.jumpToPage(++index);
      } else {
        pageController.jumpToPage(--index);
      }

    });
  }

  _scrollAutomatically({
    required int currentPageIndex,
  }){

    if(currentPageIndex + 1 < allVideosList.length){
      pageController.jumpToPage(++currentPageIndex);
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
