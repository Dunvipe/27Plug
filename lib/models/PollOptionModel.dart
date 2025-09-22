// ignore_for_file: file_names
import 'package:challenge/models/VideoCommentModel.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

class PollOptionModel extends ParseObject implements ParseCloneable {

  static const String keyTableName = "PullOptions";

  PollOptionModel() : super(keyTableName);
  PollOptionModel.clone() : this();

  @override
  PollOptionModel clone(Map<String, dynamic> map) => PollOptionModel.clone()..fromJson(map);

  static String commentTypeText = "text";
  static String commentTypeImage = "image";

  static String keyCreatedAt = "createdAt";
  static String keyObjectId = "objectId";

  static String keyComment = "comment";
  static String keyCommentId = "commentId";

  static String keyVotes = "votes";

  static String keyText = "text";
  static String keyFile = "file";

  VideoCommentModel? get getVideo => get<VideoCommentModel>(keyComment);
  set setVideo(VideoCommentModel comment) => set<VideoCommentModel>(keyComment, comment);

  String? get getCommentId => get<String>(keyCommentId);
  set setCommentId(String commentId) => set<String>(keyCommentId, commentId);

  String? get getText => get<String>(keyText);
  set setText(String text) => set<String>(keyText, text);

  ParseFileBase? get getFile => get<ParseFileBase>(keyFile);
  set setFile(ParseFileBase file) => set<ParseFileBase>(keyFile, file);

  List<dynamic>? get getVotes{

    List<dynamic> vote = [];

    List<dynamic>? votes = get<List<dynamic>>(keyVotes);
    if(votes != null && votes.isNotEmpty){
      return votes;
    } else {
      return vote;
    }
  }

  set setVotes(String voteAuthorId) => setAddUnique(keyVotes, voteAuthorId);
  set removeVote(String voteAuthorId) => setRemove(keyVotes, voteAuthorId);

}