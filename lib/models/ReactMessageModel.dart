// ignore_for_file: file_names


import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import 'UserModel.dart';

class ReactMessageModel extends ParseObject implements ParseCloneable {

  static const String keyTableName = "ReactMessage";

  ReactMessageModel() : super(keyTableName);
  ReactMessageModel.clone() : this();

  @override
  ReactMessageModel clone(Map<String, dynamic> map) => ReactMessageModel.clone()..fromJson(map);


  static String keyCreatedAt = "createdAt";
  static String keyObjectId = "objectId";

  static String keyAuthor = "Author";
  static String keyAuthorId = "AuthorId";
  static String keyTypeReact = "typeReact";
  static String keyMessageId = "messageId";

  String? get getObjectId => get<String>(keyObjectId);
  UserModel? get getAuthor => get<UserModel>(keyAuthor);
  set setAuthor(UserModel author) => set<UserModel>(keyAuthor, author);

  String? get getAuthorId => get<String>(keyAuthorId);
  set setAuthorId(String authorId) => set<String>(keyAuthorId, authorId);

  String? get getTypeReact => get<String>(keyTypeReact);
  set setTypeReact(String typeReact) => set<String>(keyTypeReact, typeReact);
  set removeTypeReact(String removeTypeReact) => setRemove(keyTypeReact, removeTypeReact);

  String? get getMessageId => get<String>(keyMessageId);
  set setMessageId(String typeReact) => set<String>(keyMessageId, typeReact);








}