// ignore_for_file: file_names
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

class PlugChallengeModel extends ParseObject implements ParseCloneable {

  static const String keyTableName = "PlugChallenge";

  PlugChallengeModel() : super(keyTableName);
  PlugChallengeModel.clone() : this();

  @override
  PlugChallengeModel clone(Map<String, dynamic> map) => PlugChallengeModel.clone()..fromJson(map);

  static String keyCreatedAt = "createdAt";
  static String keyObjectId = "objectId";

  static String keyHashtag = "hashtag";
  static String keyTitle = "title";
  static String keyDescription = "description";
  static String keyCategory = "category";
  static String keyReward = "reward";
  static String keyDeadline = "deadline";
  static String keyIsActive = "isActive";
  static String keyGuidelineUrl = "guidelineUrl";

  String? get getHashtag => get<String>(keyHashtag);
  set setHashtag(String hashtag) => set<String>(keyHashtag, hashtag);

  String? get getTitle => get<String>(keyTitle);
  set setTitle(String title) => set<String>(keyTitle, title);

  String? get getDescription => get<String>(keyDescription);
  set setDescription(String description) => set<String>(keyDescription, description);

  String? get getCategory => get<String>(keyCategory);
  set setCategory(String category) => set<String>(keyCategory, category);

  String? get getReward => get<String>(keyReward);
  set setReward(String reward) => set<String>(keyReward, reward);

  DateTime? get getDeadline => get<DateTime>(keyDeadline);
  set setDeadline(DateTime date) => set<DateTime>(keyDeadline, date);

  bool? get getActive => get<bool>(keyIsActive);
  set setActive(bool active) => set<bool>(keyIsActive, active);

  String? get getGuidelineUrl => get<String>(keyGuidelineUrl);
  set setGuidelineUrl(String url) => set<String>(keyGuidelineUrl, url);

}