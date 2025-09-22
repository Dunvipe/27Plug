// ignore_for_file: must_be_immutable, use_build_context_synchronously
import 'package:easy_localization/easy_localization.dart';
import 'package:expandable_text/expandable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import '../../../models/CategoryModel.dart';
import '../../../models/NotificationsModel.dart';
import '../../../models/ProductModel.dart';
import '../../../models/ReportModel.dart';
import '../../../models/UserModel.dart';
import '../../../models/VideoModel.dart';
import '../../../utilities/helper_classes/actions_helper.dart';
import '../../../utilities/helper_classes/cloud_helper.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../utilities/main_utilities/colors.dart';
import '../../../widgets/bottom_sheet__body_widget.dart';
import '../../../widgets/bottom_sheet_button_widget.dart';
import '../../../widgets/components_widgets/custom_container.dart';
import '../../../widgets/components_widgets/custom_text.dart';
import '../../../widgets/product_widget.dart';
import '../../../widgets/top_rouded_container.dart';
import '../message_pages/message_page.dart';
import '../settings_pages/blocked_users_page.dart';
import 'followers_page.dart';
import 'followings_page.dart';


class OtherUserPage extends StatefulWidget {
  UserModel? currentUser, mUser;
  bool? showLeading;

  OtherUserPage({
    Key? key,
    this.currentUser,
    this.mUser,
    this.showLeading
  }) : super(key: key);

  static String route = '/profile/otherUser';

  @override
  // ignore: library_private_types_in_public_api
  _OtherUserPageState createState() => _OtherUserPageState();
}

class _OtherUserPageState extends State<OtherUserPage>
    with TickerProviderStateMixin {
  get size => MediaQuery.of(context).size;
  bool isFollowing = false;
  late bool isLeadingVisible;

  List<dynamic> allVideosList = [];
  List<dynamic> allUserProductsList = [];

  int followers = 0;
  int following = 0;
  int challenges = 0;

  bool noResult = false;
  bool error = false;

  bool noProductResult = false;
  bool productError = false;

  int _userItemsQuantity = 0;
  late UserModel secondUser;

  List<dynamic> allCategories = [];

  LiveQuery liveQuery = LiveQuery();
  Subscription? subscription;
  Subscription? subscriptionUser;

  int _pageIndex = 0;

  List<dynamic> blockedContentIds = [];
  List<dynamic> reportedVideos = [];
  List<dynamic> allBlockedContentIds = [];

  _getBlockedAndReportedContent() async {
    QueryBuilder<UserModel> queryBuilder =
    QueryBuilder<UserModel>(UserModel.forQuery());
    queryBuilder.whereEqualTo(UserModel.keyId,
        widget.currentUser!.objectId);

    ParseResponse apiResponse = await queryBuilder.query();

    if(apiResponse.success && apiResponse.results != null){
      UserModel user = apiResponse.results?.first as UserModel;

      blockedContentIds = user.getBlockedContentIDs ?? [];
      reportedVideos = user.getReportedVideos ?? [];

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

      _getUserVideos();
    }

  }

  _isUserLoggedIn(){
     return widget.currentUser != null;
  }

  _setFollowing() async {
    if(_isUserLoggedIn()){
      QueryBuilder<UserModel> queryCurrentUser = QueryBuilder(UserModel.forQuery());
      queryCurrentUser.whereEqualTo(UserModel.keyObjectId, widget.currentUser!.objectId);

      QueryBuilder<UserModel> queryOtherUser = QueryBuilder(UserModel.forQuery());
      queryOtherUser.whereEqualTo(UserModel.keyObjectId, widget.mUser!.objectId);

      ParseResponse firstResponse = await queryCurrentUser.query();
      ParseResponse secondResponse = await queryOtherUser.query();

      if(firstResponse.success && secondResponse.success){
        UserModel currentUser = firstResponse.results!.first;
        UserModel mUser = secondResponse.results!.first;

        setState(() {
          isFollowing = currentUser.getFollowing!.contains(mUser.objectId)
              && mUser.getFollowers!.contains(currentUser.objectId);
        });
      }
    }

  }

  _getSecondUser() async {
    secondUser = widget.mUser!;

    QueryBuilder<UserModel> query =
    QueryBuilder<UserModel>(UserModel.forQuery());
    query.whereEqualTo(UserModel.keyId, widget.mUser!.objectId);

    ParseResponse response = await query.query();

    if(response.success && response.results != null){
      setState((){
        secondUser = response.results?.first;
      });
    } else {
      secondUser = widget.mUser!;
    }
  }

  _getUserVideos() async {
    QueryBuilder<VideoModel> query = QueryBuilder<VideoModel>(VideoModel());

    query.includeObject([
      VideoModel.keyAuthor,
    ]);

    query.whereEqualTo(
        VideoModel.keyCurrentState, VideoModel.videoCurrentStatePublished);
    query.whereEqualTo(VideoModel.keyAuthor, widget.mUser);

    if(_isUserLoggedIn()){
      query.whereNotContainedIn(VideoModel.keyObjectId, allBlockedContentIds);
    }

    query.orderByDescending(VideoModel.keyCreatedAt);

    ParseResponse apiResponse = await query.query();

    if (apiResponse.success) {
      if (apiResponse.results != null) {
        setState((){

          if(_isUserLoggedIn()){
            allVideosList = _getValidVideos(
                apiResponse.results as List<dynamic>);
          }else{
            allVideosList = apiResponse.results as List<dynamic>;
          }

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

  _getAllUserProducts() async {
    QueryBuilder<ProductsModel> query
                = QueryBuilder<ProductsModel>(ProductsModel());

    query.includeObject([
      ProductsModel.keyAuthor,
      ProductsModel.keyCategory,
      ProductsModel.keySubCategory,
    ]);

    query.whereEqualTo(ProductsModel.keyAuthorId, widget.mUser!.objectId);
    query.whereEqualTo(ProductsModel.keyItemStatus,
                                      ProductsModel.productStatusAvailable);
    query.orderByDescending(ProductsModel.keyCreatedAt);

    ParseResponse apiResponse = await query.query();

    if (apiResponse.success) {
      if (apiResponse.results != null) {
        setState((){
          allUserProductsList = apiResponse.results as List<dynamic>;
          _userItemsQuantity = allUserProductsList.length;
        });

      } else {
        setState((){
          allUserProductsList = [];
          noProductResult = true;
        });
      }
    } else {
      setState((){
        productError = true;
      });
    }
  }

  _showLoginBottomSheet(){
    MainHelper.showShowAuthenticationBottomSheet(context);
  }

  getAllCategories() async {
    QueryBuilder<CategoryModel> query = QueryBuilder(CategoryModel());
    query.orderByAscending(CategoryModel.keyName);

    ParseResponse response = await query.query();

    if (response.success) {
      if (response.result != null) {
        setState(() {
          allCategories = response.results as List<dynamic>;
        });
      }
    }
  }

  _togglePageIndex(int index){
    setState(() {
      _pageIndex = index;
    });
  }

  List<dynamic> _getValidVideos(List<dynamic> videos){
    late VideoModel video;

    for(var index = 0;index < videos.length;index++){
      video = videos[index];

      if(
      widget.currentUser!.getBlockedContentIDs!.contains(video.objectId) ||
          widget.currentUser!.getReportedVideos!.contains(video.objectId)
      ){
        videos.removeAt(index);
      }
    }

    return videos;
  }

  Future<void> _refreshPage() async {
    _getAllUserProducts();

    if(_isUserLoggedIn()){
      _getBlockedAndReportedContent();
    }else{
      _getUserVideos();
    }
  }

  @override
  void initState() {
    isLeadingVisible = widget.showLeading ?? false;

    _setFollowing();

    _getAllUserProducts();

    if(_isUserLoggedIn()){
      _getBlockedAndReportedContent();
      _getSecondUser();
    }else{
      secondUser = widget.mUser!;
      _getUserVideos();
    }

    getAllCategories();
     // _getUserChallenges();

    setupUserLiveQuery();
    setupProductLiveQuery();
    super.initState();
  }

  @override
  void dispose() {

    if(subscription != null){
      liveQuery.client.unSubscribe(subscription!);
    }

    if(subscriptionUser != null){
      liveQuery.client.unSubscribe(subscriptionUser!);
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    followers = widget.mUser!.getFollowers!.length;
    followers = widget.mUser!.getFollowing!.length;

    return Scaffold(

      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: kPrimaryColor,
        leading: isLeadingVisible ? BackButton(
          color: kContentAboveRounderContainerColor,
          onPressed: () => MainHelper.goBackToPreviousPage(context),
        ) : const SizedBox(),
        actions: [
          IconButton(
            onPressed: () => openSheet(widget.mUser!),
            icon: const Icon(
              Icons.more_vert,
              color: kContentAboveRounderContainerColor,
            ),
          ),
        ],
      ),
      body: getBody(),
    );
  }

  Widget getBody() {
    return TopRoundedContainer(
      marginTopEnabled: false,
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshPage,
          child: ListView(
            children: [
              showUserInfo(),
              _buttons(),
              _showWelcomeMessage(),
              displayTabs(),
            ],
          ),
        ),
      ),
    );
  }

  Widget line() {
    return CustomContainer(
      borderWidth: 0.5,
      marginBottom: 7.0,
      marginTop: 7.0,
      borderColor: MainHelper.getColorStandard(),
      width: size.width,
    );
  }

  Widget button(String label, {double? fontSize, FontWeight? fontWeight}) {
    return Container(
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
        child: CustomText(
          label,
          fontSize: fontSize ?? 10,
          fontWeight: fontWeight ?? FontWeight.w600,
          textAlign: TextAlign.center,
          marginTop: 7,
          color: kButtonTextColor,
        ),
      ),
    );
  }

  Widget showUserInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        userProfile(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  userDataOption(
                    text: 'e_commerce.followers'.tr(),
                    data: '${secondUser.getFollowers!.length}',
                    onTap: () => MainHelper.goToNavigatorScreen(context,
                        FollowersPage(currentUser: widget.currentUser,
                          user: widget.mUser,
                        )
                    ),
                  ),
                  userDataOption(
                    text: 'e_commerce.items'.tr(),
                    data: '$_userItemsQuantity',
                  ),
                  userDataOption(
                    text: 'e_commerce.following'.tr(),
                    data: '${secondUser.getFollowing!.length}',
                    onTap: () => MainHelper.goToNavigatorScreen(context,
                        FollowingsPage(currentUser: widget.currentUser,
                          user: widget.mUser,
                        )
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget userProfile(){
    return Padding(
      padding: const EdgeInsets.only(top: 25),
      child: Column(
        children: [
          CustomContainer(
            width: size.height * 0.125,
            height: size.height * 0.125,
            child: ActionsHelper.avatarWidget(widget.mUser!,
              height: size.height * 0.125,
              width: size.height * 0.125,),
          ),
          CustomText(
            '${widget.mUser!.getFirstName!} '
                '${widget.mUser!.getLastName}',
            fontSize: 17,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            fontWeight: FontWeight.w600,
          ),
          CustomText(
            '@${widget.mUser!.getUsername!}',
            fontSize: 14,
            marginBottom: 10,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget userDataOption({
    required String text,
    required String data,
    VoidCallback? onTap,
  }){
    return GestureDetector(
      onTap: onTap ?? (){},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CustomText(
            text,
            fontSize: 15.0,
          ),
          CustomText(
            data,
            fontSize: 15.0,
            marginBottom: 6,
            fontWeight: FontWeight.w700,
          ),
        ],
      ),
    );
  }

  Widget _showWelcomeMessage(){
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: 15
      ),
      child: ExpandableText(
        widget.mUser!.getBio ?? '',
        linkColor: MainHelper.getColorStandard(),
        linkStyle: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
        expandText: 'e_commerce.see_more'.tr(),
        collapseText: 'e_commerce.see_less'.tr(),
        expandOnTextTap: true,
        collapseOnTextTap: true,
        animation: true,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: MainHelper.getColorStandard(),
          fontSize: 14,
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

  Widget _buttons(){
    return Padding(
      padding: const EdgeInsets.only(top: 5.0,bottom: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomContainer(
            onTap: () => _isUserLoggedIn()
              ? followOrUnfollow()
              : _showLoginBottomSheet(),
            width: size.width * 0.32,
            height: 40,
            borderColor: MainHelper.getColorStandard(),
            color: kTransparentColor,
            borderRadius: 10,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomText(isFollowing
                   ? 'e_commerce.unfollow'.tr()
                   : 'e_commerce.follow'.tr(),
                ),
              ],
            ),
          ),
          CustomContainer(
            onTap: () {
              if(_isUserLoggedIn()){
                _gotToChat(
                    widget.currentUser!, widget.mUser!);
              } else {
                MainHelper.showShowAuthenticationBottomSheet(context);
              }
            },
            width: size.width * 0.32,
            height: 40,
            borderColor: kPrimaryColor,
            color: kPrimaryColor,
            borderRadius: 10,
            marginLeft: 10,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomText('profile_screen.message_'.tr(),
                  color: kContentColorLightTheme,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget displayTabs() {
    return Padding(
      padding: EdgeInsets.only(
        right: size.width / 44,
        left: size.width / 44,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _tab(
                title: 'e_commerce.items'.tr(),
                imagePath: 'assets/images/ic_items_tab.png',
                index: 0,
              ),
              _tab(
                title: 'e_commerce.videos'.tr(),
                imagePath: 'assets/images/ic_tab_video.png',
                iconSize: size.height * 0.03,
                index: 1,
              ),
            ],
          ),
          _pageIndex == 0
              ? _allUserProducts()
              : _allUserVideos(),
        ],
      ),
    );
  }

  Widget _tab({
    required String imagePath,
    required String title,
    double? iconSize,
    required int index,
  }){
    return CustomContainer(
      onTap: () => _togglePageIndex(index),
      height: size.width / 5.5,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            imagePath,
            width: iconSize ?? size.height * 0.036,
            color: _pageIndex == index
                ? MainHelper.getColorStandard()
                : MainHelper.getColorStandard().withOpacity(0.5),
          ),
        ],
      ),
    );
  }

  Widget displayViewerTabs() {
    return Padding(
      padding: EdgeInsets.only(
        right: size.width / 44,
        left: size.width / 44,
      ),
      child: Column(
        children: [
          line(),
          TabBar(indicatorColor: Colors.transparent, tabs: [
            CustomContainer(
              width: size.width / 6,
              height: size.width / 5.5,
              imageDecoration: 'assets/images/tab-2.png',
            ),
          ]),
          line(),
          Flexible(
            child: TabBarView(children: [
              moreUserInfo(),
            ]),
          )
        ],
      ),
    );
  }

  Widget _allUserVideos() {
    if(allVideosList.isNotEmpty){
      return GridView.count(
          crossAxisCount: 3,
          reverse: false,
          childAspectRatio: .7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: List.generate(allVideosList.length, (index) {

            VideoModel video = allVideosList[index];
            return GestureDetector(
              onTap: () => _goToWatchVideoPage(index),
              child: Stack(children: [
                ActionsHelper.videoThumbnailWidget(
                    video, size.width * 0.5, size.height * 0.6),
                const Positioned(
                  bottom: 2.0,
                  left: 5.0,
                  right: 5.0,
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.play_arrow_outlined,
                          size: 22,
                          color:Colors.white,
                        )
                      ]
                  ),
                ),
              ]),
            );
          }
          ));
    }else if(error) {
      return noData(
        child: ActionsHelper.noConnectedMessage(
          context: context,),
      );
    }else if(noResult){
      return noData(
          child: ActionsHelper.noContentMessage(
            context: context,
            text: 'video.no_video'.tr(),
            pngImage: "assets/images/ic_no_video.png",
          ),
      );
    } else{
      return _loadingData();
    }

  }

  Widget _allUserProducts() {
    if(allUserProductsList.isNotEmpty){
      return GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 1.0,
          crossAxisSpacing: 1.0,
          reverse: false,
          childAspectRatio: .8,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: List.generate(allUserProductsList.length, (index) {

            ProductsModel product = allUserProductsList[index];
            return ProductWidget(
              context:context,
              product:product,
              isFavorite: _isUserLoggedIn() &&
                  product.getFavorites!.contains(widget.currentUser!.objectId),
              onIconTap: (){
                if(_isUserLoggedIn()){
                  MainHelper.addOrRemoveFavorite(
                      user: widget.currentUser!, product: product);
                } else {
                  MainHelper.showShowAuthenticationBottomSheet(context);
                }
              },
              onTap: () {},
            );
          }
          ));
    }else if(productError) {
      return noData(
        child: ActionsHelper.noConnectedMessage(
          context: context,),
      );
    }else if(noProductResult){
      return noData(
        child: ActionsHelper.noContentMessage(
          context: context,
          text: 'profile_screen.no_products'.tr(),
          pngImage: "assets/images/ic_no_product.png",
        ),
      );
    } else{
      return _loadingData();
    }

  }

  Widget _loadingData(){
    return CustomContainer(
      height: size.height * 0.3,
      child: Center(
        child: MainHelper.appLoading(),
      ),
    );
  }

  Widget noData({required Widget child}){
    return CustomContainer(
      height: size.height * 0.3,
      child: child,
    );
  }

  Widget moreUserInfo() {
    return Padding(
      padding: const EdgeInsets.all(5.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            widget.mUser!.getAboutYou == ''
                ? widget.mUser!.getBio.toString()
                : widget.mUser!.getAboutYou.toString(),
            color: kContentColorDarkTheme,
            fontSize: 17,
            fontWeight: FontWeight.bold,
            marginBottom: 30,
          ),
          CustomText(
            widget.mUser!.getFullName.toString(),
            color: kContentColorDarkTheme,
            fontSize: 15,
            marginBottom: 10,
          ),
          Visibility(
            visible: allCategories.isNotEmpty,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: List.generate(allCategories.length, (index) {
                  CategoryModel category = allCategories[index];
                  return CustomText(
                    widget.mUser!.getCategories!.contains(category.objectId) ||
                        widget.mUser!.getCategories!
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
          CustomText(
            MainHelper.getFilmList(widget.mUser!.getFavoriteFilm!),
            color: kContentColorDarkTheme,
            fontSize: 15,
            marginTop: 10,
          ),
          CustomText(
            MainHelper.getHobbyList(widget.mUser!.getHobby!),
            color: kContentColorDarkTheme,
            fontSize: 15,
            marginTop: 10,
          ),
          CustomText(
            widget.mUser!.getJobTitle.toString(),
            color: kContentColorDarkTheme,
            fontSize: 15,
            marginTop: 10,
          ),
        ],
      ),
    );
  }

  void openSheet(UserModel mUser) async {
    showModalBottomSheet(
        context: (context),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        enableDrag: true,
        isDismissible: true,
        builder: (context) {
          return _showOptions(mUser);
        });
  }

  Widget _showOptions(UserModel mUser) {
    return BottomSheetBody(
      height: 0.25,
      bodyContent: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          BottomSheetButton(
            buttonText: "profile_screen.report_user".tr(),
            icon: Icons.flag,
              onTap: () {
                if(_isUserLoggedIn()){
                  MainHelper.goBackToPreviousPage(context);
                  openSheetReport();
                }else{
                  _showLoginBottomSheet();
                }
              }
          ),
          BottomSheetButton(
              buttonText: !_isUserLoggedIn()
                  ? "profile_screen.block_this_user".tr()
                  : !widget.currentUser!.
              getBlockedUsersIDs!.contains(
                  widget.mUser!.objectId)
                  ? "profile_screen.block_this_user".tr()
                  : "profile_screen.unblock_user".tr(),
              icon: Icons.block,
              onTap: () {
                if(_isUserLoggedIn()){
                  if(widget.currentUser!.getBlockedUsersIDs!
                      .contains(widget.mUser!.objectId)){
                    MainHelper.hideLoadingDialog(context);

                    MainHelper.goToNavigatorScreen(
                      context,
                      BlockedUsersPage(
                        currentUser: widget.currentUser,
                      ),
                    );
                  }else{
                    showBlockUserAlert(mUser);
                  }
                }else{
                  _showLoginBottomSheet();
                }
              }
          ),
        ],
      ),
    );
  }

  _confirmBlockUser(UserModel mUser) async {
    MainHelper.hideLoadingDialog(context);

    MainHelper.showLoadingDialog(context);

    // widget.currentUser!.setBlockedUser = mUser;
    widget.currentUser!.setBlockedUserIds = mUser.objectId!;

    ParseResponse response = await widget.currentUser!.save();

    if (response.success) {
      MainHelper.hideLoadingDialog(context);

      MainHelper.showAppNotificationAdvanced(
        context: context,
        title: "blocked".tr(),
        message: "profile_screen.user_blocked"
            .tr(namedArgs: {"name": mUser.getFullName!}),
        user: widget.mUser,
        isError: null,
      );

    } else {
      MainHelper.hideLoadingDialog(context);

      MainHelper.showAppNotificationAdvanced(
        context: context,
        title: "error".tr(),
        message: "profile_screen.user_not_blocked"
            .tr(namedArgs: {"name": mUser.getFullName!}),
        user: widget.mUser,
        isError: true,
      );
    }
  }

  void openSheetFollow(bool following, List<dynamic> usersIds) async {
    showModalBottomSheet(
        context: (context),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        enableDrag: true,
        isDismissible: true,
        builder: (context) {
          return _showFollow(following, usersIds);
        });
  }

  Widget _showFollow(bool following, List<dynamic> usersIds) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        color: const Color.fromRGBO(0, 0, 0, 0.001),
        child: GestureDetector(
          onTap: () {},
          child: DraggableScrollableSheet(
            initialChildSize: 0.8,
            minChildSize: 0.1,
            maxChildSize: 0.9,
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
                  child: CustomContainer(
                    radiusTopRight: 20.0,
                    radiusTopLeft: 20.0,
                    color: MainHelper.isDarkMode(context)
                        ? kContentColorLightTheme
                        : Colors.white,
                    child: showFollowersAndFollowingWidget(usersIds),
                  ),
                );
              });
            },
          ),
        ),
      ),
    );
  }

  ParseLiveListWidget showFollowersAndFollowingWidget(List<dynamic> usersIds) {
    QueryBuilder<UserModel> queryBuilder =
    QueryBuilder<UserModel>(UserModel.forQuery());
    queryBuilder.whereContainedIn(UserModel.keyId, usersIds);

    return ParseLiveListWidget<UserModel>(
      query: queryBuilder,
      reverse: false,
      lazyLoading: false,
      shrinkWrap: true,
      duration: const Duration(seconds: 0),
      childBuilder: (BuildContext context,
          ParseLiveListElementSnapshot<UserModel> snapshot) {
        if (snapshot.hasData) {
          UserModel user = snapshot.loadedData as UserModel;
          return Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => ActionsHelper.showUserProfile(
                      context, widget.currentUser!, user),
                  child: ActionsHelper.avatarWidget(
                    user,
                    width: 50,
                    height: 50,
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => ActionsHelper.showUserProfile(
                        context, widget.currentUser!, user),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomText(
                                  user.getFullName!,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  marginLeft: 10,
                                  color: MainHelper.isDarkMode(context)
                                      ? Colors.white
                                      : Colors.black,
                                  marginTop: 5,
                                  marginRight: 5,
                                ),
                                CustomContainer(
                                  color: kTransparentColor,
                                  marginLeft: 10,
                                  child: Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      CustomContainer(
                                        marginRight: 10,
                                        child: Row(
                                          children: [
                                            SvgPicture.asset(
                                              "assets/svg/ic_diamond.svg",
                                              height: 24,
                                            ),
                                            CustomText(
                                              user.getPoints.toString(),
                                              fontSize: 14,
                                              marginLeft: 3,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ],
                                        ),
                                      ),
                                      CustomContainer(
                                        marginLeft: 10,
                                        child: Row(
                                          children: [
                                            SvgPicture.asset(
                                              "assets/svg/ic_tab_following_default.svg",
                                              color: kRedColor1,
                                              height: 18,
                                            ),
                                            CustomText(
                                              user.getFollowers!.length.toString(),
                                              fontSize: 12,
                                              marginRight: 15,
                                              marginLeft: 5,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            )),
                      ],
                    ),
                  ),
                ),
                Visibility(
                  visible: widget.currentUser!.objectId != user.objectId,
                  child: CustomContainer(
                    borderRadius: 50,
                    height: 40,
                    width: 40,
                    color: widget.currentUser!.getFollowing!
                        .contains(user.objectId)
                        ? kTicketBlueColor
                        : kRedColor1,
                    child: Icon(
                      widget.currentUser!.getFollowing!.contains(user.objectId)
                          ? Icons.chat_outlined
                          : Icons.add,
                      color: Colors.white,
                    ),
                    onTap: () {
                      if (!widget.currentUser!.getFollowing!
                          .contains(user.objectId)) {
                        follow(user);
                      } else {
                        _gotToChat(widget.currentUser!, user);
                      }
                    },
                  ),
                )
              ],
            ),
          );
        } else {
          return Container();
        }
      },
      listLoadingElement: const Center(
        child: CircularProgressIndicator.adaptive(),
      ),
    );
  }

  void follow(UserModel mUser) async {
    MainHelper.showLoadingDialog(context);

    ParseResponse parseResponseUser;

    widget.currentUser!.setFollowing = mUser.objectId!;
    parseResponseUser = await widget.currentUser!.save();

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
        isFollowing: false, author: widget.currentUser!, receiver: mUser);

    if (parseResponse.success) {
      ActionsHelper.createOrDeleteNotification(widget.currentUser!, mUser,
          NotificationsModel.notificationTypeFollowers);
    }
  }

  void followOrUnfollow() async {
    // MainHelper.showLoadingDialog(context);
    MainHelper.followOrUnfollow(
        currentUser: widget.currentUser!,
        mUser: widget.mUser!,
        isFollowing: isFollowing,
        follow: true
    );

  }

  _gotToChat(UserModel currentUser, UserModel mUser) {
    MainHelper.goToNavigatorScreen(
        context,
        MessagePage(
          currentUser: widget.currentUser,
          mUser: widget.mUser,
        ));
  }

  showBlockUserAlert(UserModel user){
    return MainHelper.showAvatarOptionAlert(
      context: context,
      user: user,
      title: user.getFullName!,
      message: "feed.block_user_confirm".tr(),
      okButtonText: "confirm_".tr(),
      cancelButtonText: "cancel".tr(),
      onPressed: () => _confirmBlockUser(user),
    );
  }

  void openSheetReport() async {
    showModalBottomSheet(
        context: (context),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        enableDrag: true,
        isDismissible: true,
        builder: (context) {
          return _showPostOptionsAndReportAuthor();
        });
  }

  Widget _showPostOptionsAndReportAuthor() {
    List<dynamic> reportReason = [
      ReportModel.thisPosHasSexualContents,
      ReportModel.fakeProfileSpan,
      ReportModel.inappropriateMessage,
      ReportModel.someoneIsInDanger,
    ];

    return BottomSheetBody(
        height: 0.36,
        title: "video.report_reason_title".tr(),
        bodyContent: Column(
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: List.generate(
            reportReason.length,
                (index) => BottomSheetButton(
                buttonText: MainHelper.getReportMessage(
                    reportReason[index]),
                onTap: () {
                  createReport(
                      MainHelper.getReportMessage(
                          reportReason[index]));
                }
            ),
          ),
        ));
  }

  createReport(String message) async {
    MainHelper.showLoadingDialog(context);

    ReportModel report = ReportModel();

    report.setAccuser = widget.currentUser!;
    report.setAccusedId = widget.currentUser!.objectId!;

    report.setAccused = widget.mUser!;
    report.setAccuserId = widget.mUser!.objectId!;

    report.setMessage = message;

    ParseResponse response = await report.save();

    if(response.success){
      widget.currentUser!.save();

      MainHelper.hideLoadingDialog(context);
      MainHelper.hideLoadingDialog(context);

      MainHelper.showAppNotificationAdvanced(
        title:'report_message'.tr(),
        context: context,
        isError: false,
      );
    }else{
      MainHelper.hideLoadingDialog(context);
      MainHelper.hideLoadingDialog(context);

      MainHelper.showAppNotificationAdvanced(
        title:'video.report_failed_title'.tr(),
        message: 'video.report_failed_message'.tr(),
        context: context,
        isError: true,
      );
    }
  }

  bool verifyBlockedUser(){
    return _isUserLoggedIn() && !widget.currentUser!.getBlockedUsersIDs!.contains(
        widget.mUser!.objectId
    ) && !widget.mUser!.getBlockedUsersIDs!.contains(
        widget.currentUser!.objectId
    );
  }

  // ==================== Watch video page ====================
  _goToWatchVideoPage(int index) async { }

  // ================= Live query methods =====================
  setupProductLiveQuery() async {
    QueryBuilder<ProductsModel> query
                = QueryBuilder<ProductsModel>(ProductsModel());

    query.includeObject([
      ProductsModel.keyAuthor,
      ProductsModel.keyCategory,
      ProductsModel.keySubCategory,
    ]);

    query.whereEqualTo(ProductsModel.keyAuthorId, widget.mUser!.objectId);
    query.whereEqualTo(ProductsModel.keyItemStatus,
        ProductsModel.productStatusAvailable);
    query.orderByDescending(ProductsModel.keyCreatedAt);

    subscription = await liveQuery.client.subscribe(query);

    subscription!.on(LiveQueryEvent.update, (ProductsModel value) async {
      _getAllUserProducts();
    });

    subscription!.on(LiveQueryEvent.enter, (ProductsModel value) {
      setState(() {});
    });
  }

  setupUserLiveQuery() async {
    QueryBuilder<UserModel> query = QueryBuilder(UserModel.forQuery());
    query.whereEqualTo(UserModel.keyObjectId, widget.mUser!.objectId);

    subscriptionUser = await liveQuery.client.subscribe(query);

    subscriptionUser!.on(LiveQueryEvent.update, (UserModel value) async {

      widget.mUser = value;
      secondUser = value;

      setState(() {
        followers = value.getFollowers!.length;
        following = value.getFollowing!.length;
      });

      _setFollowing();

    });

    subscriptionUser!.on(LiveQueryEvent.enter, (UserModel value) {
      setState(() {});
    });
  }

}