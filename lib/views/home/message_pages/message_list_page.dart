import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:localstorage/localstorage.dart';

import '../../../models/LocalMessagesModel.dart';
import '../../../models/MessageListModel.dart';
import '../../../models/MessageModel.dart';
import '../../../models/StoriesAuthorsModel.dart';
import '../../../models/UserModel.dart';
import '../../../utilities/helper_classes/actions_helper.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../utilities/main_utilities/colors.dart';

import '../../../utilities/main_utilities/size.dart';
import '../../../widgets/bottom_sheet__body_widget.dart';
import '../../../widgets/bottom_sheet_button_widget.dart';
import '../../../widgets/components_widgets/custom_container.dart';
import '../../../widgets/components_widgets/custom_text.dart';
import '../../../widgets/custom_widgets/button_widget.dart';
import '../../../widgets/tab_row.dart';
import 'group_creation_page.dart';
import 'message_goup_page.dart';
import 'message_page.dart';

class MessagesListPage extends StatefulWidget {
  static const String route = '/home/messages';
  final UserModel? currentUser;

  const MessagesListPage({Key? key, this.currentUser}) : super(key: key);

  @override
  State<MessagesListPage> createState() => _MessagesListPageState();
}

class _MessagesListPageState extends State<MessagesListPage>
    with TickerProviderStateMixin {
  get size => MediaQuery.of(context).size;

  LocalStoredListMessages listMessages = LocalStoredListMessages();
  LocalStoredMessages messagesToStore = LocalStoredMessages();
  LocalStorage localStorage = LocalStorage("messages");
  bool initialized = false;

  int tabsLength = 2;
  int tabMessages = 0;
  int tabGroupMessages = 1;
  late TabController _tabController;
  int tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _getAllAuthors();
    _tabController = TabController(
        vsync: this, length: tabsLength, animationDuration: Duration.zero)
      ..addListener(() {
        setState(() {
          tabIndex = _tabController.index;
        });
      });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: kTransparentColor,
      appBar: AppBar(
        backgroundColor: kTransparentColor,
        centerTitle: MainHelper.isIOSPlatform() ? true : false,
        title: CustomText("chat_".tr(), color: kContentColorDarkTheme),
        bottom: TabBar(
          isScrollable: true,
          enableFeedback: false,
          controller: _tabController,
          indicatorColor: kTransparentColor,
          unselectedLabelColor: kTabIconDefaultColor,
          labelColor: kContentColorDarkTheme,
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
          indicatorSize: TabBarIndicatorSize.label,
          indicatorPadding: const EdgeInsets.only(top: 5),
          dividerHeight: 0,
          indicator: const BoxDecoration(color: kTransparentColor,),
          tabs: [
            TabRow(
              position: tabMessages,
              imagePath: "assets/images/ic_chat.png",
              screenSize: size,
              tabIndex: tabIndex,
            ),
            TabRow(
              position: tabGroupMessages,
              imagePath: "assets/images/ic_chat_group.png",
              screenSize: size,
              tabIndex: tabIndex,
            ),
          ],
        ),
        automaticallyImplyLeading: false,
        toolbarHeight: size.height * 0.07,
        actions: [
          TextButton(
            onPressed: () => openSheet(),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.more_vert,
                  color: kContentColorDarkTheme, ),
              ],
            ),
          )
        ],
      ),
      body: _getBody(),
    );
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
          child: Padding(
            padding: const EdgeInsets.only(bottom: 60),
            child: TabBarView(controller: _tabController, children: [
              ListView(
                children: [
                  CustomContainer(child: loadMessages(widget.currentUser!)),
                ],
              ),
              ListView(
                children: [
                  CustomContainer(
                    child: loadGroupMessages(widget.currentUser!),
                  ),
                ],
              )
            ]),
          ),
        ),
      ],
    );
  }

  // ================ Stories =================
  List<StoriesAuthorsModel> authorsList = [];
  int startIndex = 0;

  _getAllAuthors() async {
    QueryBuilder<StoriesAuthorsModel> query =
        QueryBuilder<StoriesAuthorsModel>(StoriesAuthorsModel());

    query.includeObject([
      StoriesAuthorsModel.keyAuthor,
      StoriesAuthorsModel.keyLastStory,
      StoriesAuthorsModel.keyStoriesList,
    ]);

    query.whereGreaterThan(
        StoriesAuthorsModel.keyLastStoryExpiration, DateTime.now());
    query.orderByAscending(StoriesAuthorsModel.keyLastStorySeen);

    ParseResponse parseResponse = await query.query();

    if (parseResponse.success) {
      if (parseResponse.result != null) {
        for (StoriesAuthorsModel storyAuthorModel in parseResponse.results!) {
          if (!authorsList.contains(storyAuthorModel)) {
            authorsList.add(storyAuthorModel);
          }
        }
      }
    }
  }

  // ================ Messages ================
  Widget loadGroupMessages(UserModel currentUser) {
    QueryBuilder<MessageListModel> queryBuilder =
        QueryBuilder<MessageListModel>(MessageListModel());

    queryBuilder.whereContainedIn(
        MessageListModel.keyMembersIDs, [widget.currentUser!.objectId!]);
    queryBuilder.orderByDescending(MessageListModel.keyUpdatedAt);

    queryBuilder.includeObject([
      MessageListModel.keyAuthor,
      MessageListModel.keyReceiver,
      MessageListModel.keyMessage,
      MessageListModel.keyCall,
      MessageListModel.keyGroupReceiver
    ]);

    return ParseLiveListWidget<MessageListModel>(
      query: queryBuilder,
      reverse: false,
      lazyLoading: true,
      listenOnAllSubItems: true,
      shrinkWrap: true,
      scrollPhysics: const NeverScrollableScrollPhysics(),
      duration: const Duration(milliseconds: 200),
      childBuilder: (BuildContext context,
          ParseLiveListElementSnapshot<ParseObject> snapshot) {
        if (snapshot.hasData) {
          MessageListModel chatMessage =
              snapshot.loadedData! as MessageListModel;

          UserModel chatUser = chatMessage.getAuthorId! == currentUser.objectId!
              ? chatMessage.getReceiver != null
                  ? chatMessage.getReceiver!
                  : currentUser
              : chatMessage.getAuthor!;

          bool isMe =
              chatMessage.getAuthorId! == currentUser.objectId! ? true : false;

          return ButtonWidget(
            height: 50,
            onTap: () {
              MainHelper.goToNavigatorScreen(
                  context,
                  GroupMessagePage(
                    currentUser: currentUser,
                    groupModel: chatMessage.getGroupReceiver,
                  ));
            },
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (chatMessage.getMessageType ==
                          MessageModel.messageGroupNotify ||
                      chatMessage.getMessageType ==
                          MessageModel.textMessageForGroup ||
                      chatMessage.getMessageType ==
                          MessageModel.pictureMessageForGroup)
                    ActionsHelper.groupCover(
                      chatMessage.getGroupReceiver!,
                      borderColor: kContentColorDarkTheme,
                      imageColor: kContentColorDarkTheme,
                      width: 65,
                      height: 65,
                    ),
                  if (chatMessage.getMessageType !=
                          MessageModel.messageGroupNotify &&
                      chatMessage.getMessageType !=
                          MessageModel.textMessageForGroup &&
                      chatMessage.getMessageType !=
                          MessageModel.pictureMessageForGroup)
                    CustomContainer(
                      height: 65,
                      width: 60,
                      color: kContentColorDarkTheme,
                      child: ActionsHelper.avatarWidget(
                        chatUser,
                        height: 65,
                        width: 65,

                      ),
                    ),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (chatMessage.getGroupReceiverId == null)
                              CustomText(
                                chatUser.getFullName!,
                                fontSize: kMessageUserNameFontSize,
                                fontWeight: FontWeight.w600,
                                color: kContentColorDarkTheme,
                                marginLeft: 10,
                                marginTop: 5,
                                marginRight: 5,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            if (chatMessage.getGroupReceiverId != null)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CustomText(
                                    chatMessage.getGroupReceiver!.getGroupName!,
                                    fontSize: kMessageUserNameFontSize,
                                    fontWeight: FontWeight.w600,
                                    color: kContentColorDarkTheme,
                                    marginLeft: 10,
                                    marginRight: 5,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                  CustomText(
                                    MainHelper.getGroupType(
                                        chatMessage.getGroupReceiver!.
                                        getMembers!.length),
                                    fontSize: 15,
                                    color: kContentColorDarkTheme.withOpacity(0.8),
                                    marginLeft: 10,
                                    marginRight: 20,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ],
                              ),
                            Row(
                              children: [
                                Visibility(
                                  visible: chatMessage.getAuthorId ==
                                          currentUser.objectId &&
                                      chatMessage.getMessageType !=
                                          MessageModel.messageTypeCall &&
                                      chatMessage.getMessageType !=
                                          MessageModel.messageGroupNotify &&
                                      chatMessage.getMessageType ==
                                          MessageModel.textMessageForGroup &&
                                      chatMessage.getMessageType ==
                                          MessageModel.pictureMessageForGroup,
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.only(top: 7, left: 10),
                                    child: SvgPicture.asset(
                                      "assets/svg/ic_sent_message.svg",
                                      color: MainHelper.getColorStandard(),
                                    ),
                                  ),
                                ),
                                if (chatMessage.getMessageType ==
                                        MessageModel.messageGroupNotify ||
                                    chatMessage.getMessageType ==
                                        MessageModel.textMessageForGroup ||
                                    chatMessage.getMessageType ==
                                        MessageModel.pictureMessageForGroup)
                                  messageTypeGroup(
                                    chatMessage: chatMessage,
                                    isMe: isMe,
                                  ),
                                if (chatMessage.getMessageType ==
                                    MessageModel.messageTypeText)
                                  messageTypeText(
                                    chatMessage: chatMessage,
                                    isMe: isMe,
                                  ),
                                if (chatMessage.getMessageType ==
                                    MessageModel.messageTypeGif)
                                  messageTypeGif(),
                                if (chatMessage.getMessageType ==
                                    MessageModel.messageStoryReply)
                                  messageTypeStoryReply(),
                                if (chatMessage.getMessageType ==
                                    MessageModel.messageTypePicture)
                                  messageTypePicture(
                                    chatMessage: chatMessage,
                                    isMe: isMe,
                                  ),
                                if (chatMessage.getMessageType ==
                                    MessageModel.messageTypeCall)
                                  messageTypeCall(
                                    chatMessage: chatMessage,
                                    isMe: isMe,
                                    currentUser: currentUser,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _getMessageTimeAndStatus(
                      chatMessage: chatMessage, isMe: isMe),
                ],
              ),
            ),
          );
        } else {
          return Container();
        }
      },
      queryEmptyElement: CustomContainer(
        height: size.height * 0.7,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ActionsHelper.noContentMessage(
              context: context,
              text: 'message_screen.no_groups'.tr(),
              pngImage: "assets/images/no_group.png",
            ),
          ],
        ),
      ),
      listLoadingElement: CustomContainer(
        width: size.width,
        height: size.height * 0.7,
        child: Center(
          child: MainHelper.appLoading(),
        ),
      ),
    );
  }

  Widget loadMessages(UserModel currentUser) {
    QueryBuilder<MessageListModel> queryFrom =
        QueryBuilder<MessageListModel>(MessageListModel());

    queryFrom.whereEqualTo(MessageListModel.keyAuthorId, currentUser.objectId!);
    queryFrom.whereValueExists(MessageListModel.keyGroupReceiverId, false);

    QueryBuilder<MessageListModel> queryTo =
        QueryBuilder<MessageListModel>(MessageListModel());
    queryTo.whereEqualTo(MessageListModel.keyReceiverId, currentUser.objectId!);

    QueryBuilder<MessageListModel> queryBuilder =
        QueryBuilder.or(MessageListModel(), [queryFrom, queryTo]);

    queryBuilder.orderByDescending(MessageListModel.keyUpdatedAt);

    queryBuilder.includeObject([
      MessageListModel.keyAuthor,
      MessageListModel.keyReceiver,
      MessageListModel.keyMessage,
      MessageListModel.keyCall,
      MessageListModel.keyGroupReceiver
    ]);

    return ParseLiveListWidget<MessageListModel>(
      query: queryBuilder,
      reverse: false,
      lazyLoading: true,
      listenOnAllSubItems: true,
      shrinkWrap: true,
      scrollPhysics: const NeverScrollableScrollPhysics(),
      duration: const Duration(milliseconds: 200),
      childBuilder: (BuildContext context,
          ParseLiveListElementSnapshot<ParseObject> snapshot) {
        if (snapshot.hasData) {
          MessageListModel chatMessage =
              snapshot.loadedData! as MessageListModel;

          UserModel chatUser = chatMessage.getAuthorId! == currentUser.objectId!
              ? chatMessage.getReceiver != null
                  ? chatMessage.getReceiver!
                  : currentUser
              : chatMessage.getAuthor!;

          bool isMe =
              chatMessage.getAuthorId! == currentUser.objectId! ? true : false;

          return ButtonWidget(
            height: 50,
            onTap: () {
              if (chatMessage.getMessageType ==
                      MessageModel.messageGroupNotify ||
                  chatMessage.getMessageType ==
                      MessageModel.textMessageForGroup ||
                  chatMessage.getMessageType ==
                      MessageModel.pictureMessageForGroup) {
                MainHelper.goToNavigatorScreen(
                    context,
                    GroupMessagePage(
                      currentUser: currentUser,
                      groupModel: chatMessage.getGroupReceiver,
                    ));
              } else {
                if (currentUser.getBlockedUsersIDs!
                    .contains(chatUser.objectId)) {
                  MainHelper.showAppNotificationAdvanced(
                      context: context,
                      title: 'message_screen.unable_access_title'.tr(),
                      message: 'message_screen.blocked_user_message'.tr());
                } else if (chatUser.getBlockedUsersIDs!
                    .contains(currentUser.objectId)) {
                  MainHelper.showAppNotificationAdvanced(
                      context: context,
                      title: 'message_screen.unable_access_title'.tr(),
                      message: 'message_screen.blocked_message'.tr());
                } else {
                  MainHelper.goToNavigatorScreen(
                    context,
                    MessagePage(
                      currentUser: currentUser,
                      mUser: chatUser,
                    ),
                  );
                }
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (chatMessage.getMessageType ==
                          MessageModel.messageGroupNotify ||
                      chatMessage.getMessageType ==
                          MessageModel.textMessageForGroup ||
                      chatMessage.getMessageType ==
                          MessageModel.pictureMessageForGroup)
                    ActionsHelper.groupCover(chatMessage.getGroupReceiver!),
                  if (chatMessage.getMessageType !=
                          MessageModel.messageGroupNotify &&
                      chatMessage.getMessageType !=
                          MessageModel.textMessageForGroup &&
                      chatMessage.getMessageType !=
                          MessageModel.pictureMessageForGroup)
                    CustomContainer(
                      height: 65,
                      width: 65,
                      marginRight: 5,
                      child: ActionsHelper.avatarWidget(
                        chatUser,
                        height: 65,
                        width: 65,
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
                            if (chatMessage.getGroupReceiverId == null)
                              CustomText(
                                chatUser.getFullName!,
                                fontSize: kMessageUserNameFontSize,
                                fontWeight: FontWeight.w600,
                                marginLeft: 10,
                                color: kContentColorDarkTheme,
                                marginTop: 5,
                                marginRight: 10,
                              ),
                            if (chatMessage.getGroupReceiverId != null)
                              CustomText(
                                chatMessage.getGroupReceiver!.getGroupName!,
                                fontSize: kMessageUserNameFontSize,
                                fontWeight: FontWeight.w600,
                                marginLeft: 10,
                                color: kContentColorDarkTheme,
                                marginRight: 10,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,

                              ),
                            Row(
                              children: [
                                Visibility(
                                  visible: chatMessage.getAuthorId ==
                                          currentUser.objectId &&
                                      chatMessage.getMessageType !=
                                          MessageModel.messageTypeCall &&
                                      chatMessage.getMessageType !=
                                          MessageModel.messageGroupNotify &&
                                      chatMessage.getMessageType ==
                                          MessageModel.textMessageForGroup &&
                                      chatMessage.getMessageType ==
                                          MessageModel.pictureMessageForGroup,
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.only(top: 7, left: 10),
                                    child: SvgPicture.asset(
                                      "assets/svg/ic_sent_message.svg",
                                      color: kContentColorDarkTheme,
                                    ),
                                  ),
                                ),
                                if (chatMessage.getMessageType ==
                                        MessageModel.messageGroupNotify ||
                                    chatMessage.getMessageType ==
                                        MessageModel.textMessageForGroup ||
                                    chatMessage.getMessageType ==
                                        MessageModel.pictureMessageForGroup)
                                  CustomContainer(
                                    width:
                                        MediaQuery.of(context).size.width / 1.5,
                                    child: Row(
                                      children: [
                                        if (chatMessage.getAuthor!.objectId ==
                                            widget.currentUser!.objectId)
                                          CustomText(
                                            "you_".tr(),
                                            marginTop: 2,
                                            marginLeft: 10,
                                            color: !chatMessage.isRead! && !isMe
                                                ? Colors.redAccent
                                                : kContentColorDarkTheme
                                                    .withOpacity(0.5),
                                            overflow: TextOverflow.ellipsis,
                                            fontWeight: FontWeight.bold,



                                          ),
                                        if (chatMessage.getAuthor!.objectId !=
                                            widget.currentUser!.objectId)
                                          CustomText(
                                            "${chatMessage.getAuthor!.getFirstName!.toUpperCase()}:",
                                            marginTop: 2,
                                            marginLeft: 10,
                                            color: !chatMessage.isRead! && !isMe
                                                ? Colors.redAccent
                                                : kContentColorDarkTheme
                                                    .withOpacity(0.5),
                                            overflow: TextOverflow.ellipsis,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        CustomText(
                                          chatMessage.getText!.substring(
                                              0,
                                              chatMessage.getText!.length > 10
                                                  ? 10
                                                  : chatMessage
                                                      .getText!.length),
                                          marginTop: 2,
                                          marginLeft: 10,
                                          color: !chatMessage.isRead! && !isMe
                                              ? Colors.redAccent
                                              : kContentColorDarkTheme
                                                  .withOpacity(0.5),
                                          overflow: TextOverflow.ellipsis,
                                          fontWeight:
                                              !chatMessage.isRead! && !isMe
                                                  ? FontWeight.bold
                                                  : FontWeight.normal,
                                        ),
                                      ],
                                    ),
                                  ),
                                if (chatMessage.getMessageType ==
                                    MessageModel.messageTypeText)
                                  messageTypeText(
                                    chatMessage: chatMessage,
                                    isMe: isMe,
                                  ),
                                if (chatMessage.getMessageType ==
                                    MessageModel.messageTypeGif)
                                  messageTypeGif(),
                                if (chatMessage.getMessageType ==
                                    MessageModel.messageStoryReply)
                                  messageTypeStoryReply(),
                                if (chatMessage.getMessageType ==
                                    MessageModel.messageTypePicture)
                                  messageTypePicture(
                                    chatMessage: chatMessage,
                                    isMe: isMe,
                                  ),
                                if (chatMessage.getMessageType ==
                                    MessageModel.messageTypeCall)
                                  messageTypeCall(
                                    chatMessage: chatMessage,
                                    isMe: isMe,
                                    currentUser: currentUser,
                                  ),
                              ],
                            ),
                          ],
                        )),
                      ],
                    ),
                  ),
                  _getMessageTimeAndStatus(
                      chatMessage: chatMessage, isMe: isMe),
                ],
              ),
            ),
          );
        } else {
          return Container();
        }
      },
      queryEmptyElement: CustomContainer(
        height: size.height * 0.7,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ActionsHelper.noContentMessage(
              context: context,
              text: 'message_screen.no_message'.tr(),
              pngImage: "assets/images/ic_empty_chat.png",
            ),
          ],
        ),
      ),
      listLoadingElement: CustomContainer(
        width: size.width,
        height: size.height * 0.7,
        child: Center(
          child: MainHelper.appLoading(),
        ),
      ),
    );
  }

  Widget _getMessageTimeAndStatus({
    required MessageListModel chatMessage,
    required bool isMe,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              MainHelper.getMessageListTime(chatMessage.updatedAt!),
              marginLeft: 5,
              marginRight: 5,
              marginBottom: 5,
              color: kGrayColor,
              fontSize: 11,
            ),
          ],
        ),
        !chatMessage.isRead! && !isMe
            ? CustomContainer(
                borderRadius: 100,
                color: kRedColor1,
                marginRight: 5,
                child: CustomText(
                  chatMessage.getCounter.toString(),
                  color: Colors.white,
                  marginRight: 8,
                  marginTop: 2,
                  marginLeft: 8,
                  marginBottom: 2,
                  fontSize: 11,
                ),
              )
            : Container(),
      ],
    );
  }

  Widget messageTypeGroup({
    required MessageListModel chatMessage,
    required bool isMe,
  }) {
    return Row(
      children: [
        if (chatMessage.getAuthor!.objectId == widget.currentUser!.objectId)
          CustomText(
            "you_".tr(),
            marginTop: 2,
            marginLeft: 10,
            fontSize: kMessagePreviewFontSize,
            color: !chatMessage.isRead! && !isMe
                ? MainHelper.getColorStandard()
                : MainHelper.getColorStandard().withOpacity(0.5),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            fontWeight: FontWeight.bold,
          ),
        if (chatMessage.getAuthor!.objectId != widget.currentUser!.objectId)
          CustomText(
            "${chatMessage.getAuthor!.getFirstName!.substring(
    0,
    chatMessage.getAuthor!.getFirstName!.length > 10
    ? 10
        : chatMessage.getAuthor!.getFirstName!.length)}:",
            marginTop: 2,
            marginLeft: 10,
            fontSize: kMessagePreviewFontSize,
            color: !chatMessage.isRead! && !isMe
                ? MainHelper.getColorStandard()
                : MainHelper.getColorStandard().withOpacity(0.5),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            fontWeight: FontWeight.bold,
          ),
        CustomText(
          chatMessage.getText!.substring(
              0,
              chatMessage.getText!.length > 10
                  ? 10
                  : chatMessage.getText!.length),
          fontSize: kMessagePreviewFontSize,
          marginTop: 2,
          marginLeft: 5,
          color: !chatMessage.isRead! && !isMe
              ? MainHelper.getColorStandard()
              : MainHelper.getColorStandard().withOpacity(0.5),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          fontWeight: !chatMessage.isRead! && !isMe
              ? FontWeight.bold
              : FontWeight.normal,
        ),
      ],
    );
  }

  Widget messageTypeText({
    required MessageListModel chatMessage,
    required bool isMe,
  }) {
    return CustomContainer(
      child:ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width*0.6),
        child: CustomText(
          chatMessage.getText!,
               marginLeft: 10,
          fontSize: kMessagePreviewFontSize,
          color: !chatMessage.isRead! && !isMe
            ? kContentColorDarkTheme
            : kContentColorDarkTheme.withOpacity(0.5),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          fontWeight:
              !chatMessage.isRead! && !isMe ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Widget messageTypeGif() {
    return const CustomContainer(
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.only(left: 5),
            child: Icon(
              Icons.attach_file,
              size: 16,
              color: kGrayColor,
            ),
          ),
          Icon(
            Icons.gif,
            size: 40,
            color: kGrayColor,
          ),
        ],
      ),
    );
  }

  Widget messageTypeStoryReply() {
    return Row(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 5, top: 8),
          child: SvgPicture.asset(
            "assets/svg/estados_selected.svg",
            color: kPrimaryColor,
            height: 12,
            width: 12,
          ),
        ),
        CustomText(
          "stories.story_reply".tr(),
          color: kGrayColor,
          marginLeft: 5,
          marginTop: 7,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget messageTypePicture({
    required MessageListModel chatMessage,
    required bool isMe,
  }) {
    return CustomContainer(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 8),
            child: Icon(
              Icons.photo_camera,
              size: size.width * 0.03,
              color: !chatMessage.isRead! && !isMe
                  ? kContentColorDarkTheme
                  : kContentColorDarkTheme.withOpacity(0.5),
            ),
          ),
          CustomText(
            MessageModel.messageTypePicture,
            marginLeft: 5,
            color: !chatMessage.isRead! && !isMe
                ? kContentColorDarkTheme
                : kContentColorDarkTheme.withOpacity(0.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            fontSize: kMessagePreviewFontSize,
            fontWeight: !chatMessage.isRead! && !isMe
                ? FontWeight.bold
                : FontWeight.normal,
          ),
        ],
      ),
    );
  }

  Widget messageTypeCall({
    required MessageListModel chatMessage,
    required bool isMe,
    required UserModel currentUser,
  }) {
    return CustomContainer(
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 5),
            child: Icon(
              chatMessage.getCall!.getAuthorId == currentUser.objectId!
                  ? Icons.call_made
                  : Icons.call_received,
              size: 20,
              color: kGrayColor,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 5),
            child: Icon(
              chatMessage.getCall!.getIsVoiceCall!
                  ? Icons.call
                  : Icons.videocam,
              size: 24,
              color: kGrayColor,
            ),
          ),
          CustomText(
            chatMessage.getCall!.getAccepted!
                ? chatMessage.getCall!.getDuration!
                : "push_notifications.missed_call_title".tr(),
            marginTop: 5,
            marginLeft: 5,
            color:
                !chatMessage.isRead! && !isMe ? Colors.redAccent : kGrayColor,
            overflow: TextOverflow.ellipsis,
            fontSize: 17,
            maxLines: 1,
            fontWeight: !chatMessage.isRead! && !isMe
                ? FontWeight.bold
                : FontWeight.normal,
          ),
        ],
      ),
    );
  }

  // ============== Bottom sheet =================
  void openSheet() async {
    showModalBottomSheet(
        context: (context),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        enableDrag: true,
        isDismissible: true,
        builder: (context) {
          return BottomSheetBody(
            title: "message_screen.chat_group_title".tr(),
            height: 0.2,
            bodyContent: Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                BottomSheetButton(
                  buttonText: "message_screen.create_chat_group".tr(),
                  icon: Icons.group_add,
                  onTap: () {
                    MainHelper.hideLoadingDialog(context);

                    MainHelper.goToNavigatorScreen(
                        context,
                        GroupCreationPage(
                          currentUser: widget.currentUser,
                        ));
                  },
                ),
              ],
            ),
          );
        });
  }
}
