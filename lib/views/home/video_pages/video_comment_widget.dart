import 'package:challenge/models/VideoModel.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import '../../../models/UserModel.dart';
import '../../../models/VideoCommentModel.dart';
import '../../../utilities/helper_classes/actions_helper.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../utilities/main_utilities/colors.dart';
import '../../../widgets/components_widgets/custom_text.dart';
import '../../../widgets/custom_widgets/container_with_corner.dart';
import '../../../widgets/custom_widgets/text_with_tap.dart';

class VideoCommentWidget extends StatefulWidget {
  final VideoCommentModel comment;
  final UserModel? currentUser;
  final VideoModel video;

  const VideoCommentWidget({
    Key? key,
    required this.comment,
    required this.video,
    this.currentUser,
  }) : super(key: key);

  @override
  State<VideoCommentWidget> createState() => _VideoCommentWidgetState();
}

class _VideoCommentWidgetState extends State<VideoCommentWidget> {
  final TextEditingController replyTextController = TextEditingController();

  bool isExpanded = false;
  bool hasReply = false;

  bool isReplyInputVisible = false;
  bool areRepliesVisible = false;
  bool repliesQueried = false;

  List<dynamic> allReplies = [];
  bool isLiked = false;
  int likeCount = 0;

  setLikeCount() {
    setState(() {
      likeCount = widget.comment.getLikes!.length;
      isLiked = widget.comment.getLikes!.contains(widget.currentUser?.objectId);
    });
  }

  void _getCommetReplies() async {
    QueryBuilder<VideoCommentModel> query =
        QueryBuilder<VideoCommentModel>(VideoCommentModel())
          ..whereEqualTo(VideoCommentModel.keyVideoId, widget.video.objectId)
          ..whereEqualTo(
              VideoCommentModel.keyFirstCommentId, widget.comment.objectId);

    query.includeObject([
      VideoCommentModel.keyAuthor,
      VideoCommentModel.keyVideo,
    ]);

    ParseResponse response = await query.query();

    if (response.success && response.results != null) {
      setState(() {
        allReplies = response.results as List<dynamic>;
        repliesQueried = true;
      });
    }
  }

  void toggleExpand() {
    setState(() {
      isExpanded = !isExpanded;
    });
  }

  String _nameOrYou() {
    if (widget.currentUser != null &&
        widget.comment.getAuthorId == widget.currentUser!.objectId) {
      return "live_streaming.you_".tr();
    } else {
      return widget.comment.getAuthor!.getFullName!;
    }
  }

  Future<void> _likeComment() async {
    if (widget.currentUser == null) return;

    QueryBuilder<VideoCommentModel> query = QueryBuilder<VideoCommentModel>(
        VideoCommentModel())
      ..whereEqualTo(VideoCommentModel.keyObjectId, widget.comment.objectId);

    ParseResponse response = await query.query();

    if (response.success && response.results != null) {
      VideoCommentModel updatedComment = response.results?.first;

      if (updatedComment.getLikes!.contains(widget.currentUser!.objectId)) {
        updatedComment.removeLike = widget.currentUser!.objectId!;
      } else {
        updatedComment.setLikes = widget.currentUser!.objectId!;
      }
      await updatedComment.save();
      setState(() {});
    }
  }

  void onReplyButtonTap() {
    setState(() {
      isReplyInputVisible = !isReplyInputVisible;
    });
  }

  void toggleRepliesVisibility() {
    if (!repliesQueried) {
      _getCommetReplies();
    }

    setState(() {
      areRepliesVisible = !areRepliesVisible;
    });
  }

  void resetReplyInput() {
    setState(() {
      isReplyInputVisible = false;
      replyTextController.clear();
    });
  }

  void updateRepliesList() {}

  @override
  void initState() {
    setLikeCount();
    _getCommetReplies();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ContainerCorner(
      marginBottom: 5,
      marginTop: 5,
      child: selectCommentBasedOnType(widget.comment),
    );
  }

  Widget selectCommentBasedOnType(VideoCommentModel comment) {
    String type = comment.getType ?? VideoCommentModel.commentTypeText;

    if (type == VideoCommentModel.commentTypeText) {
      return commentTypeText(comment);
    } else if (type == VideoCommentModel.commentTypeImage) {
      return const SizedBox();
    } else if (type == VideoCommentModel.commentTypePull) {
      return const SizedBox();
    } else {
      return const SizedBox();
    }
  }

  Widget commentTypeText(VideoCommentModel comment) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ContainerCorner(
              width: 45,
              height: 45,
              color: kTransparentColor,
              borderRadius: 50,
              marginRight: 10,
              marginLeft: 10,
              marginTop: 5,
              child: ActionsHelper.avatarWidget(
                comment.getAuthor!,
                height: 45,
                width: 45,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 17.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 10.0),
                      child: Text(
                        _nameOrYou(),
                        style: const TextStyle(
                          color: kContentColorDarkTheme,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextWithTap(
                      comment.getText!,
                      color: kContentColorDarkTheme.withOpacity(0.9),
                      fontSize: 13,
                    ),
                    likeAndReplyWidget(),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (isReplyInputVisible) replyInputWidget(),
        if (areRepliesVisible && repliesQueried) allRepliesWidget(),
        if (areRepliesVisible && !repliesQueried) repliesSkeleton(),
      ],
    );
  }

  Widget replyTypeText(VideoCommentModel comment) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ContainerCorner(
          color: kTransparentColor,
          borderRadius: 50,
          marginRight: 10,
          marginTop: 5,
          child: ActionsHelper.avatarWidget(
            comment.getAuthor!,
            height: 45,
            width: 45,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 10.0),
                    child: Text(
                      _nameOrYou(),
                      style: const TextStyle(
                        color: kContentColorDarkTheme,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              TextWithTap(
                comment.getText!,
                color: kContentColorDarkTheme.withOpacity(0.9),
                fontSize: 13,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    TextWithTap(
                      MainHelper.getCommentTime(widget.comment.createdAt!),
                      color: kContentColorDarkTheme.withOpacity(0.8),
                      fontSize: 10,
                    ),
                    /*Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: _likeButton(),
                    ),*/
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget likeAndReplyWidget() {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                TextWithTap(
                  MainHelper.getCommentTime(widget.comment.createdAt!),
                  color: kContentColorDarkTheme.withOpacity(0.8),
                  fontSize: 10,
                ),
                /*Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: _likeButton(),
                ),*/
                TextWithTap(
                  isReplyInputVisible
                      ? "cancel".tr()
                      : "comment.reply_to_comment".tr(),
                  color: kContentColorDarkTheme,
                  fontSize: 12,
                  marginLeft: 10,
                  onTap: () => onReplyButtonTap(),
                ),
              ],
            ),
          ),
          Visibility(
            visible: allReplies.isNotEmpty,
            child: TextWithTap(
              areRepliesVisible
                  ? "comment.hide_replies".tr()
                  : "comment.view_replies".tr(),
              color: kContentColorDarkTheme,
              fontSize: 12,
              onTap: () => toggleRepliesVisibility(),
            ),
          ),
        ],
      ),
    );
  }

  Widget replyInputWidget() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(60, 0, 17, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: replyTextController,
              style: TextStyle(
                fontSize: 13,
                color: kContentColorDarkTheme.withOpacity(0.9),
              ),
              decoration: InputDecoration(
                hintStyle: TextStyle(
                  color: kContentColorDarkTheme.withOpacity(0.5),
                  fontSize: 13,
                ),
                hintText: "comment.reply_to_comment_hint".tr(),
                border: const UnderlineInputBorder(
                  borderSide: BorderSide(color: kContentColorDarkTheme),
                ),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: kContentColorDarkTheme),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: kContentColorDarkTheme),
                ),
              ),
              onChanged: (value) {},
            ),
          ),
          ContainerCorner(
            color: kTransparentColor,
            marginAll: 5,
            height: 30,
            width: 30,
            child: SvgPicture.asset(
              "assets/svg/ic_send_message.svg",
              color: Colors.white,
              height: 10,
              width: 30,
            ),
            onTap: () => _replyToComment(
              text: replyTextController.text,
              author: widget.currentUser!,
              video: widget.video,
              type: VideoCommentModel.commentTypeText,
              firstCommentId: widget.comment.objectId!,
              isReply: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget allRepliesWidget() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(60, 0, 17, 0),
      child: Column(
        children: List.generate(
          allReplies.length,
          (index) {
            VideoCommentModel comment = allReplies[index];
            return replyTypeText(comment);
          },
        ),
      ),
    );
  }

  Widget repliesSkeleton() {
    return Padding(
      padding: const EdgeInsets.only(left: 40.0, right: 17),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: List.generate(
          2,
          (index) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar skeleton
                FadeShimmer.round(
                  size: 45,
                  fadeTheme: FadeTheme.dark,
                  highlightColor: kContentColorDarkTheme.withOpacity(0.25),
                  baseColor: kContentColorDarkTheme.withOpacity(0.15),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Username skeleton
                      FadeShimmer(
                        height: 12,
                        width: 100,
                        radius: 4,
                        fadeTheme: FadeTheme.dark,
                        highlightColor:
                            kContentColorDarkTheme.withOpacity(0.25),
                        baseColor: kContentColorDarkTheme.withOpacity(0.15),
                      ),
                      const SizedBox(height: 8),
                      // Comment text skeleton
                      FadeShimmer(
                        height: 10,
                        width: double.infinity,
                        radius: 4,
                        fadeTheme: FadeTheme.dark,
                        highlightColor:
                            kContentColorDarkTheme.withOpacity(0.25),
                        baseColor: kContentColorDarkTheme.withOpacity(0.15),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget commentLikeImage({
    required VideoCommentModel comment,
    required bool isLiked,
  }) {
    return GestureDetector(
      onTap: () => likeComment(comment: comment, user: widget.currentUser!),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            isLiked
                ? "assets/images/ic_like_comment_filled.png"
                : "assets/images/ic_like_comment.png",
            color: isLiked ? kPrimaryColor : kContentColorDarkTheme,
            width: 13,
            height: 13,
          ),
          Visibility(
            visible: comment.getLikes!.isNotEmpty,
            child: CustomText(
              "${comment.getLikes!.length}",
              color: MainHelper.getColorStandard().withOpacity(0.5),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  likeComment({
    required VideoCommentModel comment,
    required UserModel user,
  }) async {
    QueryBuilder<VideoCommentModel> query =
        QueryBuilder<VideoCommentModel>(VideoCommentModel())
          ..whereEqualTo(VideoCommentModel.keyObjectId, comment.objectId);

    ParseResponse response = await query.query();

    if (response.success && response.results != null) {
      VideoCommentModel updatedComment = response.results?.first;

      if (updatedComment.getLikes!.contains(user.objectId)) {
        updatedComment.removeLike = user.objectId!;
        updatedComment.save();

        setState(() {
          --likeCount;
        });
      } else {
        updatedComment.setLikes = user.objectId!;
        updatedComment.save();

        setState(() {
          ++likeCount;
        });
      }
    }

    setState(() {
      isLiked = !isLiked;
    });
  }

  _replyToComment({
    required String text,
    required UserModel author,
    required VideoModel video,
    required String type,
    required String firstCommentId,
    required bool isReply,
  }) async {
    VideoCommentModel videoCommentModel = VideoCommentModel();

    videoCommentModel.setAuthor = author;
    videoCommentModel.setAuthorId = author.objectId!;

    videoCommentModel.setVideo = video;
    videoCommentModel.setVideoId = video.objectId!;

    videoCommentModel.setText = text;
    videoCommentModel.setType = type;

    if (isReply) {
      videoCommentModel.setFirstCommentId = firstCommentId;
      videoCommentModel.setIsReply = true;
    }

    await videoCommentModel.save().then((value) async {
      widget.video.setComments = value.results?.first.objectId;
      await widget.video.save();

      setState(() {
        allReplies.add(videoCommentModel);
      });

      resetReplyInput();
    });
  }

  Widget _likeButton() {
    return GestureDetector(
      onTap: _likeComment,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            isLiked
                ? "assets/images/ic_like_comment_filled.png"
                : "assets/images/ic_like_comment.png",
            color: isLiked ? kPrimaryColor : kContentColorDarkTheme,
            width: 13,
            height: 13,
          ),
          if (likeCount > 0)
            CustomText(
              "$likeCount",
              color: MainHelper.getColorStandard().withOpacity(0.5),
              fontSize: 13,
              marginLeft: 5,
            ),
        ],
      ),
    );
  }
}
