// ignore_for_file: file_names


import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import 'CallsModel.dart';
import 'GroupMessageModel.dart';
import 'MessageListModel.dart';
import 'StoriesModel.dart';
import 'UserModel.dart';

class MessageModel extends ParseObject implements ParseCloneable {

  static const String keyTableName = "Message";

  MessageModel() : super(keyTableName);
  MessageModel.clone() : this();

  @override
  MessageModel clone(Map<String, dynamic> map) => MessageModel.clone()..fromJson(map);


  static String messageTypeText = "text";
  static String messageTypeGif = "gif";
  static String messageTypeAudio = "audio";
  static String messageTypePicture = "picture";
  static String messageTypeCall = "call";
  static String messageStoryReply = "storyReply";
  static String messageGroupNotify = "groupNotify";
  static String textMessageForGroup = "textMessageForGroup";
  static String pictureMessageForGroup = "pictureMessageForGroup";
  static String audioMessageForGroup = "audioMessageForGroup";

  static String keyCreatedAt = "createdAt";
  static String keyObjectId = "objectId";
  static String keyMessageEmojis = "messageEmojis";

  static String keyAuthor = "Author";
  static String keyAuthorId = "AuthorId";

  static String keyReceiver = "Receiver";
  static String keyReceiverId = "ReceiverId";

  static String keyGroupReceiver = "GroupReceiver";
  static String keyGroupReceiverId = "GroupReceiverId";

  static const String keyText = "text";
  static const String keyMessageReact = "messageReact";

  static const String keyMessageFile = "messageFile";
  static const String keyIsMessageFile = "isMessageFile";

  static const String keyRead = "read";

  static const String keyListMessage = "messageList";
  static const String keyListMessageId = "messageListId";

  static const String keyGifMessage = "gifMessage";
  static const String keyPictureMessage = "pictureMessage";
  static const String keyAudioMessage = "audioMessage";

  static const String keyMessageType = "messageType";

  static const String keyCall = "call";

  static const String keyStoryReplied = "storyReplied";

  static String keyMembersIDs = "membersIDs";

  static String keyIsReply = "isReply";
  static String keyOriginalMessageType = "originalMessageType";
  static String keyOriginalMessageText = "originalMessageText";
  static String keyOriginalMessageAudio = "originalMessageAudio";
  static String keyOriginalMessageImage = "originalMessageImage";


  String? get getObjectId => get<String>(keyObjectId);

  List<dynamic>? get getMembersIDs{

    List<dynamic> members = [];

    List<dynamic>? membersIDs = get<List<dynamic>>(keyMembersIDs);
    if(membersIDs != null && membersIDs.isNotEmpty){
      return membersIDs;
    } else {
      return members;
    }
  }
  set setMemberID(String memberId) => setAddUnique(keyMembersIDs, memberId);
  set setMemberIDs(List<dynamic> memberIDs) => setAddAll(keyMembersIDs, memberIDs);
  set removeMemberID(String memberId) => setRemove(keyMembersIDs, memberId);

  MessageGroupModel? get getGroupReceiver => get<MessageGroupModel>(keyGroupReceiver);
  set setGroupReceiver(MessageGroupModel groupReceiver) => set<MessageGroupModel>(keyGroupReceiver, groupReceiver);

  String? get getGroupReceiverId => get<String>(keyGroupReceiverId);
  set setGroupReceiverId(String groupId) => set<String>(keyGroupReceiverId, groupId);


  UserModel? get getAuthor => get<UserModel>(keyAuthor);
  set setAuthor(UserModel author) => set<UserModel>(keyAuthor, author);

  String? get getAuthorId => get<String>(keyAuthorId);
  set setAuthorId(String authorId) => set<String>(keyAuthorId, authorId);

  UserModel? get getReceiver => get<UserModel>(keyReceiver);
  set setReceiver(UserModel author) => set<UserModel>(keyReceiver, author);

  String? get getReceiverId => get<String>(keyReceiverId);
  set setReceiverId(String authorId) => set<String>(keyReceiverId, authorId);

  String? get getMessageText => get<String>(keyText);
  set setMessageText(String message) => set<String>(keyText, message);

  set setMessageReact(String messageId) => setAddUnique(keyMessageReact, messageId);
  set removeMessageReact(String messageId) => setRemove(keyMessageReact, messageId);

  List<dynamic>? get getMessageReact{

    List<dynamic>? messageReact = get<List<dynamic>>(keyMessageReact);
    if(messageReact != null && messageReact.isNotEmpty){
      return messageReact;
    } else {
      return [];
    }
  }

  ParseFileBase? get getAudioFile => get<ParseFileBase>(keyAudioMessage);
  set setAudioFile(ParseFileBase messageFile) => set<ParseFileBase>(keyAudioMessage, messageFile);

  bool? get isMessageFile => get<bool>(keyMessageFile);
  set setIsMessageFile(bool isMessageFile) => set<bool>(keyMessageFile, isMessageFile);

  bool? get isRead => get<bool>(keyRead);
  set setIsRead(bool isRead) => set<bool>(keyRead, isRead);

  MessageListModel? get getMessageList => get<MessageListModel>(keyListMessage);
  set setMessageList(MessageListModel messageListModel) => set<MessageListModel>(keyListMessage, messageListModel);

  String? get getMessageListId => get<String>(keyListMessageId);
  set setMessageListId(String messageListId) => set<String>(keyListMessageId, messageListId);

  ParseFileBase? get getGifMessage => get<ParseFileBase>(keyGifMessage);
  set setGifMessage(ParseFileBase gifMessage) => set<ParseFileBase>(keyGifMessage, gifMessage);

  StoriesModel? get getStoryReplied => get<StoriesModel>(keyStoryReplied);
  set setStoryReplied(StoriesModel storyReplied) => set<StoriesModel>(keyStoryReplied, storyReplied);

  String? get getMessageType => get<String>(keyMessageType);
  set setMessageType(String messageType) => set<String>(keyMessageType, messageType);

  ParseFileBase? get getPictureMessage => get<ParseFileBase>(keyPictureMessage);
  set setPictureMessage(ParseFileBase pictureMessage) => set<ParseFileBase>(keyPictureMessage, pictureMessage);

  ParseFileBase? get getAudioMessage => get<ParseFileBase>(keyAudioMessage);
  set setAudioMessage(ParseFileBase audioMessage) => set<ParseFileBase>(keyAudioMessage, audioMessage);

  CallsModel? get getCall => get<CallsModel>(keyCall);
  set setCall(CallsModel call) => set<CallsModel>(keyCall, call);

  bool? get isReply => get<bool>(keyIsReply);
  set setIsReply(bool isReply) => set<bool>(keyIsReply, isReply);

  String? get getOriginalMessageType => get<String>(keyOriginalMessageType);
  set setOriginalMessageType(String type) => set<String>(keyOriginalMessageType, type);

  String? get getOriginalMessageText => get<String>(keyOriginalMessageText);
  set setOriginalMessageText(String text) => set<String>(keyOriginalMessageText, text);

  String? get getOriginalMessageAudio => get<String>(keyOriginalMessageAudio);
  set setOriginalMessageAudio(String audioUrl) => set<String>(keyOriginalMessageAudio, audioUrl);

  ParseFileBase? get getOriginalMessageImage => get<ParseFileBase>(keyOriginalMessageImage);
  set setOriginalMessageImage(ParseFileBase imageUrl) => set<ParseFileBase>(keyOriginalMessageImage, imageUrl);


  set setMessageEmojis(String messageEmojis) => setAddUnique(keyMessageEmojis, messageEmojis);
  set removeMessageEmojis(String messageEmojis) => setRemove(keyMessageEmojis, messageEmojis);

  List<dynamic>? get getMessageEmojis{

    List<dynamic>? messageEmojis = get<List<dynamic>>(keyMessageEmojis);
    if(messageEmojis != null && messageEmojis.isNotEmpty){
      return messageEmojis;
    } else {
      return [];
    }
  }



}