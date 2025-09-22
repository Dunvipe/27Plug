import 'dart:ui';

import 'package:challenge/utilities/main_utilities/colors.dart';
import 'package:challenge/views/home/challenge_pages/create_plug_challenge_page.dart';
import 'package:challenge/widgets/custom_widgets/container_with_corner.dart';
import 'package:challenge/widgets/custom_widgets/text_with_tap.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import '../../../models/PlugChallengeModel.dart';
import '../../../models/UserModel.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../utilities/main_utilities/size.dart';

class ChoosePlugHashtagPage extends StatefulWidget {

  static const String route = "/Challenge/hashtag";

  final UserModel? currentUser;

  const ChoosePlugHashtagPage({super.key, this.currentUser});

  @override
  State<ChoosePlugHashtagPage> createState() => _ChoosePlugHashtagPageState();
}

class _ChoosePlugHashtagPageState extends State<ChoosePlugHashtagPage> {

  List<dynamic> activePlugChallenges = [];
  PlugChallengeModel currentHashtag = PlugChallengeModel();
  int pageIndex = 0;

  String title = "challenges.plug_challenge_title_".tr();

  _getAllActivePlugHashTags() async {
    QueryBuilder<PlugChallengeModel> query =
    QueryBuilder<PlugChallengeModel>(PlugChallengeModel());

    query.whereEqualTo(PlugChallengeModel.keyIsActive, true);

    ParseResponse response = await query.query();

    if(response.success && response.results != null){
      setState(() {
        activePlugChallenges = response.results!;
      });
    }
  }

  setCurrentHashtag(PlugChallengeModel hashtag){
    currentHashtag = hashtag;
  }

  moveToPage(int index){
    setState(() {
      pageIndex = index;

      if(index == 0){
        title = "challenges.plug_challenge_title_".tr();
      }
    });
  }

  setTitle(String text){
    setState(() {
      title = text;
    });
  }

  @override
  void initState() {
    _getAllActivePlugHashTags();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: kTransparentColor,
      appBar: AppBar(
        backgroundColor: kTransparentColor,
        leading: BackButton(
          color: kContentColorDarkTheme,
          onPressed: () => pageIndex == 0
            ? MainHelper.goBackToPreviousPage(context)
            : moveToPage(0),
        ),
        title: TextWithTap(
          title,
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
            child: IndexedStack(
              index: pageIndex,
              children: [
                allPlugHashtags(),
                currentHashtagInfo(),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget noActiveHashtags(){
    return Center(
      child: TextWithTap(
        "challenges.no_plug_challenge_".tr(),
        color: kContentColorDarkTheme,
        fontSize: screenSize.height * 0.0185,
      ),
    );
  }

  Widget allPlugHashtags(){
    if(activePlugChallenges.isNotEmpty){
      return Column(
        children: List.generate(activePlugChallenges.length, (index){
          PlugChallengeModel hashtag = activePlugChallenges[index];

          return hashtagWidget(hashtag);
      }),);
    } else {
      return noActiveHashtags();
    }
  }

  Widget hashtagWidget(PlugChallengeModel hashtag){
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextWithTap(
        "#${hashtag.getHashtag}",
        color: kContentColorDarkTheme,
        fontSize: screenSize.height * 0.02,
        marginBottom: 10,
        onTap: (){
          setTitle("#${hashtag.getHashtag}");
          setCurrentHashtag(hashtag);

          moveToPage(1);
        },
      ),
    );
  }

  Widget currentHashtagInfo(){
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal:20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ContainerCorner(
              borderRadius: 10,
              color: kContentColorLightTheme.withOpacity(0.9),
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoTitleAndDescription(
                      text: "challenges.title_".tr(),
                      description: currentHashtag.getTitle ?? "",
                    ),
                    _infoTitleAndDescription(
                      text: "challenges.description_".tr(),
                      description: currentHashtag.getDescription ?? "",
                    ),
                    _infoTitleAndDescription(
                      text: "challenges.reward_".tr(),
                      description: currentHashtag.getReward ?? "",
                    ),
                    if(currentHashtag.getDeadline != null)
                      _infoTitleAndDescription(
                        text: "challenges.deadline_".tr(),
                        description: DateFormat.yMMMd().format(
                          currentHashtag.getDeadline!),),
                  ],
                ),
              ),
            ),
          ),
          ContainerCorner(
            onTap: (){},
            color: kContentColorDarkTheme,
            borderRadius: 10,
            height: 40,
            marginTop: 20,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 5,),
              child: Center(
                child: TextWithTap(
                  "challenges.participate_".tr(),
                  color: kPrimaryColor,
                  fontSize: screenSize.height * 0.018,
                  fontWeight: FontWeight.w600,
                  onTap: () => MainHelper.goToNavigatorScreen(context,
                    CreatePlugChallengePage(
                      currentUser: widget.currentUser!,
                      hashtag: currentHashtag,
                    )
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTitleAndDescription({
    required String text,
    required String description,
  }){
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextWithTap(
            text,
            color: kContentColorDarkTheme,
            fontSize: screenSize.height * 0.018,),
          TextWithTap(
            description,
            color: kContentColorDarkTheme.withOpacity(0.65),
            fontSize: screenSize.height * 0.018,),
        ],
      ),
    );
  }

}
