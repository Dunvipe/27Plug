import 'package:easy_localization/easy_localization.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:challenge/models/UserModel.dart';

class NotificationsHelper {
  // static const String pushNotificationSendParam = "sendPush";
  static const String pushNotificationSendParam = "sendPushNotification";

  static const String pushNotificationInstallation = "installation";
  static const String pushNotificationSender = "senderId";
  static const String pushNotificationSenderName = "senderName";
  static const String pushNotificationReceiver = "receiverId";
  static const String pushNotificationTitle = "title";
  static const String pushNotificationAlert = "alert";
  static const String pushNotificationSenderAvatar = "avatar";
  static const String pushNotificationChat = "chat";
  static const String pushNotificationType = "type";
  static const String pushNotificationObjectId = "objectId";
  static const String pushNotificationViewGroup = "view";
  static const String pushNotificationFollowers = "followers";
  static const String pushNotificationMessage = "followers";

  static const String typeChat = "chat";
  static const String typeMissedCall = "missedCall";
  static const String typeLive = "live";
  static const String typeLiveInvite = "liveInvite";
  static const String typeLike = "postLiked";
  static const String typeComment = "postComment";
  static const String typeFollow = "followers";
  static const String typeGift = "postGift";

  // Activity Notifications
  static const String typeVideoLiked = "videoLike";
  static const String typeVideoCommented = "videoComment";
  static const String typeVideoShared = "videoShare";
  static const String typeVideoMention = "videoMention";

  // System Notifications
  static const String typeCommentMention = "commentMention";
  static const String typeFeatureOrUpdate = "featureOrUpdate";
  static const String typeSecurityAlert = "securityAlert";
  static const String typeAccountVerification = "accountVerification";
  static const String typePasswordUpdate = "passwordUpdate";

  // Content Notifications
  static const String typeFollowingVideoUpload = "followingVideoUpload";
  static const String typeContentRecommendation = "contentRecommendation";

  // Engagement Notifications
  static const String typeMessageReply = "messageReply";
  static const String typeCommentReply = "commentReply";
  static const String typeAudioRoomCreated = "audioRoom";
  static const String typeGroupAudioRoomCreated = "groupAudioRoom";
  static const String typeGroupAudioRoomUpdated = "audioRoomUpdate";
  static const String typeNewGroupMember = "newGroupMember";

  // Milestone Notifications
  static const String typeAppMilestone = "appMilestone";
  static const String typeUserMilestone = "userMilestone";

  // Reminders
  static const String typeUnfinishedAction = "unfinishedAction";
  static const String typeInactivity = "inactivity";

  // Promotional Notifications
  static const String typeNewFeature = "newFeatures";
  static const String typeOffer = "offer";
  static const String typeAskUser = "askUser";

  // Error or Status Notifications
  static const String typeSuccessfulUpload = "successfulUpload";
  static const String typeFailedUpload = "failedUpload";
  static const String typeVideoApproval = "videoApproval";
  static const String typeVideoRejection = "videoRejection";

  // Challenge notification
  static const String typeChallenge = "ChallengeInvite";
  static const String typeAvaliableChallenge = "avaliableChallenge";
  static const String typeDeclinedChallenge = "declinedChallenge";
  static const String typeNewParticipant = "newParticipant";
  static const String typeCreated = "challengeCreated";

  static void sendPush(UserModel fromUser, UserModel toUser, String type,
      {String? message,
      String? objectId,
      String? title,
      List<dynamic>? groupMembers}) async {
    ParseCloudFunction function = ParseCloudFunction(pushNotificationSendParam);

    Map<String, dynamic> params = <String, dynamic>{
      pushNotificationReceiver: toUser.objectId,
      pushNotificationSender: fromUser.objectId,
      pushNotificationSenderName: fromUser.getFullName,
      pushNotificationSenderAvatar:
          fromUser.getAvatar != null ? fromUser.getAvatar?.url : "",
      pushNotificationTitle:
          title ?? getTitle(type, name: fromUser.getFullName, title: title),
      pushNotificationAlert: getMessage(type,
          name: fromUser.getFullName, chat: message, message: message),
      pushNotificationViewGroup: type, // getViewGroup(type),
      pushNotificationChat: message ?? "",
      pushNotificationType: type,
      pushNotificationObjectId: objectId ?? "",
      pushNotificationFollowers:
          type == NotificationsHelper.typeGroupAudioRoomCreated
              ? groupMembers
              : fromUser.getFollowers,
    };

    if (type == typeLive && toUser.getLiveNotification!) {
      await function.execute(parameters: params);
    } else {
      await function.execute(parameters: params);
    }
  }

  static String getTitle(String type,
      {String? name, String? message, String? title}) {
    if (type == typeChat) {
      return "push_notifications.new_message".tr(namedArgs: {"name": name!});
    } else if (type == typeLive) {
      return "push_notifications.started_new_title"
          .tr(namedArgs: {"name": name!});
    } else if (type == typeLike) {
      return "push_notifications.new_like".tr();
    } else if (type == typeComment) {
      return "push_notifications.new_comment".tr();
    } else if (type == typeFollow) {
      return "push_notifications.new_follow_title".tr();
    } else if (type == typeLiveInvite) {
      return "push_notifications.invited_you_title".tr();
    } else if (type == typeMissedCall) {
      return "push_notifications.missed_call_title".tr();
    } else if (type == typeChallenge) {
      return "push_notifications.challenge_invite_title".tr();
    } else if (type == typeVideoCommented) {
      return "push_notifications.new_video_comment_title".tr();
    } else if (type == typeVideoLiked) {
      return "push_notifications.new_video_like_title".tr();
    } else if (type == typeVideoShared) {
      return "push_notifications.new_video_share_title".tr();
    } else if (type == typeVideoMention) {
      return "push_notifications.video_mention_title".tr();
    } else if (type == typeCommentMention) {
      return "push_notifications.comment_mention_title".tr();
    } else if (type == typeFeatureOrUpdate) {
      return "push_notifications.feature_update_title".tr();
    } else if (type == typeSecurityAlert) {
      return "push_notifications.feature_update_title".tr();
    } else if (type == typeAccountVerification) {
      return "push_notifications.account_verification_title".tr();
    } else if (type == typePasswordUpdate) {
      return "push_notifications.password_update_title".tr();
    } else if (type == typeFollowingVideoUpload) {
      return "push_notifications.following_upload_title".tr();
    } else if (type == typeSuccessfulUpload) {
      return "push_notifications.successful_upload_title".tr();
    } else if (type == typeContentRecommendation) {
      return "push_notifications.content_recommendation_title".tr();
    } else if (type == typeAvaliableChallenge) {
      return "push_notifications.avaliable_challenge_title".tr();
    } else if (type == typeMessageReply) {
      return "push_notifications.message_reply_title".tr();
    } else if (type == typeCommentReply) {
      return "push_notifications.comment_reply_title".tr();
    } else if (type == typeAudioRoomCreated) {
      return "push_notifications.audio_room_title".tr();
    } else if (type == typeGroupAudioRoomCreated) {
      return "push_notifications.group_audio_room_title"
          .tr(namedArgs: {"title": title!});
    } else if (type == typeGroupAudioRoomUpdated) {
      return "push_notifications.update_audio_room_title".tr();
    } else if (type == typeAppMilestone) {
      return "push_notifications.congratulations_title".tr();
    } else if (type == typeUserMilestone) {
      return "push_notifications.congratulations_title".tr();
    } else if (type == typeUnfinishedAction) {
      return title ?? "";
    } else if (type == typeInactivity) {
      return title ?? "";
    } else if (type == typeNewFeature) {
      return title ?? "";
    } else if (type == typeOffer) {
      return title ?? "";
    } else if (type == typeAskUser) {
      return title ?? "";
    } else if (type == typeFailedUpload) {
      return "push_notifications.failed_upload_title".tr();
    } else if (type == typeVideoApproval) {
      return "push_notifications.video_approved_title".tr();
    } else if (type == typeSuccessfulUpload) {
      return "push_notifications.video_rejected_title".tr();
    } else if (type == typeNewParticipant) {
      return "push_notifications.new_participant_title".tr();
    } else if (type == typeCreated) {
      return "push_notifications.new_challenge_title".tr();
    } else if (type == typeNewGroupMember) {
      return "push_notifications.new_group_title".tr();
    } else if (type == typeDeclinedChallenge) {
      return "push_notifications.project_declined_title".tr();
    }

    return "";
  }

  static String getMessage(String type,
      {String? name, String? chat, String? message}) {
    if (type == typeChat) {
      return chat!;
    } else if (type == typeLive) {
      return "push_notifications.started_live".tr(namedArgs: {"name": name!});
    } else if (type == typeLike) {
      return "push_notifications.liked_your_post"
          .tr(namedArgs: {"name": name!});
    } else if (type == typeComment) {
      return "push_notifications.commented_post".tr(namedArgs: {"name": name!});
    } else if (type == typeFollow) {
      return "push_notifications.started_follow_you"
          .tr(namedArgs: {"name": name!});
    } else if (type == typeLiveInvite) {
      return "push_notifications.invited_you".tr(namedArgs: {"name": name!});
    } else if (type == typeMissedCall) {
      return "push_notifications.missed_call".tr(namedArgs: {"name": name!});
    } else if (type == typeChallenge) {
      return "push_notifications.challenge_invite_message"
          .tr(namedArgs: {"name": name!});
    } else if (type == typeVideoCommented) {
      return "push_notifications.commented_video"
          .tr(namedArgs: {"name": name!});
    } else if (type == typeVideoLiked) {
      return "push_notifications.liked_your_video"
          .tr(namedArgs: {"name": name!});
    } else if (type == typeVideoShared) {
      return "push_notifications.shared_video".tr(namedArgs: {"name": name!});
    } else if (type == typeVideoMention) {
      return "push_notifications.video_mansion_message"
          .tr(namedArgs: {"name": name!});
    } else if (type == typeCommentMention) {
      return "push_notifications.comment_mansion_message"
          .tr(namedArgs: {"name": name!});
    } else if (type == typeFeatureOrUpdate) {
      return "push_notifications.feature_update_message".tr();
    } else if (type == typeSecurityAlert) {
      return "push_notifications.security_alert_message".tr();
    } else if (type == typeAccountVerification) {
      return "push_notifications.account_verification_message".tr();
    } else if (type == typePasswordUpdate) {
      return "push_notifications.password_update_message".tr();
    } else if (type == typeFollowingVideoUpload) {
      return "push_notifications.following_upload_message"
          .tr(namedArgs: {"name": name!});
    } else if (type == typeSuccessfulUpload) {
      return "push_notifications.successful_upload_message".tr();
    } else if (type == typeContentRecommendation) {
      return "push_notifications.content_recommendation_message".tr();
    } else if (type == typeAvaliableChallenge) {
      return "push_notifications.avaliable_challenge_message".tr();
    } else if (type == typeMessageReply) {
      return "push_notifications.message_reply_message"
          .tr(namedArgs: {"name": name!});
    } else if (type == typeCommentReply) {
      return "push_notifications.comment_reply_message"
          .tr(namedArgs: {"name": name!});
    } else if (type == typeAudioRoomCreated) {
      return "push_notifications.audio_room_message"
          .tr(namedArgs: {"name": name!});
    } else if (type == typeGroupAudioRoomCreated) {
      return "push_notifications.group_audio_room_message"
          .tr(namedArgs: {"name": name!});
    } else if (type == typeGroupAudioRoomUpdated) {
      return "push_notifications.update_audio_room_message".tr();
    } else if (type == typeAppMilestone) {
      return message ?? "";
    } else if (type == typeUserMilestone) {
      return message ?? "";
    } else if (type == typeUnfinishedAction) {
      return message ?? "";
    } else if (type == typeInactivity) {
      return message ?? "";
    } else if (type == typeFailedUpload) {
      return "push_notifications.failed_upload_message".tr();
    } else if (type == typeVideoApproval) {
      return "push_notifications.video_approved_message".tr();
    } else if (type == typeVideoRejection) {
      return "push_notifications.video_rejected_message".tr();
    } else if (type == typeNewParticipant) {
      return "push_notifications.new_participant_message".tr();
    } else if (type == typeCreated) {
      return "push_notifications.new_challenge_message".tr();
    } else if (type == typeNewGroupMember) {
      return "push_notifications.new_group_message".tr();
    } else if (type == typeDeclinedChallenge) {
      return "push_notifications.project_declined_title".tr();
    }

    return "";
  }

  static String getViewGroup(String type) {
    if (type == typeChat) {
      return type;
    } else if (type == typeLive) {
      return type;
    } else if (type == typeLike) {
      return type;
    } else if (type == typeComment) {
      return type;
    } else if (type == typeFollow) {
      return type;
    } else if (type == typeLiveInvite) {
      return type;
    } else if (type == typeMissedCall) {
      return type;
    } else if (type == typeChallenge) {
      return type;
    } else if (type == typeVideoLiked) {
      return type;
    } else if (type == typeVideoCommented) {
      return type;
    } else if (type == typeVideoShared) {
      return type;
    } else if (type == typeVideoMention) {
      return type;
    } else if (type == typeCommentMention) {
      return type;
    } else if (type == typeFeatureOrUpdate) {
      return type;
    } else if (type == typeSecurityAlert) {
      return type;
    } else if (type == typeAccountVerification) {
      return type;
    } else if (type == typePasswordUpdate) {
      return type;
    } else if (type == typeFollowingVideoUpload) {
      return type;
    } else if (type == typeSuccessfulUpload) {
      return type;
    } else if (type == typeContentRecommendation) {
      return type;
    } else if (type == typeAvaliableChallenge) {
      return type;
    } else if (type == typeMessageReply) {
      return type;
    } else if (type == typeCommentReply) {
      return type;
    } else if (type == typeAudioRoomCreated) {
      return type;
    } else if (type == typeGroupAudioRoomCreated) {
      return type;
    } else if (type == typeGroupAudioRoomUpdated) {
      return type;
    } else if (type == typeAppMilestone) {
      return type;
    } else if (type == typeUserMilestone) {
      return type;
    } else if (type == typeUnfinishedAction) {
      return type;
    } else if (type == typeInactivity) {
      return type;
    }

    return "";
  }
}
