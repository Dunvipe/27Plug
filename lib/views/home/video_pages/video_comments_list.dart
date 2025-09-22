// ignore_for_file: must_be_immutable, use_build_context_synchronously

import 'package:challenge/views/home/video_pages/video_comment_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import '../../../models/UserModel.dart';
import '../../../models/VideoCommentModel.dart';
import '../../../models/VideoModel.dart';
import '../../../utilities/helper_classes/actions_helper.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../utilities/main_utilities/colors.dart';
import '../../../widgets/components_widgets/custom_text.dart';
import '../../../widgets/custom_widgets/container_with_corner.dart';
import '../../../widgets/custom_widgets/text_with_tap.dart';

class VideoCommentsList extends StatefulWidget {
  final UserModel? currentUser;
  VideoModel? video;
  Function()? onDismiss;

  VideoCommentsList({
    Key? key,
    this.currentUser,
    this.video,
    this.onDismiss,
  }) : super(key: key);

  @override
  State<VideoCommentsList> createState() => _VideoCommentsListState();
}

class _VideoCommentsListState extends State<VideoCommentsList> {
  get size => MediaQuery.of(context).size;

  List<dynamic> allCommentsList = [];
  List<dynamic> notRepliesList = [];
  List<dynamic> allRepliesList = [];
  List<dynamic> pinnedCommentsList = [];

  bool noResult = false;
  bool error = false;

  LiveQuery liveQuery = LiveQuery();
  Subscription? subscription;

  TextEditingController textEditingController = TextEditingController();
  late FocusNode? chatTextFieldFocusNode;

  _isUserLoggedIn() {
    return widget.currentUser != null;
  }

  _getPinnedComments() async {
    QueryBuilder<VideoCommentModel> query =
        QueryBuilder<VideoCommentModel>(VideoCommentModel())
          ..whereEqualTo(VideoCommentModel.keyVideoId, widget.video!.objectId)
          ..whereEqualTo(VideoCommentModel.keyIsReply, false)
          ..whereEqualTo(VideoCommentModel.keyPinned, true);

    ParseResponse response = await query.query();

    if (response.success && response.results != null) {
      setState(() {
        pinnedCommentsList = response.results as List<dynamic>;
      });
    }
  }

  _getAllComments() async {
    QueryBuilder<VideoCommentModel> query =
        QueryBuilder<VideoCommentModel>(VideoCommentModel())
          ..whereEqualTo(VideoCommentModel.keyVideoId, widget.video!.objectId)
          ..whereNotEqualTo(VideoCommentModel.keyIsReply, true);
    // ..whereNotEqualTo(VideoCommentModel.keyPinned, true);

    query.includeObject([
      VideoCommentModel.keyAuthor,
      VideoCommentModel.keyVideo,
    ]);

    query.orderByAscending(VideoCommentModel.keyPinned);
    query.orderByDescending(VideoCommentModel.keyCreatedAt);

    ParseResponse apiResponse = await query.query();

    if (apiResponse.success) {
      if (apiResponse.results != null) {
        setState(() {
          allCommentsList = apiResponse.results as List<dynamic>;
        });
      } else {
        setState(() {
          allCommentsList = [];
          noResult = true;
        });
      }
    } else {
      setState(() {
        error = true;
      });
    }
  }

  @override
  void initState() {
    chatTextFieldFocusNode = FocusNode();
    _getAllComments();
    // _getPinnedComments();

    setupVideoCommentLiveQuery();

    super.initState();
  }

  @override
  void dispose() {
    if (subscription != null) {
      liveQuery.client.unSubscribe(subscription!);
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kTransparentColor,
      resizeToAvoidBottomInset: false,
      body: ContainerCorner(
        onTap: () => MainHelper.removeFocusOnTextField(context),
        borderWidth: 0,
        width: size.width,
        radiusTopRight: 25,
        radiusTopLeft: 25,
        child: Padding(
          padding: const EdgeInsets.all(5.0),
          child: Column(children: [
            ContainerCorner(
              marginTop: 8.0,
              marginRight: 15.0,
              marginLeft: 15.0,
              marginBottom: 5.0,
              height: 30,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: TextWithTap(
                      "comments_".tr(),
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: kContentColorDarkTheme,
                    ),
                  ),
                  GestureDetector(
                      onTap: () {
                        if (widget.onDismiss != null) {
                          widget.onDismiss!() as Function()?;
                        }

                        MainHelper.goBackToPreviousPage(context);
                      },
                      child: const Icon(
                        Icons.close,
                        color: kContentColorDarkTheme,
                        size: 25,
                      ))
                ],
              ),
            ),
            ContainerCorner(
              color: Colors.grey.withOpacity(0.4),
              width: double.infinity,
              height: 1,
              // marginBottom: 3.0,
            ),
            Expanded(
              child: loadComments(),
            ),
            Visibility(
              visible: _isUserLoggedIn(),
              child: Center(
                child: chatInputField(),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget loadComments() {
    if (allCommentsList.isNotEmpty) {
      return ListView.builder(
        reverse: false,
        shrinkWrap: true,
        itemCount: allCommentsList.length,
        itemBuilder: (BuildContext context, int index) {
          VideoCommentModel videoComment = allCommentsList[index];

          return VideoCommentWidget(
            comment: videoComment,
            currentUser: widget.currentUser,
            video: widget.video!,
          );
        },
      );
    } else if (error) {
      return noContent('video.no_comments'.tr());
    } else if (noResult) {
      return noContent('video.no_comments'.tr());
    } else {
      return Center(
        child: MainHelper.appLoading(),
      );
    }
  }

  Widget noContent(String text) {
    return ContainerCorner(
      width: size.width,
      child: Center(
        child: TextWithTap(
          text,
          fontSize: size.height * 0.017,
          textAlign: TextAlign.center,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget chatInputField() {
    return ContainerCorner(
      child: Padding(
        padding: EdgeInsets.only(
            bottom: MainHelper.isIOSPlatform()
                ? MediaQuery.of(context).padding.bottom
                : 6.0,
            top: 6.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: ContainerCorner(
                color: kContentColorLightTheme,
                borderColor: kContentColorDarkTheme,
                borderRadius: 40,
                marginLeft: 8,
                marginRight: 10,
                marginTop: 5,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20 * 0.75,
                  ),
                  child: TextField(
                    keyboardType: TextInputType.multiline,
                    style: GoogleFonts.azeretMono(
                      color: kContentColorDarkTheme,
                      fontSize: 13,
                    ),
                    focusNode: chatTextFieldFocusNode,
                    minLines: 1,
                    maxLines: 2,
                    controller: textEditingController,
                    decoration: InputDecoration(
                      hintText: "comment_post.leave_comment".tr(),
                      hintStyle: GoogleFonts.azeretMono(
                          color: kContentColorDarkTheme, fontSize: 13),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
            ),
            Visibility(
              visible: true,
              child: ContainerCorner(
                marginRight: 10,
                marginTop: 3.5,
                color: kPrimaryColor,
                borderRadius: 50,
                height: 40,
                width: 40,
                onTap: () {
                  if (textEditingController.text.isNotEmpty) {
                    MainHelper.removeFocusOnTextField(context);

                    sendComment(textEditingController.text, widget.currentUser!,
                        widget.video!);
                    setState(() {
                      textEditingController.text = "";
                    });
                  }
                },
                child: ContainerCorner(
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
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget commentAvatar(String title, String message,
      {UserModel? user, VideoCommentModel? comment, bool? isNotReplay}) {
    return ContainerCorner(
      marginBottom: 5,
      marginTop: 5,
      child: Row(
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
              user!,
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
                    child: RichText(
                        text: TextSpan(children: [
                      TextSpan(
                        text: title,
                        style: const TextStyle(
                          color: kContentColorDarkTheme,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ])),
                  ),
                  RichText(
                    text: TextSpan(children: [
                      TextSpan(
                        text: message,
                        style: const TextStyle(
                          color: kContentColorDarkTheme,
                          fontSize: 13,
                        ),
                      ),
                    ]),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextWithTap(
                        MainHelper.getCommentTime(comment!.createdAt!),
                        color: kContentColorDarkTheme,
                        fontSize: 10,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: commentLikeImage(
                          comment: comment,
                          isLiked: comment.getLikes!
                              .contains(widget.currentUser!.objectId),
                        ),
                      ),
                      Visibility(
                        visible: isNotReplay == true,
                        child: TextWithTap(
                          "comment_post.reply_".tr(),
                          color: kContentColorDarkTheme,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ],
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
      } else {
        updatedComment.setLikes = user.objectId!;
        updatedComment.save();
      }
    }

    _getAllComments();
  }

  sendComment(String text, UserModel author, VideoModel video) async {
    VideoCommentModel videoCommentModel = VideoCommentModel();

    videoCommentModel.setAuthor = author;
    videoCommentModel.setAuthorId = author.objectId!;
    videoCommentModel.setVideo = video;
    videoCommentModel.setVideoId = video.objectId!;
    videoCommentModel.setText = text;

    await videoCommentModel.save().then((value) async {
      widget.video!.setComments = value.results?.first.objectId;
      await widget.video!.save();

      _getAllComments();
    });
  }

  // ========================= Live Query =========================
  setupVideoCommentLiveQuery() async {
    QueryBuilder<VideoModel> query = QueryBuilder<VideoModel>(VideoModel());
    query.whereEqualTo(VideoModel.keyObjectId, widget.video!.objectId);

    query.includeObject([
      VideoModel.keyAuthor,
    ]);

    query.orderByAscending(VideoModel.keyCreatedAt);

    subscription = await liveQuery.client.subscribe(query);

    subscription!.on(LiveQueryEvent.update, (VideoModel value) {
      _getAllComments();
    });

    subscription!.on(LiveQueryEvent.create, (VideoModel value) {});
  }
}
