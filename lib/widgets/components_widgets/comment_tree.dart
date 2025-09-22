import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';

import '../../models/UserModel.dart';
import '../../models/VideoCommentModel.dart';
import '../../utilities/helper_classes/actions_helper.dart';
import '../../utilities/helper_classes/main_helper.dart';
import '../../utilities/main_utilities/colors.dart';
import '../custom_widgets/container_with_corner.dart';
import '../custom_widgets/text_with_tap.dart';
import 'custom_text.dart';

class CommentTree extends StatefulWidget {

  final VideoCommentModel? comment;
  final UserModel? currentUser;
  final Function()? onCommentReplied;
  final String? title;
  final String? message;
  final UserModel? commentAuthor;

  const CommentTree({
    super.key,
    this.currentUser,
    this.onCommentReplied,
    this.comment,
    this.message,
    this.title,
    this.commentAuthor,
  });

  @override
  State<CommentTree> createState() => _CommentTreeState();
}

class _CommentTreeState extends State<CommentTree> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        commentAvatar(widget.title!, widget.message!,
            user: widget.commentAuthor!,
            comment: widget.comment,isNotReplay: true),
        Padding(
          padding: const EdgeInsets.only(left:50),
          child: Column(
            children: List.generate(2, (index) => commentAvatar(
              widget.title!, widget.message!,
              user: widget.commentAuthor!,
              comment: widget.comment,),
            ),
          ),
        )
      ],
    );
  }

  Widget commentAvatar(String title, String message, {
    UserModel? user, VideoCommentModel? comment,
    bool? isNotReplay}) {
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
            child: ActionsHelper.avatarWidget(user!, height: 45, width: 45,),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right:17.0),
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
                        style: const TextStyle(color:
                        kContentColorDarkTheme,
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
                          isLiked: comment.getLikes!.contains(
                              widget.currentUser!.objectId),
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
  }){
    return GestureDetector(
      onTap: (){},
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            isLiked
                ? "assets/images/ic_like_comment_filled.png"
                : "assets/images/ic_like_comment.png",
            color: isLiked
                ? kPrimaryColor
                : kContentColorDarkTheme,
            width: 13,
            height: 13,
          ),
          Visibility(
            visible: comment.getLikes!.isNotEmpty,
            child: CustomText(
              "${comment.getLikes!.length}",
              color:MainHelper.getColorStandard().withOpacity(0.5),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

}
