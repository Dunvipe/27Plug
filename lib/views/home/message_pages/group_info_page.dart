// ignore_for_file: must_be_immutable, use_build_context_synchronously
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:media_picker_widget/media_picker_widget.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import '../../../models/GroupMessageModel.dart';
import '../../../models/MessageListModel.dart';
import '../../../models/MessageModel.dart';
import '../../../models/UserModel.dart';
import '../../../utilities/helper_classes/actions_helper.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../utilities/helper_classes/notifications_helper.dart';
import '../../../utilities/main_utilities/colors.dart';
import '../../../utilities/main_utilities/size.dart';
import '../../../widgets/components_widgets/custom_container.dart';
import '../../../widgets/components_widgets/custom_text.dart';
import '../../../widgets/custom_widgets/container_with_corner.dart';
import '../../../widgets/custom_widgets/text_with_tap.dart';
import '../../../widgets/top_rouded_container.dart';
import '../home_page.dart';

import '../profile_pages/profile_page.dart';
import '../profile_pages/user_profile_page.dart';
import 'edit_group_page.dart';

class GroupInfoPage extends StatefulWidget {

  UserModel? currentUser;
  MessageGroupModel? messageGroup;

  static const String route = "/chat/group_info";

  GroupInfoPage({
    this.currentUser,
    this.messageGroup,
    Key? key
  }) : super(key: key);

  @override
  State<GroupInfoPage> createState() => _GroupInfoPageState();

}

class _GroupInfoPageState extends State<GroupInfoPage> {
  get size => MediaQuery.of(context).size;

  TextEditingController userSearchController = TextEditingController();
  TextEditingController groupNameController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List selectedUserID = [];
  List<UserModel> selectedUsers = [];
  List<String> userNames = [];

  String searchTerm = "";
  bool isSearching = false;

  List<dynamic> allFollowersList = [];
  List<dynamic> searchResultsList = [];

  bool noFollowersResult = false;
  bool followersError = false;

  bool noResult = false;
  bool error = false;

  int pageIndex = 0;
  List<dynamic> followersList = [];

  List<Media> mediaList = [];
  dynamic imagePath = [];

  List<dynamic> members = [];
  List<dynamic> newMembers = [];

  List<dynamic> otherAdminsIds = [];

  List<dynamic> newMembersMessageList = [];

  final LiveQuery liveQuery = LiveQuery();
  Subscription? groupSubscription;

  bool _isGroupMember(){
    return widget.messageGroup!.getMembersIDs!.contains(
        widget.currentUser!.objectId
    );
  }

  bool _isGroupCreator(){
    return widget.currentUser!.objectId ==
        widget.messageGroup!.getAuthorId;
  }

  bool _isGroupAdmin(){
    return widget.messageGroup!.getOtherAdminsIds!.contains(
      widget.currentUser!.objectId);
  }

  _getOtherAdminsIds(){
    setState(() {
      otherAdminsIds = widget.messageGroup!.getOtherAdminsIds!;
    });
  }

  _getGroupMembers() async {
    QueryBuilder<UserModel> query =
              QueryBuilder<UserModel>(UserModel.forQuery());

    query.whereContainedIn(UserModel.keyObjectId,
        widget.messageGroup!.getMembersIDs!);

    ParseResponse apiResponse = await query.query();

    if (apiResponse.success) {
      if (apiResponse.results != null) {
        setState(() {
          members = apiResponse.results as List<dynamic>;
        });
      }
    }
  }

  _getNewGroupMembers({
    required List<dynamic> newMembersIdList,
  }) async {
    QueryBuilder<UserModel> query =
    QueryBuilder<UserModel>(UserModel.forQuery());

    query.whereContainedIn(UserModel.keyObjectId, newMembersIdList);

    ParseResponse apiResponse = await query.query();

    if (apiResponse.success) {
      if (apiResponse.results != null) {
        setState(() {
          members.addAll(apiResponse.results as List<dynamic>);
        });
      }
    }
  }

  _updateUserFollowers() async {
    QueryBuilder<UserModel> query =
              QueryBuilder<UserModel>(UserModel.forQuery());

    query.whereEqualTo(UserModel.keyObjectId, widget.currentUser!.objectId);
    ParseResponse response = await query.query();

    if(response.success && response.results != null){
      UserModel user = response.results?.first as UserModel;

      for(int index = 0; index < user.getFollowers!.length; index++){
        setState(() {
          if(!widget.messageGroup!.getMembersIDs!.contains(user.getFollowers![index])){
            followersList.add(user.getFollowers![index]);
          }
        });
      }

      _getAllFollowers();
    }
  }

  _getAllFollowers() async {
    QueryBuilder<UserModel> query =
        QueryBuilder<UserModel>(UserModel.forQuery());

    query.whereNotEqualTo(UserModel.keyObjectId, widget.currentUser!.objectId);
    query.whereNotEqualTo(UserModel.keyRole, UserModel.roleAdmin);
    query.whereNotContainedIn(
        UserModel.keyObjectId, widget.currentUser!.getBlockedUsersIDs!);
    query.whereContainedIn(UserModel.keyObjectId, followersList);
    query.whereValueExists(UserModel.keyFirstName, true);

    ParseResponse apiResponse = await query.query();

    if (apiResponse.success) {
      if (apiResponse.results != null) {
        setState(() {
          allFollowersList = apiResponse.results as List<dynamic>;
        });
      } else {
        setState(() {
          allFollowersList = [];
          noFollowersResult = true;
        });
      }
    } else {
      setState(() {
        followersError = true;
      });
    }
  }

  _getSearchResult(String searchTerm) async {
    // First query
    QueryBuilder<UserModel> usersByUsername =
        QueryBuilder<UserModel>(UserModel.forQuery());

    usersByUsername.whereNotEqualTo(
        UserModel.keyObjectId, widget.currentUser!.objectId);
    usersByUsername.whereNotEqualTo(UserModel.keyRole, UserModel.roleAdmin);
    usersByUsername.whereStartsWith(UserModel.keyUsername, searchTerm);
    usersByUsername.whereNotContainedIn(
        UserModel.keyObjectId, widget.currentUser!.getBlockedUsersIDs!);
    usersByUsername.whereContainedIn(
        UserModel.keyObjectId, followersList);

    // Second query
    QueryBuilder<UserModel> usersByFullName =
        QueryBuilder<UserModel>(UserModel.forQuery());

    usersByFullName.whereNotEqualTo(
        UserModel.keyObjectId, widget.currentUser!.objectId);
    usersByFullName.whereNotEqualTo(UserModel.keyRole, UserModel.roleAdmin);
    usersByFullName.whereStartsWith(UserModel.keyFullName, searchTerm);
    usersByFullName.whereNotContainedIn(
        UserModel.keyObjectId, widget.currentUser!.getBlockedUsersIDs!);
    usersByFullName.whereContainedIn(
        UserModel.keyObjectId, followersList);

    // Third query
    QueryBuilder<UserModel> usersByFullNameParts =
        QueryBuilder<UserModel>(UserModel.forQuery());

    usersByFullNameParts.whereNotEqualTo(
        UserModel.keyObjectId, widget.currentUser!.objectId);
    usersByFullNameParts.whereNotEqualTo(
        UserModel.keyRole, UserModel.roleAdmin);
    usersByFullNameParts.whereContains(UserModel.keyFullName, searchTerm);
    usersByFullName.whereNotContainedIn(
        UserModel.keyObjectId, widget.currentUser!.getBlockedUsersIDs!);
    usersByFullName.whereContainedIn(
        UserModel.keyObjectId, followersList);

    QueryBuilder<UserModel> query = QueryBuilder.or(
      UserModel.forQuery(),
      [usersByFullName, usersByUsername, usersByFullNameParts],
    );

    query.whereNotEqualTo(UserModel.keyObjectId, widget.currentUser!.objectId);
    query.whereNotEqualTo(UserModel.keyRole, UserModel.roleAdmin);
    query.whereNotContainedIn(
        UserModel.keyObjectId, widget.currentUser!.getBlockedUsersIDs!);
    query.whereContainedIn(
        UserModel.keyObjectId, followersList);

    ParseResponse apiResponse = await query.query();

    if (apiResponse.success) {
      if (apiResponse.results != null) {
        setState(() {
          searchResultsList = apiResponse.results as List<dynamic>;
        });
      } else {
        setState(() {
          searchResultsList = [];
          noResult = true;
        });
      }
    } else {
      setState(() {
        error = true;
      });
    }
  }

  _initFollowers(){
    List<dynamic> listOfAllFollowers = widget.currentUser!.getFollowers!;

    for(int index = 0; index < listOfAllFollowers.length; index++){
      if(!widget.messageGroup!.getMembersIDs!.contains(
          listOfAllFollowers[index])){
        followersList.add(listOfAllFollowers[index]);
      }
    }
  }

  @override
  void dispose() {
    userSearchController.dispose();
    selectedUserID.clear();
    selectedUsers.clear();

    if (groupSubscription != null) {
      liveQuery.client.unSubscribe(groupSubscription!);
    }
    super.dispose();
  }

  @override
  void initState() {
    _getOtherAdminsIds();
    _initFollowers();

    _getAllFollowers();
    _updateUserFollowers();

    _getGroupMembers();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: pageIndex,
      children: [
        _groupInfoPage(),
        _selectFollowersPage(),
      ],
    );
  }

  void _moveToPage(int index){
    setState(() {
      pageIndex = index;
    });
  }

  Widget _page({
    Function()? backButtonAction,
    required String pageTitle,
    List<Widget>? actions,
    Widget? body,
    FloatingActionButton? actionButton,
  }){
    return GestureDetector(
      onTap: () => MainHelper.removeFocusOnTextField(context),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: kTransparentColor,
        appBar: AppBar(
          centerTitle: MainHelper.isIOSPlatform() ? true : false,
          backgroundColor: kTransparentColor,
          elevation: 0,
          automaticallyImplyLeading: false,
          leading: BackButton(
            color: kContentColorDarkTheme,
            onPressed: backButtonAction
                ?? () => MainHelper.goBackToPreviousPage(context),
          ),
          title: CustomText(
            pageTitle,
            color: kContentColorDarkTheme,
          ),
          actions: actions,
        ),
        floatingActionButton: actionButton,
        body: body,
      ),
    );
  }

  FloatingActionButton _pageActionButton({
    Widget? child,
    Function()? onPressed,
    Color? backgroundColor,
    required String heroTag,
  }){
    return FloatingActionButton(
      heroTag: heroTag,
      onPressed: onPressed ?? (){},
      backgroundColor: kTransparentColor,
      child: CustomContainer(
        borderRadius: kDefaultAppRadius,
        width: double.infinity,
        height: double.infinity,
        color: backgroundColor ?? kPrimaryColor,
        child: child ?? const Icon(
          Icons.arrow_forward,
          color: kContentColorLightTheme,
        ),
      )
    );
  }

  // ========================= First page =======================
  Widget _groupInfoPage(){
    return _page(
      pageTitle: "message_screen.group_info_title".tr(),
      actions:[
        Visibility(
          visible: false,
          child: GestureDetector(
            onTap: () => MainHelper.goToNavigatorScreen(context,
              EditGroupPage(
                currentUser: widget.currentUser,
                messageGroup: widget.messageGroup,
              )
            ),
            child: Padding(
              padding: const EdgeInsets.only(right:10.0),
              child: Image.asset(
                "assets/images/ic_edit_video.png",
                color: kContentColorDarkTheme,
                width: 25,
                height: 25,
              ),
            ),
          ),
        ),
        GestureDetector(
          onTap: () => MainHelper.showDialogLivEend(
            context: context,
            title: "message_screen.group_types_title_".tr(),
            message: "message_screen.group_types_".tr(),
            confirmButtonText: "ok_".tr(),
            onPressed: () => MainHelper.hideLoadingDialog(context),
          ),
          child: Center(
            child: Icon(
              Icons.info_outline,
              size: size.height * 0.025,
              color: kContentColorDarkTheme,
            ),
          ),
        ),
        const SizedBox(width: 10,),
      ],
      actionButton: _isGroupCreator() || _isGroupAdmin()
        ? _pageActionButton(
          heroTag: "btn1",
          onPressed: () => _moveToPage(++pageIndex),
          child: const Icon(
            Icons.add,
            color: kContentColorDarkTheme,
          ),)
        : null,
      body: _groupInfo(),
    );
  }

  Widget _groupInfo(){
    return Stack(
      children: [
        CustomContainer(
          borderWidth: 0,
          color: kTransparentColor,
          width: size.width,
          height: size.height,
          imageDecoration: "assets/images/app_bg.png",
        ),
        ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: CustomContainer(
              width: size.width,
              height: size.height,
            ),
          ),
        ),
        SafeArea(
          child: CustomContainer(
            borderWidth: 0,
            color:kTransparentColor,
            child: Column(
              children: [
                Flexible(
                  child: TopRoundedContainer(
                    marginTopEnabled: false,
                    backgroundColor: kTransparentColor,
                    child: _getFirstPageBody(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _getFirstPageBody(){
    return CustomContainer(
      width: size.width,
      child: Padding(
        padding: EdgeInsets.only(
            left: size.width / 23, right: size.width / 23),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top:20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ActionsHelper.groupCover(widget.messageGroup!,
                            imageColor: kContentColorDarkTheme,
                            borderColor: kContentColorDarkTheme,
                            width: 100,height: 100),
                        CustomText(
                          widget.messageGroup!.getGroupName!,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          color: kContentColorDarkTheme,
                        ),
                        if(!_isGroupCreator() && _isGroupMember())
                          CustomText(
                            "message_screen.leave_group".tr(),
                            color: Colors.red,
                            marginRight: 5,
                            marginLeft: 5,
                            marginBottom: 2,
                            onTap: () => MainHelper.showOptionAlert(
                              context: context,
                              title: "message_screen.leave_question_".tr(),
                              okButtonText: 'ok_'.tr(),
                              onPressed:() => _removeMember(
                                user: widget.currentUser!,
                                messageText: "message_screen.left_msg".tr(
                                    namedArgs: {"userName":widget.currentUser!
                                        .getUsername!.toString(),}),
                                currentUserLeftGroup: true,
                              ),
                            ),
                          ),
                        if(_isGroupCreator())
                          CustomText(
                            "message_screen.delete_group".tr(),
                            color: Colors.red,
                            marginRight: 5,
                            marginLeft: 5,
                            marginBottom: 2,
                            onTap: () => MainHelper.showOptionAlert(
                              context: context,
                              title: "message_screen.delete_question_".tr(),
                              okButtonText: 'ok_'.tr(),
                              onPressed:() => _deleteGroup(),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              CustomText(
                "group_creation.group_type_".tr(namedArgs: {
                  "type": MainHelper.getGroupType(
                      members.isNotEmpty
                        ? members.length
                        : widget.messageGroup!.getMembers!.length),}),
                marginTop: 20,
                fontWeight: FontWeight.normal,
                fontSize: 17,
                color: kContentColorDarkTheme,
              ),
              CustomText(
                "message_screen.group_members_".tr(namedArgs: {
                  "members": members.isNotEmpty
                      ? members.length.toString()
                      : widget.messageGroup!.getMembers!
                      .length.toString(),
                }),
                marginBottom: 16,
                fontWeight: FontWeight.normal,
                fontSize: 17,
                color: kContentColorDarkTheme,
              ),
              _groupMembers(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _groupMembers(){
    late UserModel user;

    return SingleChildScrollView(
      child: members.isNotEmpty
        ? Column(
          children: List.generate(
            members.length,
            (index) {
              user = members[index];
              return _memberElementList(user: user);
            }
          ),
        )
      : CustomContainer(
        height: size.height * 0.5,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            MainHelper.appLoading(),
          ],
        ),
      ),
    );
  }

  Widget _memberElementList({
    required UserModel user,
  }){
    return GestureDetector(
      onTap: () => _memberElementClicked(user),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CustomContainer(
              width: 50,
              height: 50,
              marginRight: 10,
              child: ActionsHelper.avatarWidget(
                user,
                height: 50,
                width: 50,
              ),
            ),
            Expanded(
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
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            marginTop: 5,
                            marginRight: 5,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            color: kContentColorDarkTheme,
                          ),
                          CustomText(
                            "@${user.getUsername!}",
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            marginRight: 10,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            color: kContentColorDarkTheme,
                          ),
                        ],
                      )),
                ],
              ),
            ),
            if(user.objectId == widget.messageGroup!.getAuthorId)
              CustomContainer(
                borderColor: kContentColorDarkTheme,
                borderRadius: 10,
                child: CustomText(
                  MainHelper.getAdminGroupType(
                    members.isNotEmpty
                      ? members.length
                      : widget.messageGroup!.getMembers!.length),
                  color: kContentColorDarkTheme,
                  marginRight: 5,
                  marginLeft: 5,
                  marginTop: 2,
                  marginBottom: 2,
                ),
              ),
            if(widget.messageGroup!.getOtherAdminsIds!.contains(user.objectId))
              CustomContainer(
                borderColor: kContentColorDarkTheme,
                borderRadius: 10,
                child: CustomText(
                  "admin_".tr(),
                  color: kContentColorDarkTheme,
                  marginRight: 5,
                  marginLeft: 5,
                  marginTop: 2,
                  marginBottom: 2,
                ),
              ),
            /*if((widget.currentUser!.objectId == widget.messageGroup!.getAuthorId
              && widget.currentUser!.objectId != user.objectId) ||
              widget.messageGroup!.getOtherAdminsIds!.contains(
                widget.currentUser!.objectId))
              CustomText(
                "remove_".tr(),
                color: Colors.red,
                marginRight: 5,
                marginLeft: 5,
                marginTop: 2,
                marginBottom: 2,
                onTap: () => MainHelper.showOptionAlert(
                  context: context,
                  title: "message_screen.remove_question_".tr(),
                  okButtonText: 'ok_'.tr(),
                  onPressed:() => _removeMember(
                    user: user,
                    messageText: "message_screen.removed_msg".tr(namedArgs: {
                      "userName":user.getUsername!.toString()
                    }),
                  ),
                ),
              ),*/
          ],
        ),
      ),
    );
  }

  _memberElementClicked(UserModel user){
    if(widget.currentUser!.objectId == widget.messageGroup!.getAuthorId
      || widget.messageGroup!.getOtherAdminsIds!.contains(
            widget.currentUser!.objectId)){

      if(user.objectId != widget.currentUser!.objectId
          && user.objectId != widget.messageGroup!.getAuthorId){

        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          enableDrag: true,
          builder: (context) {
            return SizedBox(
              child: DraggableScrollableSheet(
                initialChildSize: 0.2,
                minChildSize: 0.2,
                maxChildSize: 1.0,
                builder: (BuildContext context, scrollController) {
                  return StatefulBuilder(builder: (context, setState) {
                    return Stack(
                      children: [
                        CustomContainer(
                          borderWidth: 0,
                          color: kTransparentColor,
                          width: size.width,
                          imageDecoration: "assets/images/app_bg.png",
                        ),
                        ClipRRect(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                            child: CustomContainer(
                              width: size.width,
                            ),
                          ),
                        ),
                        ContainerCorner(
                          color: kTransparentColor,
                          width: size.width,
                          child: Stack(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextWithTap(
                                      otherAdminsIds.contains(user.objectId)
                                        ? "remove_admin_".tr()
                                        : "make_admin_".tr(),
                                      color: kContentColorDarkTheme,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      onTap: () => _addOrRemoveAdmin(user: user,),
                                    ),
                                    const SizedBox(height: 20,),
                                    TextWithTap(
                                      "remove_".tr(namedArgs: {
                                        "name":user.getFirstName ?? ""}),
                                      color: kContentColorDarkTheme,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      onTap: () => _removeMember(
                                        user: user,
                                        messageText: "message_screen.removed_msg".tr(namedArgs: {
                                          "userName":user.getUsername!.toString()
                                        }),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                right: 10,
                                top: 10,
                                child: GestureDetector(
                                  onTap: () => MainHelper.hideLoadingDialog(context),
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
      } else {
        _goToUserProfile(user);
      }
    } else {
      _goToUserProfile(user);
    }

  }

  _goToUserProfile(UserModel user){
    MainHelper.goToNavigatorScreen(context,
        widget.currentUser!.objectId == user.objectId
            ? ProfilePage(
          currentUser: widget.currentUser,
          leadingEnabled: true,)
            : UserProfilePage(currentUser: widget.currentUser,
          mUser: user,));
  }

  _removeMember({
    required UserModel user,
    required String messageText,
    bool? currentUserLeftGroup,
  }) async {
    widget.messageGroup!.removeMemberID = user.objectId!;
    widget.messageGroup!.removeMember = user;

    if(widget.messageGroup!.getOtherAdminsIds!.contains(user.objectId)){
      widget.messageGroup!.removeOtherAdminsId = user.objectId!;
    }

    ParseResponse response = await widget.messageGroup!.save();

    if(response.success){
      followersList.add(user.objectId);

      _saveMessage(
        messageText: messageText,
        user: user,
        groupMessageModel: widget.messageGroup!,
        currentUserLeftGroup: currentUserLeftGroup,
      );

      _getGroupMembers();
    } else {
      MainHelper.showAppNotificationAdvanced(context: context,
        title: "message_screen.member_not_removed_title".tr(),
        message: "message_screen.left_not_removed_message".tr(),
        isError: true,
      );
    }

  }

  _addOrRemoveAdmin({required UserModel user,}) async {

    if(otherAdminsIds.contains(user.objectId)){
      widget.messageGroup!.removeOtherAdmin = user;
      widget.messageGroup!.removeOtherAdminsId = user.objectId!;
    } else {
      widget.messageGroup!.setOtherAdmin = user;
      widget.messageGroup!.setOtherAdminsId = user.objectId!;
    }

    ParseResponse response = await widget.messageGroup!.save();

    if(response.success){
      setState(() {
        otherAdminsIds = widget.messageGroup!.getOtherAdminsIds!;
      });
    }

    MainHelper.hideLoadingDialog(context);
  }

  _deleteGroup() async {
    QueryBuilder<MessageListModel> queryFrom =
    QueryBuilder<MessageListModel>(MessageListModel());

    queryFrom.whereEqualTo(
        MessageListModel.keyGroupReceiverId, widget.messageGroup!.objectId);

    ParseResponse response = await queryFrom.query();

    if(response.success && response.results != null){
      MessageListModel messageListModel = response.results!.first;
      messageListModel.delete();

      widget.messageGroup!.delete();

      /*MainHelper.goToNavigatorScreen(context,
        HomePage(
          currentUser: widget.currentUser,
          showPageWithIndex: 3,
        ),finish: true,back: false,
      );*/
    } else {
      MainHelper.hideLoadingDialog(context);
    }

  }

  // ===================== Add new members page ===================
  Widget _selectFollowersPage(){
    return _page(
      pageTitle: "group_creation.add_new_members".tr(),
      backButtonAction: () => _moveToPage(--pageIndex),
      actionButton: selectedUserID.isNotEmpty
        ? _pageActionButton(
            heroTag: "btn2",
            onPressed: () => _saveNewMembers(),
            child: const Icon(
              Icons.check,
              color: kContentColorLightTheme,
            ),
          )
        : null,
      body: _getBody(),
    );
  }

  _changeSearchingStatus() {
    if (searchTerm.isEmpty) {
      setState(() {
        isSearching = false;
        searchResultsList = [];
      });
    } else {
      setState(() {
        isSearching = true;
      });
    }
  }

  _addOrRemoveUser(UserModel user) {
    if (!selectedUserID.contains(user.objectId)) {
      setState(() {
        selectedUserID.add(user.objectId);
        selectedUsers.add(user);
      });
    } else {
      setState(() {
        selectedUserID.remove(user.objectId);
        selectedUsers.remove(user);
      });
    }
  }

  Widget _getBody() {
    return Stack(
      children: [
        CustomContainer(
          borderWidth: 0,
          color: kTransparentColor,
          width: size.width,
          height: size.height,
          imageDecoration: "assets/images/app_bg.png",
        ),
        ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: CustomContainer(
              width: size.width,
              height: size.height,
            ),
          ),
        ),
        SafeArea(
          child: CustomContainer(
            borderWidth: 0,
            child: Column(
              children: [
                CustomContainer(
                    borderWidth: 0,
                    borderColor: kTransparentColor,
                    child: chatInputField()),
                Flexible(
                  child: Stack(
                    children: [
                      TopRoundedContainer(
                        paddingTop: selectedUserID.isNotEmpty ? 95 : 0,
                        marginTopEnabled: false,
                        child: !isSearching ? _showAllFollowers() : _showAllResults(),
                      ),
                      _selectedUserTopBar(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget chatInputField() {
    return CustomContainer(
      borderRadius: 10,
      marginLeft: 10,
      marginRight: 10,
      marginBottom: 10,
      borderColor: kContentColorDarkTheme,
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
                  style: GoogleFonts.poppins(
                    color: kContentColorDarkTheme,
                  ),
                  onChanged: (value) {
                    if (userSearchController.text.isEmpty) {
                      setState(() {
                        searchTerm = "";
                      });

                      _changeSearchingStatus();
                    } else {
                      setState(() {
                        searchTerm = value;
                      });
                    }
                  },
                  onSubmitted: (value) {
                    setState(() {
                      searchTerm = userSearchController.text;
                      _getSearchResult(searchTerm);
                    });

                    _changeSearchingStatus();
                  },
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.search,
                  maxLines: 2,
                  controller: userSearchController,
                  decoration: InputDecoration(
                    hintText: "group_creation.search".tr(),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: kContentColorDarkTheme,
                    ),
                    border: InputBorder.none,
                    hintStyle: GoogleFonts.poppins(
                      color: kContentColorDarkTheme,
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
                    size: size.width / 20,
                  ),
                )
              : const SizedBox(),
        ],
      ),
    );
  }

  clearTextField() {
    setState(() {
      userSearchController.text = '';
      searchTerm = '';
    });

    _changeSearchingStatus();
  }

  Widget _userElementList({
    required UserModel user,
  }){
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CustomContainer(
          width: 50,
          height: 50,
          marginRight: 10,
          child: Stack(
            children: [
              ActionsHelper.avatarWidget(
                user,
                height: 50,
                width: 50,
              ),
              Visibility(
                visible: selectedUserID.contains(user.objectId),
                child: const Positioned(
                  bottom: -2,
                  right: -12,
                  child: Padding(
                    padding: EdgeInsets.only(right: 10.0),
                    child: Icon(Icons.check_circle,
                      color: kPrimaryColor,
                      size: 25,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextWithTap(
                        user.getFullName!,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        marginTop: 5,
                        marginRight: 5,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        color: kContentColorDarkTheme,
                      ),
                      CustomText(
                        "@${user.getUsername!}",
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        marginRight: 10,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        color: kContentColorDarkTheme,
                      ),
                    ],
                  )),
            ],
          ),
        ),
      ],
    );
  }

  Widget _selectedUserTopBar(){
    return Visibility(
      visible: selectedUserID.isNotEmpty ? true : false,
      child: Align(
        alignment: Alignment.topCenter,
        child: CustomContainer(
          marginTop: 11,
          marginRight: 3,
          color: kTransparentColor,
          height: 90,
          child: ListView(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            children: List.generate(selectedUserID.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(left: 10),
                child: CustomContainer(
                  width: size.width * 0.16,
                  onTap: () {
                    for (int i = 0; i < selectedUserID.length; i++) {
                      if (selectedUsers[index].objectId! ==
                          selectedUserID[i]) {
                        selectedUserID.removeAt(i);
                        selectedUsers.removeAt(i);
                      }
                    }
                    setState(() {});
                  },
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomContainer(
                          width: 60,
                          height: 60,
                          child: Stack(
                            children: [
                              ActionsHelper.avatarWidget(
                                selectedUsers[index],
                                height: 60,
                                width: 60,
                              ),
                              const Positioned(
                                bottom: -2,
                                right: -12,
                                child: Padding(
                                  padding: EdgeInsets.only(right: 10.0),
                                  child: Icon(Icons.remove_circle_sharp,
                                    color: kColorsGrey300,
                                    size: 25,
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                        TextWithTap(
                          selectedUsers[index].getFirstName!,
                          fontSize: 12,
                          marginTop: 3,
                          color: kContentColorDarkTheme,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _showAllFollowers() {
    if (allFollowersList.isNotEmpty) {
      return SingleChildScrollView(
        child: Column(
            children: List.generate(allFollowersList.length, (index) {
              UserModel user = allFollowersList[index];
              userNames.add(user.getFullName!);

              return Padding(
                padding: const EdgeInsets.all(10.0),
                child: GestureDetector(
                  onTap: () {
                    _addOrRemoveUser(user);

                    if (selectedUserID.length > 3) {
                      WidgetsBinding.instance.addPostFrameCallback((_) async {
                        return await _scrollController.animateTo(
                            _scrollController.position.maxScrollExtent,
                            duration: const Duration(milliseconds: 5),
                            curve: Curves.easeInOut);
                      });
                    }
                  },
                  child: _userElementList(user: user),
                ),
              );
            })),
      );
    } else if (followersError) {
      return ActionsHelper.noConnectedMessage(
        context: context,
      );
    } else if (noFollowersResult) {
      return ActionsHelper.noContentMessage(
        context: context,
        text: 'need_followers'.tr(),
        pngImage: "assets/images/ic_followers.png",
      );
    } else {
      return Center(
        child: MainHelper.appLoading(),
      );
    }
  }

  Widget _showAllResults() {
    if (searchResultsList.isNotEmpty) {
      return SingleChildScrollView(
        child: Column(
            children: List.generate(searchResultsList.length, (index) {
          UserModel user = searchResultsList[index];
          userNames.add(user.getFullName!);

          return Padding(
            padding: const EdgeInsets.all(10.0),
            child: GestureDetector(
              onTap: () {
                _addOrRemoveUser(user);

                if (selectedUserID.length > 3) {
                  WidgetsBinding.instance.addPostFrameCallback((_) async {
                    return await _scrollController.animateTo(
                        _scrollController.position.maxScrollExtent,
                        duration: const Duration(milliseconds: 5),
                        curve: Curves.easeInOut);
                  });
                }
              },
              child: _userElementList(user: user),
            ),
          );
        })),
      );
    } else if (error) {
      return ActionsHelper.noConnectedMessage(
        context: context,
      );
    } else if (noResult) {
      return ActionsHelper.noContentMessage(
        context: context,
        text: 'search_screen.no_result'.tr(),
        pngImage: "assets/images/ic_no_result.png",
      );
    } else {
      return Center(
        child: MainHelper.appLoading(),
      );
    }
  }

  _saveNewMembers() async {
    _moveToPage(--pageIndex);

    MainHelper.showLoadingDialog(context);

    widget.messageGroup!.setMembers = selectedUsers;
    widget.messageGroup!.setMemberIDs = selectedUserID;

    setState(() {
      widget.messageGroup!.save();
    });

    QueryBuilder<MessageListModel> queryFrom =
    QueryBuilder<MessageListModel>(MessageListModel());

    queryFrom.whereEqualTo(
        MessageListModel.keyGroupReceiverId, widget.messageGroup!.objectId);

    ParseResponse response = await queryFrom.query();

    if(response.success && response.results != null){
      // _sendNotificationsToMembers(selectedUsers, widget.messageGroup!);

      MessageListModel messageListModel = response.results!.first;

      messageListModel.setMemberIDs = selectedUserID;
      messageListModel.save();

      // The recent members to be shown on the list
      _getNewGroupMembers(newMembersIdList:selectedUserID,);

      _generateNewMembersMessages(messageList: messageListModel);
      MainHelper.hideLoadingDialog(context);
    }
  }

  _generateNewMembersMessages({
    required MessageListModel messageList,
  }) async {
    for(int index = 0; index < selectedUsers.length; index++){
      MessageModel message = MessageModel();

      message.setMemberIDs = widget.messageGroup!.getMembersIDs!;

      message.setAuthor = selectedUsers[index];
      message.setAuthorId = selectedUsers[index].objectId!;

      message.setGroupReceiver = widget.messageGroup!;
      message.setGroupReceiverId = widget.messageGroup!.objectId!;

      message.setReceiverId = widget.messageGroup!.objectId!;

      message.setMessageText = "message_screen.added_msg".tr(
        namedArgs: {"userName":selectedUsers[index].getUsername.toString()}
      );

      message.setIsMessageFile = false;

      message.setMessageType = MessageModel.messageGroupNotify;

      message.setIsRead = false;

      ParseResponse response = await message.save();

      if(response.success){
        newMembersMessageList.add(message);
      }
    }

    _saveMessagesList(newMembersMessageList,messageList);
  }

  _saveMessagesList(List<dynamic> messages, MessageListModel messageList) async {
    for(int index = 0; index < messages.length; index++){
      messageList.setMemberIDs = selectedUserID;

      messageList.setAuthor = messages[index].getAuthor;
      messageList.setAuthorId = messages[index].getAuthorId!;

      messageList.setGroupReceiver = widget.messageGroup!;
      messageList.setReceiverId = widget.messageGroup!.objectId!;
      messageList.setGroupReceiverId = widget.messageGroup!.objectId!;

      messageList.setMessage = messages[index];
      messageList.setMessageId = messages[index].objectId!;
      messageList.setText = messages[index].getMessageText!;
      messageList.setIsMessageFile = false;

      messageList.setMessageType = MessageModel.messageGroupNotify;

      messageList.setIsRead = false;

      messageList.incrementCounter = 1;
      await messageList.save();

      messages[index].setMessageList = messageList;
      messages[index].setMessageListId = messageList.objectId!;

      await messages[index].save();
    }

    _removeNewMembersFromFollowersList();
  }

  _removeNewMembersFromFollowersList() async {
    QueryBuilder<UserModel> query =
                      QueryBuilder<UserModel>(UserModel.forQuery());

    query.whereEqualTo(UserModel.keyObjectId, widget.currentUser!.objectId);
    ParseResponse response = await query.query();

    if(response.success && response.results != null){
      UserModel user = response.results?.first as UserModel;

      for(int index = 0; index < user.getFollowers!.length; index++){
        setState(() {
          if(widget.messageGroup!.getMembersIDs!.contains(user.getFollowers![index])){
            followersList.remove(user.getFollowers![index]);
          }
        });
      }

      _getAllFollowers();
      _resetSelectedElementsList();
    }
  }

  _resetSelectedElementsList(){
    setState(() {
      selectedUserID = [];
      selectedUsers = [];
    });
  }

  // ========================= Message save methods ===========================
  _saveMessage({
    required String messageText,
    required UserModel user,
    required MessageGroupModel groupMessageModel,
    bool? currentUserLeftGroup,
  }) async {
    MessageModel message = MessageModel();

    message.setMemberIDs = groupMessageModel.getMembersIDs!;

    message.setAuthor = user;
    message.setAuthorId = user.objectId!;

    message.setGroupReceiver = groupMessageModel;
    message.setGroupReceiverId = groupMessageModel.objectId!;

    message.setReceiverId = groupMessageModel.objectId!;

    message.setMessageText = messageText;
    message.setIsMessageFile = false;

    message.setMessageType = MessageModel.messageGroupNotify;

    message.setIsRead = false;

    await message.save();

    _saveRemoveOrLeaveMessage(
      messageModel: message,
      user: user,
      currentUserLeftGroup: currentUserLeftGroup,
    );
  }

  _saveRemoveOrLeaveMessage({
    required MessageModel messageModel,
    required UserModel user,
    bool? currentUserLeftGroup,
  }) async {
    QueryBuilder<MessageListModel> queryFrom =
    QueryBuilder<MessageListModel>(MessageListModel());

    queryFrom.whereEqualTo(
        MessageListModel.keyGroupReceiverId, widget.messageGroup!.objectId);

    ParseResponse parseResponse = await queryFrom.query();

    if (parseResponse.success) {
      if (parseResponse.results != null) {
        MessageListModel messageListModel = parseResponse.results!.first;

        messageListModel.setAuthor = user;
        messageListModel.setAuthorId = user.objectId!;

        messageListModel.setGroupReceiver = widget.messageGroup!;
        messageListModel.setGroupReceiverId = widget.messageGroup!.objectId!;

        messageListModel.removeMemberID = user.objectId!;
        messageListModel.setMessageType = MessageModel.messageGroupNotify;
        messageListModel.setReceiverId = widget.messageGroup!.objectId!;

        messageListModel.setMessage = messageModel;
        messageListModel.setMessageId = messageModel.objectId!;
        messageListModel.setText = messageModel.getMessageText!;
        messageListModel.setIsMessageFile = false;

        messageListModel.setMessageType = messageModel.getMessageType!;

        messageListModel.setIsRead = false;

        messageListModel.incrementCounter = 1;
        await messageListModel.save();

        messageModel.setMessageList = messageListModel;
        messageModel.setMessageListId = messageListModel.objectId!;

        ParseResponse response = await messageModel.save();


        if(response.success && currentUserLeftGroup != null
          && currentUserLeftGroup == true
        ){
          MainHelper.hideLoadingDialog(context);
          MainHelper.goToNavigatorScreen(context,
            HomePage(
              currentUser: widget.currentUser,
              showPageWithIndex: 3,
            ),finish: true,back: false,
          );
        } else {
          MainHelper.hideLoadingDialog(context);
        }

      }
    } else {
      MainHelper.hideLoadingDialog(context);
    }
  }

  // ===================== Live query =======================
  setupGroupMessageLiveQuery() async {
    QueryBuilder<MessageGroupModel> query
    = QueryBuilder<MessageGroupModel>(MessageGroupModel());

    query.whereEqualTo(MessageGroupModel.keyObjectId,
        widget.messageGroup!.objectId);

    groupSubscription = await liveQuery.client.subscribe(query);

    groupSubscription!.on(LiveQueryEvent.update, (MessageGroupModel value) async {
      if(!value.getMembersIDs!.contains(widget.currentUser!.objectId)){
        _leavePage();
      }
    });

    groupSubscription!.on(LiveQueryEvent.enter, (MessageGroupModel value) {
      setState(() {});
    });

    groupSubscription!.on(LiveQueryEvent.delete, (MessageGroupModel value) {
      _leavePage();
    });
  }

  _leavePage(){
    MainHelper.showLoadingDialog(context);

    Future.delayed(const Duration(seconds: 1),(){
      MainHelper.hideLoadingDialog(context);

      MainHelper.goToNavigatorScreen(context,
        HomePage(
          currentUser: widget.currentUser,
          showPageWithIndex: 3,
        ),finish: true,back: false,
      );
    });
  }


  // ================= Notify users ===================
  _sendNotificationsToMembers(List<dynamic> members, MessageGroupModel group){
    print("");

    for(int index = 0; index < selectedUsers.length; index++){
      ActionsHelper.createOrDeleteNotification(
        widget.currentUser!,
        members[index],
        NotificationsHelper.typeNewGroupMember,
        groupMessage: group,
      );
    }
  }

}
