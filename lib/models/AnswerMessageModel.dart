// ignore_for_file: file_names


import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import 'UserModel.dart';

class AnswerMessageModel extends ParseObject implements ParseCloneable {

  static const String keyTableName = "AnswerMessage";

  AnswerMessageModel() : super(keyTableName);
  AnswerMessageModel.clone() : this();

  @override
  AnswerMessageModel clone(Map<String, dynamic> map) => AnswerMessageModel.clone()..fromJson(map);


  static String keyCreatedAt = "createdAt";
  static String keyObjectId = "objectId";
  static String keyAuthor = "Author";
  static String keyAuthorId = "AuthorId";

  static String keyMessageId = "messageId";
  static String keyMessageRepliedId = "messageRepliedId";

  String? get getObjectId => get<String>(keyObjectId);
  UserModel? get getAuthor => get<UserModel>(keyAuthor);
  set setAuthor(UserModel author) => set<UserModel>(keyAuthor, author);

  String? get getAuthorId => get<String>(keyAuthorId);
  set setAuthorId(String authorId) => set<String>(keyAuthorId, authorId);

  String? get getMessageRepliedId => get<String>(keyMessageRepliedId);
  set setMessageRepliedId(String typeReact) => set<String>(keyMessageRepliedId, typeReact);
  set removeMessageRepliedId(String removeTypeReact) => setRemove(keyMessageRepliedId, removeTypeReact);

  String? get getMessageId => get<String>(keyMessageId);
  set setMessageId(String typeReact) => set<String>(keyMessageId, typeReact);

}