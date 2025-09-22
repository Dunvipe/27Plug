// ignore_for_file: file_names

import 'package:challenge/models/LiveStreamingModel.dart';
import 'package:challenge/models/PostModel.dart';
import 'package:challenge/models/UserModel.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import 'ChallengeModel.dart';
import 'GroupMessageModel.dart';

class NotificationsModel extends ParseObject implements ParseCloneable {

  static const String keyTableName = "Notifications";

  NotificationsModel() : super(keyTableName);
  NotificationsModel.clone() : this();

  @override
  NotificationsModel clone(Map<String, dynamic> map) => NotificationsModel.clone()..fromJson(map);

  static String notificationTypeFollowers = "followers";
  static String notificationTypeLikedPost = "postLiked";
  static String notificationTypeCommentPost = "postComment";
  static String notificationTypeLiveInvite = "liveInvite";
  static String notificationTypeChallengeInvite = "ChallengeInvite";

  static String keyCreatedAt = "createdAt";
  static String keyObjectId = "objectId";

  static String keyAuthor = "Author";
  static String keyAuthorId = "AuthorId";

  static String keyReceiver = "Receiver";
  static String keyReceiverId = "ReceiverId";

  static String keyChallenge = "Challenge";
  static String keyChallengeAuthor = "Challenge.Author";

  static String keyGroupMessage = "GroupMessage";
  static String keyGroupMessageAuthor = "GroupMessage.Author";

  static String keyPost = "Post";
  static String keyPostAuthor = "Post.Author";

  static String keyNotificationType = "type";

  static String keyRead = "read";
  static String keyDeclinedMessage = "declinedChallengeMessage";
  static String keyDescription = "description";

  static String keyLive = "Live";
  static String keyLiveAuthor = "Live.Author";

  UserModel? get getAuthor => get<UserModel>(keyAuthor);
  set setAuthor(UserModel author) => set<UserModel>(keyAuthor, author);

  String? get getAuthorId => get<String>(keyAuthorId);
  set setAuthorId(String authorId) => set<String>(keyAuthorId, authorId);

  UserModel? get getReceiver => get<UserModel>(keyReceiver);
  set setReceiver(UserModel author) => set<UserModel>(keyReceiver, author);

  PostsModel? get getPost => get<PostsModel>(keyPost);
  set setPost(PostsModel postsModel) => set<PostsModel>(keyPost, postsModel);

  ChallengeModel? get getChallenge => get<ChallengeModel>(keyChallenge);
  set setChallenge(ChallengeModel challengeModel) => set<ChallengeModel>(keyChallenge, challengeModel);

  UserModel? get getChallengeAuthor => get<UserModel>(keyChallengeAuthor);
  set setChallengeAuthor(UserModel userModel) => set<UserModel>(keyChallengeAuthor, userModel);

  MessageGroupModel? get getMessageGroup => get<MessageGroupModel>(keyGroupMessage);
  set setMessageGroup(MessageGroupModel group) => set<MessageGroupModel>(keyGroupMessage, group);

  UserModel? get getMessageGroupAuthor => get<UserModel>(keyGroupMessageAuthor);
  set settMessageGroupAuthor(UserModel userModel) => set<UserModel>(keyGroupMessageAuthor, userModel);

  String? get getReceiverId => get<String>(keyReceiverId);
  set setReceiverId(String authorId) => set<String>(keyReceiverId, authorId);

  String? get getNotificationType => get<String>(keyNotificationType);
  set setNotificationType(String notificationType) => set<String>(keyNotificationType, notificationType);

  bool? get isRead {
    bool? read = get<bool>(keyRead);
    if(read != null){
      return read;
    } else {
      return false;
    }
  }
  set setRead(bool read) => set<bool>(keyRead, read);

  LiveStreamingModel? get getLive => get<LiveStreamingModel>(keyLive);
  set setLive(LiveStreamingModel live) => set<LiveStreamingModel>(keyLive, live);

  String? get getDeclinedMessage => get<String>(keyDeclinedMessage);
  set setDeclinedMessage(String message) => set<String>(keyDeclinedMessage, message);

  String? get getDescription => get<String>(keyDescription);
  set setDescription(String message) => set<String>(keyDescription, message);

}