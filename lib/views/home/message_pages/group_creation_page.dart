// ignore_for_file: must_be_immutable, use_build_context_synchronously
import 'dart:io';
import 'dart:ui';

import 'package:challenge/utilities/helper_classes/notifications_helper.dart';
import 'package:challenge/widgets/custom_widgets/input_text_field.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:media_picker_widget/media_picker_widget.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import '../../../models/GroupMessageModel.dart';
import '../../../models/MessageListModel.dart';
import '../../../models/MessageModel.dart';
import '../../../models/UserModel.dart';
import '../../../utilities/helper_classes/actions_helper.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../utilities/main_utilities/colors.dart';
import '../../../utilities/main_utilities/size.dart';
import '../../../widgets/components_widgets/custom_container.dart';
import '../../../widgets/components_widgets/custom_text.dart';
import '../home_page.dart';

class GroupCreationPage extends StatefulWidget {
  UserModel? currentUser;
  static const String route = "/chat/createGroup";

  GroupCreationPage({this.currentUser, Key? key}) : super(key: key);

  @override
  State<GroupCreationPage> createState() => _GroupCreationPageState();
}

class _GroupCreationPageState extends State<GroupCreationPage> {
  get size => MediaQuery.of(context).size;

  TextEditingController userSearchController = TextEditingController();
  TextEditingController groupNameController = TextEditingController();
  TextEditingController groupDescricionController = TextEditingController();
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

  _updateUserFollowers() async {
    QueryBuilder<UserModel> query =
    QueryBuilder<UserModel>(UserModel.forQuery());

    query.whereEqualTo(UserModel.keyObjectId, widget.currentUser!.objectId);
    ParseResponse response = await query.query();

    if(response.success && response.results != null){
      UserModel user = response.results?.first as UserModel;

      setState(() {
        followersList = user.getFollowers!;
      });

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
  //  query.whereContainedIn(UserModel.keyObjectId, followersList);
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

    usersByUsername.whereNotEqualTo(UserModel.keyObjectId, widget.currentUser!.objectId);
    usersByUsername.whereNotEqualTo(UserModel.keyRole, UserModel.roleAdmin);
    usersByUsername.whereStartsWith(UserModel.keyUsername, searchTerm);
    usersByUsername.whereNotContainedIn(UserModel.keyObjectId, widget.currentUser!.getBlockedUsersIDs!);
   // usersByUsername.whereContainedIn(UserModel.keyObjectId, followersList);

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

  @override
  void dispose() {
    userSearchController.dispose();
    selectedUserID.clear();
    selectedUsers.clear();
    super.dispose();
  }

  @override
  void initState() {
    followersList = widget.currentUser!.getFollowers!;

    _getAllFollowers();
    _updateUserFollowers();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: pageIndex,
      children: [
        _selectFollowersPage(),
        _addGroupNameAndCoverPage(),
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
        resizeToAvoidBottomInset: true,
        backgroundColor: kTransparentColor,
        appBar: AppBar(
          elevation: 0,
          centerTitle: MainHelper.isIOSPlatform() ? true : false,
          backgroundColor: kTransparentColor,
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
            color: kContentColorDarkTheme,
          ),
        )
    );
  }

  // ================ First page ===============
  Widget _selectFollowersPage(){
    return _page(
      pageTitle: "group_creation.new_group".tr(),
      actionButton: selectedUserID.length > 1
          ? _pageActionButton(
        heroTag: "btn1",
        onPressed: () => _moveToPage(++pageIndex),
        child: const Icon(
          Icons.arrow_forward,
          color: kContentColorLightTheme,
        ),
      ): null,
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
                _selectedUserTopBar(),
                Flexible(
                  child: Stack(
                    children: [
                      SafeArea(
                        child: CustomContainer(
                          child: !isSearching
                              ? _showAllFollowers() : _showAllResults(),
                        ),
                      ),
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
                  style: GoogleFonts.azeretMono(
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
                    hintStyle: GoogleFonts.azeretMono(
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
          ) : const SizedBox(),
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
                        CustomText(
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


  // ================ Second page ================
  Widget _addGroupNameAndCoverPage(){
    return _page(
      pageTitle: "group_creation.new_group".tr(),
      backButtonAction: () => _moveToPage(--pageIndex),
      actionButton: selectedUserID.length > 1
          ? _pageActionButton(
        heroTag: "btn1",
        onPressed: () => _validateName(),
        child: const Icon(
          Icons.check,
          color: kContentColorLightTheme,
        ),)
          : null,
      body: _addGroupInfo(),
    );
  }

  Widget _addGroupInfo() {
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
          child: Column(
            children: [
              Flexible(
                child: CustomContainer(
                  width: size.width,
                  child: Padding(
                    padding: EdgeInsets.only(
                        left: size.width / 23, right: size.width / 23),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _groupPhoto(),
                          InputTextField(
                            controller: groupNameController,
                            hintText: "group_creation.group_name_hint".tr(),
                            labelText: "group_creation.group_name_hint".tr(),
                             style: GoogleFonts.azeretMono(
                               color: kContentColorDarkTheme,
                             ),
                            hintStyle: GoogleFonts.azeretMono(
                              color: kContentColorDarkTheme,
                            ),
                            labelStyle: GoogleFonts.azeretMono(
                              color: kContentColorDarkTheme,
                            ),
                          ),
                          InputTextField(
                            controller: groupDescricionController,
                            hintText: "group_creation.group_name_descricion".tr(),
                            labelText: "group_creation.group_name_descricion".tr(),
                            style: GoogleFonts.azeretMono(
                              color: kContentColorDarkTheme,
                            ),
                            hintStyle: GoogleFonts.azeretMono(
                              color: kContentColorDarkTheme,
                            ),
                            labelStyle: GoogleFonts.azeretMono(
                              color: kContentColorDarkTheme,
                            ),
                          ),
                          CustomText(
                            color: kContentColorDarkTheme,
                            "group_creation.participants_".tr(namedArgs: {
                              "quantity": selectedUserID.length.toString(),
                            },),
                            marginTop: 20,
                            marginBottom: 16,
                            fontWeight: FontWeight.normal,
                            fontSize: 17,
                          ),
                          // _showAllParticipants(),
                          _showAllParticipants(),
                        ],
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

  Widget _groupPhoto(){
    return Center(
      child: CustomContainer(
        onTap: () => _pickImageFromDevice(context),
        width: 100,
        height: 100,
        borderRadius: 50,
        color: MainHelper.getColorStandard().withOpacity(0.1),
        borderColor: kContentColorDarkTheme,
        marginTop: 20,
        child: imagePath.isNotEmpty
            ? ClipRRect(
          borderRadius: BorderRadius.circular(50.0),
          child: Image.file(File(imagePath),
            height: size.height * 0.18,
            width: size.width * 0.26,
            fit: BoxFit.cover,),)
            : const Center(
          child: Icon(
            Icons.camera_alt,
            color: Colors.white,
            size: 30,
          ),
        ),
      ),
    );
  }

  Widget _showAllParticipants(){
    return Wrap(
      children: List.generate(selectedUserID.length, (index) {
        return Padding(
          padding: EdgeInsets.only(
            right: size.width * 0.05,
            bottom: size.width * 0.05,
          ),
          child: CustomContainer(
            width: size.width * 0.16,
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomContainer(
                    width: 60,
                    height: 60,
                    child: ActionsHelper.avatarWidget(
                      selectedUsers[index],
                      height: 60,
                      width: 60,
                    ),
                  ),
                  CustomText(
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
      },),);
  }

  _validateName(){
    if(groupNameController.text.trim().isEmpty){
      MainHelper.showAppNotificationAdvanced(
        context: context,
        title: "group_creation.empty_group_name_title".tr(),
        message: "group_creation.empty_group_name_message".tr(),
        isError:true,
      );
    } else {
      _createGroup();
    }
  }

  _createGroup() async {
    late File image;

    MainHelper.showLoadingDialog(context);

    selectedUserID.add(widget.currentUser!.objectId);
    selectedUsers.add(widget.currentUser!);

    MessageGroupModel messageGroupModel = MessageGroupModel();

    messageGroupModel.setMembers = selectedUsers;
    messageGroupModel.setMemberIDs = selectedUserID;

    messageGroupModel.setAuthor = widget.currentUser!;
    messageGroupModel.setAuthorId = widget.currentUser!.objectId!;

    messageGroupModel.setGroupName = groupNameController.text.trim();
    messageGroupModel.setGroupDescricion= groupDescricionController.text.trim();

    messageGroupModel.setAdmin = widget.currentUser!.objectId!;

    if (imagePath.isNotEmpty) {
      image = File(imagePath);
      messageGroupModel.setGroupCover = ParseFile(image, name: "group_cover.png");
    }

    ParseResponse response = await messageGroupModel.save();

    if (response.success) {
      _sendFirstMessage(messageGroupModel);
    } else {
      MainHelper.hideLoadingDialog(context);
      MainHelper.showAppNotificationAdvanced(
        title: "group_creation.error_title".tr(),
        message: "group_creation.error_explain".tr(),
        context: context,
        isError: true,
      );
    }
  }


  // ================== Save the message ==============
  _sendFirstMessage(MessageGroupModel groupMessageModel) async {
    MessageModel message = MessageModel();

    message.setMemberIDs = selectedUserID;

    message.setAuthor = widget.currentUser!;
    message.setAuthorId = widget.currentUser!.objectId!;

    message.setGroupReceiver = groupMessageModel;
    message.setGroupReceiverId = groupMessageModel.objectId!;

    message.setReceiverId = groupMessageModel.objectId!;

    message.setMessageText = "group_creation.first_msg".tr(
        namedArgs: {"userName":widget.currentUser!.getUsername!.toString()});

    message.setIsMessageFile = false;

    message.setMessageType = MessageModel.messageGroupNotify;

    message.setIsRead = false;

    ParseResponse response = await message.save();

    if(response.success){
      _saveList(message, groupMessageModel, selectedUserID);
    } else {
      MainHelper.showAppNotificationAdvanced(context: context,
        title:"error".tr());
    }

  }

  _saveList(MessageModel messageModel, MessageGroupModel groupMessageModel,
      List<dynamic> memberIDs) async {
    MessageListModel messageListModel = MessageListModel();

    messageListModel.setMemberIDs = memberIDs;

    messageListModel.setAuthor = widget.currentUser!;
    messageListModel.setAuthorId = widget.currentUser!.objectId!;

    messageListModel.setGroupReceiver = groupMessageModel;
    messageListModel.setReceiverId = groupMessageModel.objectId!;
    messageListModel.setGroupReceiverId = groupMessageModel.objectId!;

    messageListModel.setMessage = messageModel;
    messageListModel.setMessageId = messageModel.objectId!;
    messageListModel.setText = messageModel.getMessageText!;
    messageListModel.setIsMessageFile = false;

    messageListModel.setMessageType = MessageModel.messageGroupNotify;

    messageListModel.setIsRead = false;

    messageListModel.incrementCounter = 1;
    ParseResponse parseResponse = await messageListModel.save();

    if(parseResponse.success){
      messageModel.setMessageList = messageListModel;
      messageModel.setMessageListId = messageListModel.objectId!;

      messageModel.save();
      MainHelper.hideLoadingDialog(context);

      MainHelper.goToNavigatorScreen(context,
        HomePage(
          currentUser: widget.currentUser,
          showPageWithIndex: 3,
        ),finish: true,back: false,
      );

      /*if (response.success) {
        MainHelper.hideLoadingDialog(context);

        MainHelper.goToNavigatorScreen(context,
          HomePage(
            currentUser: widget.currentUser,
            showPageWithIndex: 2,
          ),finish: true,back: false,
        );

        // MainHelper.goBackToPreviousPage(context);
      } else {
        MainHelper.hideLoadingDialog(context);
        MainHelper.showAppNotificationAdvanced(
          title: "group_creation.error_title".tr(),
          message: "group_creation.error_explain".tr(),
          context: context,
          isError: true,
        );

        // _sendNotificationsToMembers(selectedUsers,groupMessageModel);
      }*/
    } else {
      MainHelper.showAppNotificationAdvanced(context: context,
        title: "error".trim());
    }

  }

  // ============== Image picker method ===============
  void _pickImageFromDevice(BuildContext context) {
    showModalBottomSheet(
        context: context,
        builder: (context) {
          return MediaPicker(
            mediaList: mediaList,
            onPicked: (selectedList) {
              Navigator.pop(context);
              cropPhoto(selectedList.first.file!.path,true);
            },
            onCancel: () => Navigator.pop(context),
            mediaCount: MediaCount.single,
            mediaType: MediaType.image,
            decoration: PickerDecoration(
              actionBarPosition: ActionBarPosition.top,
              cancelIcon: const Icon(Icons.close),
              blurStrength: 2,
              completeText: 'upload'.tr(),
              loadingWidget: MainHelper.appLoading(),
            ),
          );
        });
  }

  void cropPhoto(String path, bool isAvatar) async {
    MainHelper.showLoadingDialog(context);

    CroppedFile? croppedFile = (await ImageCropper().cropImage(
      sourcePath: path,
      aspectRatioPresets: [
        isAvatar == true
            ? CropAspectRatioPreset.square
            : CropAspectRatioPreset.ratio16x9,
      ],
      aspectRatio: isAvatar == true
          ? const CropAspectRatio(ratioX: 4, ratioY: 4)
          : const CropAspectRatio(ratioX: 16, ratioY: 9),
      uiSettings: [
        AndroidUiSettings(
            toolbarTitle: "edit_photo".tr(),
            toolbarColor: kButtonTextColor,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: isAvatar == true
                ? CropAspectRatioPreset.square
                : CropAspectRatioPreset.ratio16x9,
            lockAspectRatio: false),
        IOSUiSettings(
          minimumAspectRatio: 1.0,
        )
      ],
    )); // as File;

    if (croppedFile != null) {
      setState(() {
        imagePath = croppedFile.path;
      });
    }

    MainHelper.hideLoadingDialog(context);
  }

  // ================= Notify users ===================
  _sendNotificationsToMembers(List<dynamic> members, MessageGroupModel group){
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
