import 'package:flutter/cupertino.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import '../models/UserModel.dart';
import '../models/VideoCommentModel.dart';

class VideoCommentCommentService {

  static Future<dynamic> likeComment({
    required VideoCommentModel comment,
    required UserModel user,
    required Function() onCommentUpdated,
  }) async {
    QueryBuilder<VideoCommentModel> query =
    QueryBuilder<VideoCommentModel>(VideoCommentModel())
      ..whereEqualTo(VideoCommentModel.keyObjectId, comment.objectId);

    ParseResponse response = await query.query();

    if(response.success && response.results != null){
      VideoCommentModel updatedComment = response.results?.first;

      if(updatedComment.getLikes!.contains(user.objectId)){
        updatedComment.removeLike = user.objectId!;
        updatedComment.save();
      } else {
        updatedComment.setLikes = user.objectId!;
        updatedComment.save();
      }

      await onCommentUpdated() as Function();
    }
  }

  static dislikeComment({
    required VideoCommentModel comment,
    required UserModel user,
    VoidCallback? onCommentUpdated,
  }) async {
    QueryBuilder<VideoCommentModel> query =
    QueryBuilder<VideoCommentModel>(VideoCommentModel())
      ..whereEqualTo(VideoCommentModel.keyObjectId, comment.objectId);

    ParseResponse response = await query.query();

    if(response.success && response.results != null){
      VideoCommentModel updatedComment = response.results?.first;

      if(updatedComment.getLikes!.contains(user.objectId)){
        updatedComment.removeLike = user.objectId!;
        updatedComment.setDislike = user.objectId!;
        updatedComment.save();
      } else if(updatedComment.getDislikes!.contains(user.objectId)){
        updatedComment.removeDislike = user.objectId!;
        updatedComment.save();
      } else {
        updatedComment.setDislike = user.objectId!;
        updatedComment.save();
      }

      onCommentUpdated!() as Function();
    }
  }

}