// ignore_for_file: file_names
import 'package:challenge/models/UserModel.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:challenge/models/VideoModel.dart';

class VideoCommentModel extends ParseObject implements ParseCloneable {
  static const String keyTableName = "VideoComments";

  VideoCommentModel() : super(keyTableName);
  VideoCommentModel.clone() : this();

  @override
  VideoCommentModel clone(Map<String, dynamic> map) =>
      VideoCommentModel.clone()..fromJson(map);

  static String commentTypeText = "text";
  static String commentTypePull = "pull";
  static String commentTypeImage = "image";
  static String commentTypeGif = "gif";

  static String keyCreatedAt = "createdAt";
  static String keyObjectId = "objectId";

  static String keyAuthor = "author";
  static String keyAuthorId = "authorId";

  static String keyVideo = "video";
  static String keyVideoId = "videoId";

  static String keyIsReply = "isReply";
  static String keyFirstCommentId = "firstCommentId";
  static String keyType = "type";

  static String keyVotes = "votes";
  static String keyPollOptions = "pollOptions";

  static String keyTags = "tags";

  static String keyFile = "file";

  static String keyText = "text";
  static String keyLikes = "likes";
  static String keyDisLikes = "dislikes";
  static String keyLoves = "loves";
  static String keyAngry = "angry";
  static String keySad = "sad";

  static String keyPinned = "pinned";

  ParseFileBase? get getFile => get<ParseFileBase>(keyFile);
  set setFile(ParseFileBase file) => set<ParseFileBase>(keyFile, file);

  ParseRelation<ParseObject> get getPullOptions => getRelation(keyPollOptions);
  set setPullOption(List<ParseObject> options) =>
      addRelation(keyPollOptions, options);
  set removePullOption(List<ParseObject> options) =>
      removeRelation(keyPollOptions, options);

  List<dynamic>? get getVotes {
    List<dynamic> vote = [];

    List<dynamic>? votes = get<List<dynamic>>(keyVotes);
    if (votes != null && votes.isNotEmpty) {
      return votes;
    } else {
      return vote;
    }
  }

  set setVotes(String voteAuthorId) => setAddUnique(keyVotes, voteAuthorId);
  set removeVote(String voteAuthorId) => setRemove(keyVotes, voteAuthorId);

  List<dynamic>? get getTags {
    List<dynamic> tag = [];

    List<dynamic>? tags = get<List<dynamic>>(keyTags);
    if (tags != null && tags.isNotEmpty) {
      return tags;
    } else {
      return tag;
    }
  }

  set setTags(String userId) => setAddUnique(keyTags, userId);
  set removeTag(String userId) => setRemove(keyTags, userId);

  String? get getType => get<String>(keyType);
  set setType(String type) => set<String>(keyType, type);

  String? get getFirstCommentId => get<String>(keyFirstCommentId);
  set setFirstCommentId(String commentId) =>
      set<String>(keyFirstCommentId, commentId);

  bool? get isReply => get<bool>(keyIsReply);
  set setIsReply(bool status) => set<bool>(keyIsReply, status);

  bool? get isPinned => get<bool>(keyPinned);
  set setIsPinned(bool status) => set<bool>(keyPinned, status);

  List<dynamic>? get getLikes {
    List<dynamic> like = [];

    List<dynamic>? likes = get<List<dynamic>>(keyLikes);
    if (likes != null && likes.isNotEmpty) {
      return likes;
    } else {
      return like;
    }
  }

  set setLikes(String likeAuthorId) => setAddUnique(keyLikes, likeAuthorId);
  set removeLike(String likeAuthorId) => setRemove(keyLikes, likeAuthorId);

  List<dynamic>? get getDislikes {
    List<dynamic>? dislikes = get<List<dynamic>>(keyDisLikes);
    if (dislikes != null && dislikes.isNotEmpty) {
      return dislikes;
    } else {
      return [];
    }
  }

  set setDislike(String dislikeAuthorId) =>
      setAddUnique(keyDisLikes, dislikeAuthorId);
  set removeDislike(String dislikeAuthorId) {
    List<String> content = [];
    content.add(dislikeAuthorId);

    setRemoveAll(keyDisLikes, content);
  }

  List<dynamic>? get getLoves {
    List<dynamic> loves = [];

    List<dynamic>? lovesList = get<List<dynamic>>(keyLoves);
    if (lovesList != null && lovesList.isNotEmpty) {
      return lovesList;
    } else {
      return loves;
    }
  }

  set setLove(String likeAuthorId) => setAddUnique(keyLoves, likeAuthorId);
  set removeLove(String likeAuthorId) => setRemove(keyLoves, likeAuthorId);

  List<dynamic>? get getAngryList {
    List<dynamic> angry = [];

    List<dynamic>? angryList = get<List<dynamic>>(keyAngry);
    if (angryList != null && angryList.isNotEmpty) {
      return angryList;
    } else {
      return angry;
    }
  }

  set setAngry(String likeAuthorId) => setAddUnique(keyAngry, likeAuthorId);
  set removeAngry(String likeAuthorId) => setRemove(keyAngry, likeAuthorId);

  List<dynamic>? get getSadList {
    List<dynamic> sad = [];

    List<dynamic>? sadList = get<List<dynamic>>(keySad);
    if (sadList != null && sadList.isNotEmpty) {
      return sadList;
    } else {
      return sad;
    }
  }

  set setSad(String likeAuthorId) => setAddUnique(keySad, likeAuthorId);
  set removeSad(String likeAuthorId) => setRemove(keySad, likeAuthorId);

  UserModel? get getAuthor => get<UserModel>(keyAuthor);
  set setAuthor(UserModel author) => set<UserModel>(keyAuthor, author);

  String? get getAuthorId => get<String>(keyAuthorId);
  set setAuthorId(String authorId) => set<String>(keyAuthorId, authorId);

  String? get getText => get<String>(keyText);
  set setText(String text) => set<String>(keyText, text);

  String? get getVideoId => get<String>(keyVideoId);
  set setVideoId(String videoId) => set<String>(keyVideoId, videoId);

  VideoModel? get getVideo => get<VideoModel>(keyVideo);
  set setVideo(VideoModel video) => set<VideoModel>(keyVideo, video);
}
