// ignore_for_file: file_names

import 'package:challenge/models/GiftsModel.dart';
import 'package:challenge/models/UserModel.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

class PostsModel extends ParseObject implements ParseCloneable {

  static const String keyTableName = "Posts";

  PostsModel() : super(keyTableName);
  PostsModel.clone() : this();

  @override
  PostsModel clone(Map<String, dynamic> map) => PostsModel.clone()..fromJson(map);

  static String keyCreatedAt = "createdAt";
  static String keyObjectId = "objectId";

  static String keyAuthor = "Author";
  static String keyAuthorId = "AuthorId";

  static String keyLastDiamondAuthor = "LastDiamondAuthor";

  static String keyText = "text";
  static String keyImage = "image";
  static String keyComments = "comments";

  static String keyShare = "share";
  static String keyDiamonds = "diamonds";

  static String keyTextColor = "text_color";
  static String keyBackgroundColor = "background_color";

  static String keyLikes = "likes";
  static String keyLoves = "loves";
  static String keyAngry = "angry";
  static String keySad = "sad";

  static String keyExclusive = "exclusive";
  static String keyAllowedToSee = "allowedToSee";
  static String keyPostPrice = "post_price";

  GiftsModel? get getPostPrivatePrice => get<GiftsModel>(keyPostPrice);
  set setPostPrivatePrice(GiftsModel postPrivatePrice) => set<GiftsModel>(keyPostPrice, postPrivatePrice);
  set removePostPrivatePrice(GiftsModel postPrivatePrice) => setRemove(keyPostPrice, postPrivatePrice);

  List<dynamic>? get getAllowedToSee{

    List<dynamic> emptyAllowed = [];

    List<dynamic>? allowedList = get<List<dynamic>>(keyAllowedToSee);
    if(allowedList != null && allowedList.isNotEmpty){
      return allowedList;
    } else {
      return emptyAllowed;
    }
  }
  set setAllowedToSee(String userID) => setAddUnique(keyAllowedToSee, userID);

  UserModel? get getAuthor => get<UserModel>(keyAuthor);
  set setAuthor(UserModel author) => set<UserModel>(keyAuthor, author);

  String? get getAuthorId => get<String>(keyAuthorId);
  set setAuthorId(String authorId) => set<String>(keyAuthorId, authorId);

  String? get getText => get<String>(keyText);
  set setText(String text) => set<String>(keyText, text);

  String? get getTextColors => get<String>(keyTextColor);
  set setTextColors(String textColor) => set<String>(keyTextColor, textColor);

  String? get getBackgroundColor => get<String>(keyBackgroundColor);
  set setBackgroundColor(String backgroundColor) => set<String>(keyBackgroundColor, backgroundColor);

  ParseFileBase? get getImage => get<ParseFileBase>(keyImage);
  set setImage(ParseFileBase imageFile) => set<ParseFileBase>(keyImage, imageFile);

  List<dynamic>? get getComments{

    List<dynamic>? comments = get<List<dynamic>>(keyComments);
    if(comments != null && comments.isNotEmpty){
      return comments;
    } else {
      return [];
    }
  }
  set setComments(String commentId) => setAddUnique(keyComments, commentId);

  List<dynamic>? get getLikes{

    List<dynamic> like = [];

    List<dynamic>? likes = get<List<dynamic>>(keyLikes);
    if(likes != null && likes.isNotEmpty){
      return likes;
    } else {
      return like;
    }
  }

  set setLikes(String likeAuthorId) => setAddUnique(keyLikes, likeAuthorId);
  set removeLike(String likeAuthorId) => setRemove(keyLikes, likeAuthorId);

  UserModel? get getLastDiamondAuthor => get<UserModel>(keyLastDiamondAuthor);
  set setLastDiamondAuthor(UserModel author) => set<UserModel>(keyLastDiamondAuthor, author);

  List<dynamic>? get getShares => get<List<dynamic>>(keyShare);
  set setShares(String shareAuthorId) => setAdd(keyShare, shareAuthorId);

  int? get getDiamonds => get<int>(keyDiamonds);
  set addDiamonds(int diamonds) => setIncrement(keyDiamonds, diamonds);

  bool? get getExclusive{
    bool? exclusive = get<bool>(keyExclusive);
    if(exclusive != null){
      return exclusive;
    } else {
      return false;
    }
  }

  set setExclusive(bool exclusive) => set<bool>(keyExclusive, exclusive);
  String? get getPostId => get<String>(keyObjectId);

  List<dynamic>? get getLoves{

    List<dynamic> loves = [];

    List<dynamic>? lovesList = get<List<dynamic>>(keyLoves);
    if(lovesList != null && lovesList.isNotEmpty){
      return lovesList;
    } else {
      return loves;
    }
  }
  set setLove(String likeAuthorId) => setAddUnique(keyLoves, likeAuthorId);
  set removeLove(String likeAuthorId) => setRemove(keyLoves, likeAuthorId);

  List<dynamic>? get getAngryList{

    List<dynamic> angry = [];

    List<dynamic>? angryList = get<dynamic>(keyAngry);
    if(angryList != null && angryList.isNotEmpty){
      return angryList;
    } else {
      return angry;
    }
  }
  set setAngry(String likeAuthorId) => setAddUnique(keyAngry, likeAuthorId);
  set removeAngry(String likeAuthorId) => setRemove(keyAngry, likeAuthorId);

  List<dynamic>? get getSadList{

    List<dynamic> sad = [];

    List<dynamic>? sadList = get<List<dynamic>>(keySad);
    if(sadList != null && sadList.isNotEmpty){
      return sadList;
    } else {
      return sad;
    }
  }
  set setSad(String likeAuthorId) => setAddUnique(keySad, likeAuthorId);
  set removeSad(String likeAuthorId) => setRemove(keySad, likeAuthorId);

}