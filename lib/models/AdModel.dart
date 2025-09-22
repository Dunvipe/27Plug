// ignore_for_file: file_names
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

class AdModel extends ParseObject implements ParseCloneable {

  static const String keyTableName = "Advertising";

  AdModel() : super(keyTableName);
  AdModel.clone() : this();

  @override
  AdModel clone(Map<String, dynamic> map) => AdModel.clone()..fromJson(map);

  static const adTypeVideo = "video";
  static const adTypeBanner = "banner";
  static const adTypeMediumImage = "medium_image";
  static const adTypeFullScreenImage = "full_screen_image";

  static String keyCreatedAt = "createdAt";
  static String keyObjectId = "objectId";

  static String keyTitle = "title";
  static String keyDescription = "description";
  static String keyType = "type";

  static String keyFile = "file";
  static String keyLink = "link";
  static String keyPresentationDuration = "PresentationDuration"; // in seconds

  static String keyClick = "click";
  static String keyActive = "isActive";

  static String keyIsVisitProfileEnabled = "visitUserProfile";
  static String keyUserId = "userId";

  String? get getTitle => get<String>(keyTitle);
  set setTitle(String title) => set<String>(keyTitle, title);

  String? get getDescription => get<String>(keyDescription);
  set setDescription(String description)
                                    => set<String>(keyDescription, description);

  String? get getType => get<String>(keyType);
  set setType(String type) => set<String>(keyType, type);

  ParseFileBase? get getFile => get<ParseFileBase>(keyFile);
  set setFile(ParseFileBase file) => set<ParseFileBase>(keyFile, file);

  String? get getLink => get<String>(keyLink);
  set setLink(String link) => set<String>(keyLink, link);

  int? get getPresentationDuration => get<int>(keyPresentationDuration);
  set setPresentationDuration(int duration) =>
                                   set<int>(keyPresentationDuration, duration);

  int? get getClick => get<int>(keyClick);
  set setClick(int click) => setIncrement(keyClick, click);

  bool? get getIsActive => get<bool>(keyActive);
  set setIsActive(bool isActive) => set<bool>(keyActive, isActive);

  String? get getUserId => get<String>(keyUserId);
  set setUserId(String objectId) => set<String>(keyUserId, objectId);

  bool? get isVisitProfileEnabled => get<bool>(keyIsVisitProfileEnabled);
  set setIsVisitProfileEnabled(bool isActive)
    => set<bool>(keyIsVisitProfileEnabled, isActive);

}