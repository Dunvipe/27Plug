// ignore_for_file: file_names

import 'package:challenge/models/UserModel.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import 'LiveStreamingModel.dart';

class LiveDeviceCameraModel extends ParseObject implements ParseCloneable {

  static const String keyTableName = "LiveDeviceCamera";

  LiveDeviceCameraModel() : super(keyTableName);
  LiveDeviceCameraModel.clone() : this();

  @override
  LiveDeviceCameraModel clone(Map<String, dynamic> map) => LiveDeviceCameraModel.clone()..fromJson(map);

  static String keyCreatedAt = "createdAt";
  static String keyObjectId = "objectId";

  static String keyAuthor = "Author";
  static String keyAuthorId = "AuthorId";

  static String keyName = "Name";
  static String keyRandomUid = "randomUid";
  static String keyIsStreaming = "isStreaming";

  static String keyIsVideoEnabled = "isVideoEnabled";
  static String keyIsAudioEnabled = "isAudioEnabled";

  static String keyLivestream = "livestream";
  static String keyLivestreamId = "livestreamId";

  UserModel? get getAuthor => get<UserModel>(keyAuthor);
  set setAuthor(UserModel author) => set<UserModel>(keyAuthor, author);

  int? get getRandomUid => get<int>(keyRandomUid);
  set setRandomUid(int randomUid) => set<int>(keyRandomUid, randomUid);

  String? get getAuthorId => get<String>(keyAuthorId);
  set setAuthorId(String authorId) => set<String>(keyAuthorId, authorId);

  String? get getName => get<String>(keyName);
  set setName(String name) => set<String>(keyName, name);

  bool? get getIsStreaming => get<bool>(keyIsStreaming);
  set setIsStreaming(bool isStreaming) =>
      set<bool>(keyIsStreaming, isStreaming);

  bool? get getIsVideoEnabled => get<bool>(keyIsVideoEnabled);
  set setIsVideoEnabled(bool status) =>
      set<bool>(keyIsVideoEnabled, status);

  bool? get getIsAudioEnabled => get<bool>(keyIsAudioEnabled);
  set setIsAudioEnabled(bool status) =>
      set<bool>(keyIsAudioEnabled, status);

  LiveStreamingModel? get getLiveStream => get<LiveStreamingModel>(keyLivestream);
  set setLiveStream(LiveStreamingModel live)
                                => set<LiveStreamingModel>(keyLivestream, live);

  String? get getLiveStreamId => get<String>(keyLivestreamId);
  set setLiveStreamId(String liveStreamId)
                                  => set<String>(keyLivestreamId, liveStreamId);

}