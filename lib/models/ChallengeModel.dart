// ignore_for_file: file_names
import 'package:challenge/models/LiveStreamingModel.dart';
import 'package:challenge/models/UserModel.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:challenge/models/VideoModel.dart';

import 'PlugChallengeModel.dart';

class ChallengeModel extends ParseObject implements ParseCloneable {

  static const String keyTableName = "Challenge";

  ChallengeModel() : super(keyTableName);
  ChallengeModel.clone() : this();

  @override
  ChallengeModel clone(Map<String, dynamic> map) => ChallengeModel.clone()..fromJson(map);

  // Challenge Modes
  static const mode1VS1 = "_1V1";
  static const modeLIVESTREAMING = "LIV";
  static const modeAUDIOROOM = "ADR";

  // Challenge Rewards
  static const rewardCHALLENGECOIN = "CLC";
  static const rewardGOLDENCOIN = "GLC";
  static const rewardSKIN = "SKN";
  static const rewardBOOSTER = "BST";
  static const rewardACCESSORIES = "ACR";
  static const rewardCRYPTO = "CRT";

  // challenge Category
  static const categoryDance = "DNC";
  static const categoryART = "ART";
  static const categoryJOKES = "JKS";
  static const categorySPORT = "SPT";
  static const categoryLOGIC = "LGC";
  static const categoryFUN = "FUN";
  static const categoryCOOK = "COK";
  static const categorySING = "SNG";
  static const categoryINVENTIVE = "INV";
  static const categoryFAMILY = "FAM";
  static const categorySNERVATING = "SNR";
  static const categoryPENANCE = "PEN";

  static const approvedChallenge = "approved";
  static const notApprovedChallenge = "notApproved";
  static const inReviewChallenge = "inReview";

  static String keyCreatedAt = "createdAt";
  static String keyObjectId = "objectId";

  static String keyAuthor = "author";
  static String keyAuthorId = "authorId";

  static String keyChallenger = "challenger";
  static String keyChallengerId = "challengerId";

  static String keyAuthorVideo = "authorVideo";
  static String keyAuthorVideoId = "authorVideoId";

  static String keyChallengerVideo = "challengerVideo";
  static String keyChallengerVideoId = "challengerVideoId";

  static String keyLiveStreaming = "liveStreaming";
  static String keyLiveStreamingId = "liveStreamingId";

  static String keyCategory = "category";
  static String keyCategoryId = "categoryId";

  static String keyMode = "Mode";
  static String keyReward = "Reward";
  static String keyRound = "Rounds";
  static String keyPoint = "Point";

  static String keyExpiration = "expiration_date";
  static String keyDuration = "duration";

  static String keyRePropose = "re_proposes";
  static String keyWinner = "winner";
  static String keyWinnerId = "winnerId";
  static String keyHasWinner = "hasWinner";

  static String keySelection = "selections";
  static String keyAuthorSelection = "authorSelection";
  static String keyChallengerSelection = "challengerSelection";

  static String keyInviteAccepted = "accepted";

  // New challenge properties

  static String keyNewChallengeType = "newChallengeType";
  static String keyHashtag = "hashtag";
  static String keyTitle = "title";
  static String keyDescription = "description";
  static String keyCategories = "categories";
  static String keyRewardEnabled = "hasReward";
  static String keyDeadlineEnabled = "hasDeadline";
  static String keyDeadline = "deadline";

  static String keyIsPlugChallenge = "isPlugChallenge";
  static String keyPlugChallenge = "PlugChallenge";
  static String keyPlugChallengeId = "PlugChallengeId";
  static String keyActivePlugChallenge = "ActivePlugChallenge";

  static String keyChallengeVideo = "challengeVideo";
  static String keyChallengeVideoId = "challengeVideoId";

  static String keyIsReply = "isReply";
  static String keyReplies = "replies";
  static String keyParticipants = "participants";
  static String keyOriginalChallengeId = "OriginalChallengeId";

  static String keyStatus = "status";
  static const notApprovedStatusMessage = "declinedMessage";
  static const notApprovedStatusMessageSent = "declinedMessageSent";
  static String keyPlugChallengeCode = "plugChallengeCode";

  bool? get getInvitation => get<bool>(keyInviteAccepted);
  set setInvitation(bool accepted) => set<bool>(keyInviteAccepted, accepted);

  UserModel? get getAuthor => get<UserModel>(keyAuthor);
  set setAuthor(UserModel author) => set<UserModel>(keyAuthor, author);

  UserModel? get getChallenger => get<UserModel>(keyChallenger);
  set setChallenger(UserModel challenger) => set<UserModel>(keyChallenger, challenger);

  String? get getAuthorId => get<String>(keyAuthorId);
  set setAuthorId(String authorId) => set<String>(keyAuthorId, authorId);

  String? get getChallengerId => get<String>(keyChallengerId);
  set setChallengerId(String challengerId) => set<String>(keyChallengerId, challengerId);

  String? get getMode => get<String>(keyMode);
  set setMode(String challengeMode) => set<String>(keyMode, challengeMode);

  String? get getReward => get<String>(keyReward);
  set setReward(String challengeReward) => set<String>(keyReward, challengeReward);

  int? get getRound => get<int>(keyRound);
  set setRound(int challengeRound) => set<int>(keyRound, challengeRound);

  int? get getPoint => get<int>(keyPoint);
  set setPoint(int point) => set<int>(keyPoint, point);

  String? get getCategory => get<String>(keyCategory);
  set setCategory(String category) => set<String>(keyCategory, category);

  String? get getCategoryId => get<String>(keyCategoryId);
  set setCategoryId(String challengeCategory) => set<String>(keyCategoryId, challengeCategory);

  int? get getDuration => get<int>(keyDuration);
  set setDuration(int duration) => set<int>(keyDuration, duration);

  List<dynamic>? get getRePropose{

    List<dynamic> rePropose = [];

    List<dynamic>? reProposeList = get<List<dynamic>>(keyRePropose);
    if(reProposeList != null && reProposeList.isNotEmpty){
      return reProposeList;
    } else {
      return rePropose;
    }
  }
  set setRePropose(String reProposeAuthorId) => setAddUnique(keyRePropose, reProposeAuthorId);
  set removeRePropose(String reProposeAuthorId) => setRemove(keyRePropose, reProposeAuthorId);

  UserModel? get getWinner => get<UserModel>(keyWinner);
  set setWinner(UserModel winner) => set<UserModel>(keyWinner, winner);

  String? get getWinnerId => get<String>(keyWinnerId);
  set setWinnerId(String winnerId) => set<String>(keyWinnerId, winnerId);

  bool? get getHasWinner => get<bool>(keyHasWinner);
  set setHasWinner(bool hasWinner) => set<bool>(keyHasWinner, hasWinner);

  VideoModel? get getAuthorVideo => get<VideoModel>(keyAuthorVideo);
  set setAuthorVideo(VideoModel video) => set<VideoModel>(keyAuthorVideo, video);

  String? get getAuthorVideoId => get<String>(keyAuthorVideoId);
  set setAuthorVideoId(String authorVideoId) => set<String>(keyAuthorVideoId, authorVideoId);

  VideoModel? get getChallengerVideo => get<VideoModel>(keyChallengerVideo);
  set setChallengerVideo(VideoModel video) => set<VideoModel>(keyChallengerVideo, video);

  String? get getChallengerVideoId => get<String>(keyChallengerVideoId);
  set setChallengerVideoId(String challengerVideoId) => set<String>(keyChallengerVideoId, challengerVideoId);

  LiveStreamingModel? get getLiveStreaming => get<LiveStreamingModel>(keyLiveStreaming);
  set setLiveStreaming (LiveStreamingModel liveStreaming) => set<LiveStreamingModel>(keyLiveStreaming, liveStreaming);

  String? get getLiveStreamingId => get<String>(keyLiveStreamingId);
  set setLiveStreamingId(String liveStreamingId) => set<String>(keyLiveStreamingId, liveStreamingId);

  DateTime? get getExpireDate => get<DateTime>(keyExpiration);
  set setExpireDate(DateTime expireDate) => set<DateTime>(keyExpiration, expireDate);

  List<dynamic> get getSelection{

    List<dynamic> selections = [];

    List? selectionList = get<List<dynamic>>(keySelection);
    if(selectionList != null && selectionList.isNotEmpty){
      return selectionList;
    } else {
      return selections;
    }
  }
  set setSelection(String userId) => setAddUnique(keySelection, userId);
  set removeSelection(String userId) => setRemove(keySelection, userId);

  int? get getAuthorSelection => get<int>(keyAuthorSelection);
  set setAuthorSelection(int selection) => set<int>(keyAuthorSelection, selection);

  int? get getChallengeSelection => get<int>(keyChallengerSelection);
  set setChallengeSelection(int selection) => set<int>(keyChallengerSelection, selection);

  // ========================== New challenge properties =======================

  String? get getHashtag => get<String>(keyHashtag);
  set setHashtag(String hashtag) => set<String>(keyHashtag, hashtag);

  String? get getTitle => get<String>(keyTitle);
  set setTitle(String title) => set<String>(keyTitle, title);

  String? get getDescription => get<String>(keyDescription);
  set setDescription(String description) => set<String>(keyDescription, description);

  String? get getCategories => get<String>(keyCategories);
  set setCategories(String category) => set<String>(keyCategories, category);

  bool? get isRewardEnabled => get<bool>(keyRewardEnabled);
  set setRewardEnabled(bool status) => set<bool>(keyRewardEnabled, status);

  bool? get isNewChallengeType => get<bool>(keyNewChallengeType);
  set setNewChallengeType(bool status) => set<bool>(keyNewChallengeType, status);

  bool? get isDeadlineEnabled => get<bool>(keyDeadlineEnabled);
  set setDeadlineEnabled(bool status) => set<bool>(keyDeadlineEnabled, status);

  DateTime? get getDeadline => get<DateTime>(keyDeadline);
  set setDeadline(DateTime date) => set<DateTime>(keyDeadline, date);

  bool? get isPlugChallenge => get<bool>(keyIsPlugChallenge);
  set setIsPlugChallenge(bool status) => set<bool>(keyIsPlugChallenge, status);

  PlugChallengeModel? get getPlugChallenge => get<PlugChallengeModel>(keyPlugChallenge);
  set setPlugChallenge(PlugChallengeModel plug) => set<PlugChallengeModel>(keyPlugChallenge, plug);

  String? get getPlugChallengeId => get<String>(keyPlugChallengeId);
  set setPlugChallengeId(String plugChallengeId) => set<String>(keyPlugChallengeId, plugChallengeId);

  bool? get isActivePlugChallenge => get<bool>(keyActivePlugChallenge);
  set setIsActivePlugChallenge(bool status) => set<bool>(keyActivePlugChallenge, status);

  VideoModel? get getChallengeVideo => get<VideoModel>(keyChallengeVideo);
  set setChallengeVideo(VideoModel video) => set<VideoModel>(keyChallengeVideo, video);

  String? get getChallengeVideoId => get<String>(keyChallengeVideoId);
  set setChallengeVideoId(String challengeVideoId) => set<String>(keyChallengeVideoId, challengeVideoId);

  bool? get isReply => get<bool>(keyIsReply);
  set setIsReply(bool status) => set<bool>(keyIsReply, status);

  List<dynamic> get getParticipants{

    List<dynamic> participants = [];

    List? participantsList = get<List<dynamic>>(keyParticipants);
    if(participantsList != null && participantsList.isNotEmpty){
      return participantsList;
    } else {
      return participants;
    }
  }
  set setParticipants(String userId) => setAddUnique(keyParticipants, userId);
  set removeParticipants(String userId) => setRemove(keyParticipants, userId);

  String? get getOriginalChallengeId => get<String>(keyOriginalChallengeId);
  set setOriginalChallengeId(String id) => set<String>(keyOriginalChallengeId, id);

  int? get getReplies => get<int>(keyReplies);
  set setReplies(int replies) => set<int>(keyReplies, replies);

  String? get getStatus => get<String>(keyStatus);
  set setStatus(String status) => set<String>(keyStatus, status);

  String? get getPlugChallengeCode => get<String>(keyPlugChallengeCode);
  set setPlugChallengeCode(String code) =>
      set<String>(keyPlugChallengeCode, code);

  String? get getNotApprovedStatusMessage =>
        get<String>(notApprovedStatusMessage);
  set setNotApprovedStatusMessage(String message) =>
        set<String>(notApprovedStatusMessage, message);

  bool? get isNotApprovedStatusMessageSent =>
        get<bool>(notApprovedStatusMessageSent);
  set setIsNotApprovedStatusMessageSent(bool status) =>
        set<bool>(notApprovedStatusMessageSent, status);

}