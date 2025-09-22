// ignore_for_file: must_be_immutable, invalid_use_of_protected_member, use_build_context_synchronously

import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:camera/camera.dart';
import 'package:challenge/models/ReactMessageModel.dart';
import 'package:challenge/view_models/message_view_model.dart';
import 'package:challenge/views/home/message_pages/reactions_user_list.dart';
import 'package:challenge/widgets/custom_widgets/audio_message_widget.dart';
import 'package:challenge/widgets/custom_widgets/container_with_corner.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sound_record/flutter_sound_record.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lottie/lottie.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sticky_grouped_list/sticky_grouped_list.dart';
import '../../../configurations/app_info.dart';
import '../../../configurations/app_setup.dart';
import '../../../models/CallsModel.dart';
import '../../../models/GiftsModel.dart';
import '../../../models/MessageListModel.dart';
import '../../../models/MessageModel.dart';
import '../../../models/StoriesModel.dart';
import '../../../models/UserModel.dart';
import '../../../services/profanity_check_service.dart';
import '../../../utilities/helper_classes/actions_helper.dart';
import '../../../utilities/helper_classes/cloud_helper.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../utilities/helper_classes/notifications_helper.dart';
import '../../../utilities/main_utilities/colors.dart';
import '../../../utilities/main_utilities/utilsConstants.dart';
import '../../../widgets/components_widgets/custom_container.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import '../../../widgets/components_widgets/custom_text.dart';

import '../../../widgets/components_widgets/primary_gradient_button_widget.dart';
import '../profile_pages/other_user_page.dart';
import 'send_picture_page.dart';

// import 'package  _stopTimer:record/record.dart';
import 'package:challenge/main.dart';

class MessagePage extends StatefulWidget {
  UserModel? currentUser, mUser;

  MessagePage({Key? key, this.currentUser, this.mUser}) : super(key: key);

  static String route = '/messages/chat';

  @override
  State<MessagePage> createState() => _MessagePageState();
}

class _MessagePageState extends State<MessagePage>
    with SingleTickerProviderStateMixin {
  get size => MediaQuery.of(context).size;

  final FlutterSoundRecord _audioRecorder = FlutterSoundRecord();
  late AudioPlayer audioPlayer;

  late TabController _tabController;

  bool controllVoice = true;
  ReactMessageModel reactMessage = ReactMessageModel();
  MessageModel message = MessageModel();
  TextEditingController messageController = TextEditingController();
  List<dynamic> listIsExistEmojis = [];

  String? sendButtonIcon = "assets/svg/ic_menu_gifters.svg";
  Color sendButtonBackground = Colors.deepOrangeAccent;
  List<dynamic> resultsEmoji = [];
  GroupedItemScrollController listScrollController =
  GroupedItemScrollController();

  List<CameraDescription>? cameras; //list out the camera available
  CameraController? controller;
  PageController pageController = PageController(initialPage: 2);
  bool isRecent = false;
  bool isTool = false;
  bool isBasic = true;
  bool isEmoji = false;
  String idUserReact = "";

  double _totalDuration = 0;
  double _currentPosition = 0;

  MessageModel selectedMessage = MessageModel();
  String idSelectMessage = "";
  bool isMessagePressed = false;
  bool isAnswerMessage = false;
  String messageType = "";

  List<String> emojisReact = [
    "assets/images/ic_like.png",
    "assets/images/ic_love.png",
    "assets/images/ic_admiration.png",
    "assets/images/ic_laugh.png",
    "assets/images/ic_sadness.png",
  ];

  List<String> emojoisReactType = [
    "ic_like",
    "ic_love",
    "ic_admiration",
    "ic_laugh",
    "ic_sadness",
  ];

  bool _isRecording = false;
  bool _isPlaying = false;
  bool _isAudioRecordEnabled = false;
  String _audioPath = "";
  int _recordDuration = 0;
  Timer? _timer;

  //--------------------Testando o codigo de melhoria de audio===========

  String currentAudioId = "";

  bool _isPaused = false;

  _playAudio (MessageModel chatMessage ) async {
    try{
      await audioPlayer.setUrl(
          chatMessage.getAudioFile!.url ?? "");

      setState(() {
        currentAudioId = chatMessage.objectId!;
      });

      _totalDuration = audioPlayer.duration?.inSeconds.toDouble() ?? 0;
      audioPlayer.play();

      audioPlayer.positionStream.listen((position){
        setState(() {
          _currentPosition = position.inSeconds.toDouble();
        });

        if(_currentPosition == _totalDuration){
          setState(() {
            _isPlaying = false;
            _isPaused = false;
            _currentPosition = 0;
          });
        }
      });

      setState(() {
        _isPlaying = true;
      });

    } catch(e) {
      if(kDebugMode){
        print("Falha ao reproduzir a gravação, erro: $e");
      }
    }
  }

  _pauseAudio() async {
    try{
      await audioPlayer.pause();

      setState(() {
        _isPlaying = false;
        _isPaused = true;
      });

    } catch(e) {
      if(kDebugMode){
        print("Falha ao parar a reprodução da gravação, erro: $e");
      }
    }
  }

  _resumeAudio() async {
    try{
      await audioPlayer.play();

      audioPlayer.positionStream.listen((position){
        setState(() {
          _currentPosition = position.inSeconds.toDouble();
        });

        if(_currentPosition == _totalDuration){
          setState(() {
            _isPlaying = false;
            _isPaused = false;
            _currentPosition = 0;
          });
        }
      });

      setState(() {
        _isPlaying = true;
        _isPaused = false;
      });

    } catch(e) {
      if(kDebugMode){
        print("Falha ao parar a reprodução da gravação, erro: $e");
      }
    }
  }


  Widget _audioMessage(bool isMe,MessageModel chatMessage) {
    return Row(
      mainAxisAlignment: isMe
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      children: [
        Visibility(
          visible: !isMe,
          child: _otherUserPofilePicture(),
        ),
        ContainerCorner(
          color: isMe ? kPrimaryColor : Colors.white,
          borderRadius: 30,
          width: size.width * 0.6,
          marginRight: 6,
          marginLeft: 6,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(width:10),
              GestureDetector(
                onTap: !_isPlaying
                    ? !_isPaused ? () => _playAudio(chatMessage) : () => _resumeAudio()
                    : () => _pauseAudio(),
                child: Icon(!_isPlaying
                    ? Icons.play_arrow
                    : Icons.pause,
                  color: isMe ? kContentColorDarkTheme : kPrimaryColor,
                  size: 30,
                ),
              ),
              Expanded(
                child: Slider(
                  value: _currentPosition,
                  max: _totalDuration,
                  activeColor: isMe ? kContentColorDarkTheme : kPrimaryColor,
                  thumbColor:isMe ? kContentColorDarkTheme : kPrimaryColor,
                  onChanged: (value){
                    setState(() {
                      _currentPosition = value;
                    });

                    audioPlayer.seek(Duration(seconds: value.toInt()));
                  },
                ),
              ),
            ],
          ),
        ),
        Visibility(
          visible:isMe,
          child: _userPofilePicture(),
        ),
      ],
    );
  }

  //=====================================================================


  _initializeAudioRecording() {
    audioPlayer = AudioPlayer();

    _checkMicPermission();
  }

  _checkMicPermission() async {
    if (await Permission.microphone.isGranted) {
      _enableAudioRecord();
    } else if (await Permission.microphone.isDenied) {
      MainHelper.showDialogPermission(
          context: context,
          title: "permissions.mic_access".tr(),
          confirmButtonText: "permissions.okay_".tr().toUpperCase(),
          message: "permissions.mic_access_explain"
              .tr(namedArgs: {"app_name": AppSetup.appName}),
          onPressed: () async {
            MainHelper.hideLoadingDialog(context);

            // You can request multiple permissions at once.
            Map<Permission, PermissionStatus> statuses =
            await [Permission.microphone].request();

            if (statuses[Permission.microphone]!.isGranted) {
              _enableAudioRecord();
            } else {
              MainHelper.showAppNotificationAdvanced(
                  title: "permissions.mic_access_denied".tr(),
                  message: "permissions.mic_access_denied_explain"
                      .tr(namedArgs: {"app_name": AppSetup.appName}),
                  context: context,
                  isError: true);
            }
          });
    }
  }

  _enableAudioRecord() {
    setState(() {
      _isAudioRecordEnabled = true;
    });
  }

  _startRecording() async {
    try {
      if (!_isRecording) {
        String dir = (await getApplicationDocumentsDirectory()).path;
        String fileName = "${DateTime.now().millisecondsSinceEpoch}.m4a";

        if (await _audioRecorder.hasPermission()) {
          await _audioRecorder.start();

          bool isRecording = await _audioRecorder.isRecording();
          setState(() {
            _isRecording = isRecording;
            _recordDuration = 0;
          });

          _startTimer();

          setState(() {
            _isRecording = true;
          });
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("Falha ao inicar a gravação, erro: $e");
      }
    }
  }

  _stopRecording() async {
    try {
      if (_isRecording) {
        final String? path = await _audioRecorder.stop();

        _stopTimer();
        setState(() {
          _isRecording = false;
          _audioPath = path ?? "";
          _recordDuration = 0;
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print("Falha ao parar a gravação, erro: $e");
      }
    }
  }

  _cancelRecording() async {
    try {
      if (_isRecording) {
        await _audioRecorder.pause();

        _stopTimer();
        setState(() {
          _isRecording = false;
          _audioPath = "";
          _recordDuration = 0;
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print("Falha ao parar a gravação, erro: $e");
      }
    }
  }

  _deleteRecording() {
    setState(() {
      _audioPath = "";
    });

    _recordDuration = 0;
    _stopTimer();
  }
  Future<void> _playRecording1() async {
    try {
      // Carrega o áudio
      await audioPlayer.setAsset(_audioPath);
      await audioPlayer.play();

      setState(() {
        _isPlaying = true;
      });
    } catch (e) {
      if (kDebugMode) {
        print("Falha ao reproduzir a gravação, erro: $e");
      }
    }
  }


  _playRecording() async {
    try {
      // await audioPlayer.setAudioSource(AudioSource.asset(_audioPath));
      await audioPlayer.setAsset(_audioPath);
      _totalDuration = audioPlayer.duration?.inSeconds.toDouble() ?? 0;
      await  audioPlayer.play();

      audioPlayer.positionStream.listen((position) {
        setState(() {
          _currentPosition = position.inSeconds.toDouble();
        });

        if (_currentPosition == _totalDuration) {
          setState(() {
            _isPlaying = false;
            _currentPosition = 0;
          });
        }
      });

      setState(() {
        _isPlaying = true;
      });
    } catch (e) {
      if (kDebugMode) {
        print("Falha ao reproduzir a gravação, erro: $e");
      }
    }
  }

  _pauseRecording() async {
    try {
      await audioPlayer.pause();

      setState(() {
        _isPlaying = false;
      });
    } catch (e) {
      if (kDebugMode) {
        print("Falha ao parar a reprodução da gravação, erro: $e");
      }
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _recordDuration++;
      });
    });
  }

  void _stopTimer() {
    _timer?.cancel();
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> _sendMessage() async {
    _stopTimer();
    _recordDuration = 0;

    if (_isPlaying) {
      audioPlayer.stop();

      setState(() {
        _isPlaying = !_isPlaying;
      });
    }
    _saveMessage("audio message", messageType: MessageModel.messageTypeAudio);
  }


  void changeContainerCenter(int pos) {
    setState(() {
      if (pos == 0) {
        isRecent = true;
        isTool = false;
        isBasic = false;
      }
      if (pos == 1) {
        isRecent = false;
        isTool = true;
        isBasic = false;
      }
      if (pos == 2) {
        isRecent = false;
        isTool = false;
        isBasic = true;
      }
    });
  }

  switchCameraMethod(int? index) {
    if (cameras != null) {
      if (cameras!.length != 1) {
        controller?.pausePreview();
        controller = CameraController(cameras![index!], ResolutionPreset.max);

        controller!.initialize().then((_) {
          if (!mounted) {
            return;
          }

          setState(() {});
        });
      }
    }
  }

  loadCamera() async {
    cameras = await availableCameras();
    if (cameras != null) {
      controller = CameraController(cameras![0], ResolutionPreset.max);
      //cameras[0] = first camera, change to 1 to another camera

      controller!.initialize().then((_) {
        if (!mounted) {
          return;
        }

        setState(() {});
      });
    }
  } //controller for camera

  int currentView = 0;
  List<Widget>? pages;

  //Live query stuff
  late QueryBuilder<MessageModel> queryBuilder;
  final LiveQuery liveQuery = LiveQuery();
  Subscription? subscription;
  List<dynamic> results = <dynamic>[];

  void openPicture(ParseFileBase picture) async {
    showModalBottomSheet(
        context: (context),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        enableDrag: true,
        isDismissible: true,
        builder: (context) {
          return _showMessagePictureBottomSheet(picture);
        });
  }

  void changeButtonIcon(String text) {
    setState(() {
      /*if (text.isNotEmpty) {
        sendButtonIcon = "assets/svg/ic_send_message.svg";
        sendButtonBackground = kPrimaryColor;
      } else {
        sendButtonIcon = "assets/svg/ic_menu_gifters.svg";
        sendButtonBackground = Colors.deepOrangeAccent;
      }*/
    });
  }

  @override
  void initState() {
    loadCamera();
    _initializeAudioRecording();

    super.initState();
    _tabController = TabController(length: 1, vsync: this);
  }

  @override
  void dispose() {
    messageController.dispose();
    audioPlayer.dispose();
    _audioRecorder.dispose();

    _timer?.cancel();

    if (subscription != null) {
      liveQuery.client.unSubscribe(subscription!);
    }

    if (controller != null) {
      controller!.dispose();
    }

    super.dispose();
  }

  scrollToBottom(
      {required int position,
        bool? animated = false,
        int? duration = 3,
        Curve? curve = Curves.easeOut}) {
    if (listScrollController.isAttached) {
      if (animated == true) {
        listScrollController.scrollTo(
            index: position,
            duration: Duration(seconds: duration!),
            curve: curve!);
      } else {
        listScrollController.jumpTo(index: position, automaticAlignment: false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScopeNode focusScopeNode = FocusScope.of(context);
        if (!focusScopeNode.hasPrimaryFocus &&
            focusScopeNode.focusedChild != null) {
          FocusManager.instance.primaryFocus?.unfocus();
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        resizeToAvoidBottomInset: true,
        backgroundColor: kTransparentColor,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: kTransparentColor,
          leading: isMessagePressed || isAnswerMessage
              ? CustomContainer(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  isMessagePressed = false;
                  isAnswerMessage = false;
                  idSelectMessage = "";
                });
              },
              child: const Icon(
                Icons.arrow_back,
                color: kContentColorDarkTheme,
              ),
            ),
          )
              : const BackButton(
            color: kContentColorDarkTheme,
          ),
          titleSpacing: 0,
          title: isMessagePressed
              ? CustomContainer(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                    onTap: () {
                      setState(() {
                        isAnswerMessage = true;
                        isMessagePressed = false;
                      });
                    },
                    child: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: kContentColorDarkTheme)),
                const SizedBox(
                  width: 10.0,
                ),
                GestureDetector(
                  onTap: () {
                    deleteMessage(selectedMessage);
                  },
                  child: const Icon(Icons.restore_from_trash,
                      color: kContentColorDarkTheme),
                ),
              ],
            ),
          )
              : GestureDetector(
            onTap: () => MainHelper.goToNavigatorScreen(
              context,
              OtherUserPage(
                currentUser: widget.currentUser,
                mUser: widget.mUser!,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(right: 15.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.circle,
                          color: MainHelper.isUserOnline(widget.mUser!)
                              ? Colors.green
                              : kColorsGrey600,
                          size: 9,
                        ),
                        CustomText(
                          widget.mUser!.getFullName!,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: kContentColorDarkTheme,
                          marginLeft: 10,
                          marginRight: 10,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 10.0),
              child: Icon(Icons.more_vert_outlined),
            ),
          ],
        ),
        body: _messagesList(context),
      ),
    );
  }

  checkPermission() async {

    if (await Permission.camera.isGranted && controller != null) {
      _goToSendPicturePage(controller!);
    } else if (await Permission.camera.isDenied) {
      MainHelper.showDialogPermission(
          context: context,
          title: "permissions.camera_access_title".tr(),
          confirmButtonText: "permissions.okay_".tr().toUpperCase(),
          message: "permissions.camera_access_explain"
              .tr(namedArgs: {"app_name": AppSetup.appName}),
          onPressed: () async {
            MainHelper.hideLoadingDialog(context);

            // You can request multiple permissions at once.
            Map<Permission, PermissionStatus> statuses =
            await [Permission.camera].request();

            if (statuses[Permission.camera]!.isGranted) {
              _goToSendPicturePage(controller!);
            } else {
              MainHelper.showAppNotificationAdvanced(
                  title: "permissions.Access camera Denied".tr(),
                  message: "permissions.camera_access_denied_explain"
                      .tr(namedArgs: {"app_name": AppSetup.appName}),
                  context: context,
                  isError: true);

              MainHelper.goToNavigatorScreen(
                context,
                SendPicturePage(
                    currentUser: widget.currentUser,
                    mUser: widget.mUser,
                    selectedMessage: selectedMessage,
                    isAnswerMessage: isAnswerMessage),
              );



            }
          });


    } else {
      MainHelper.goToNavigatorScreen(
        context,
        SendPicturePage(
            currentUser: widget.currentUser,
            mUser: widget.mUser,
            selectedMessage: selectedMessage,
            isAnswerMessage: isAnswerMessage),
      );



    }
    setState(() {
      isMessagePressed = false;
      isAnswerMessage = false;
      idSelectMessage = "";
    });
  }

  _goToSendPicturePage(CameraController controller) {
    MainHelper.goToNavigatorScreen(
      context,
      SendPicturePage(
          currentUser: widget.currentUser,
          mUser: widget.mUser,
          controller: controller,
          selectedMessage: selectedMessage,
          isAnswerMessage: isAnswerMessage),
    );
  }

  _updateMessageList(MessageListModel messageListModel) async {
    messageListModel.setIsRead = true;
    messageListModel.setCounter = 0;
    await messageListModel.save();
  }

  _updateMessageStatus(MessageModel messageModel) async {
    messageModel.setIsRead = true;
    await messageModel.save();
  }

  Future<void> _objectUpdated(MessageModel object) async {
    for (int i = 0; i < results.length; i++) {
      if (results[i].get<String>(keyVarObjectId) ==
          object.get<String>(keyVarObjectId)) {
        if (UtilsConstant.after(results[i], object) == null) {
          setState(() {
            results[i] = object.clone(object.toJson(full: true));
          });
        }
        break;
      }
    }
  }

  setupLiveQuery() async {
    subscription =
        subscription ?? await liveQuery.client.subscribe(queryBuilder);

    subscription!.on(LiveQueryEvent.create, (MessageModel message) {
      if (message.getAuthorId == widget.mUser!.objectId) {
        setState(() {
          results.add(message);
        });
      } else {
        setState(() {});
      }
    });

    subscription!.on(LiveQueryEvent.update, (MessageModel message) {
      _objectUpdated(message);
    });
  }

  Future<List<dynamic>?> _loadMessages() async {
    QueryBuilder<MessageModel> queryFrom =
    QueryBuilder<MessageModel>(MessageModel());

    queryFrom.whereEqualTo(MessageModel.keyAuthor, widget.currentUser!);

    queryFrom.whereEqualTo(MessageModel.keyReceiver, widget.mUser!);

    QueryBuilder<MessageModel> queryTo =
    QueryBuilder<MessageModel>(MessageModel());
    queryTo.whereEqualTo(MessageModel.keyAuthor, widget.mUser!);
    queryTo.whereEqualTo(MessageModel.keyReceiver, widget.currentUser!);

    queryBuilder = QueryBuilder.or(MessageModel(), [queryFrom, queryTo]);
    queryBuilder.orderByDescending(MessageModel.keyCreatedAt);

    setupLiveQuery();

    queryBuilder.includeObject([
      MessageModel.keyCall,
      MessageModel.keyAuthor,
      MessageModel.keyReceiver,
      MessageModel.keyListMessage,
      MessageModel.keyStoryReplied
    ]);

    ParseResponse apiResponse = await queryBuilder.query();
    if (apiResponse.success) {
      if (apiResponse.results != null) {
        return apiResponse.results;
      } else {
        return const AsyncSnapshot.nothing() as dynamic;
      }
    } else {
      return apiResponse.error as dynamic;
    }
  }

  _saveUpdateEmojis(MessageModel chatMessage, String typeEmoji) async {
    // Query para buscar o objeto com os critérios
    MessageViewModel.createMessageReact(
        typeEmoji, chatMessage, widget.currentUser!);
  }

  deleteMessage(MessageModel chatMessage) async {
    if (await MessageViewModel.deleteMessage(chatMessage)) {
      setState(() {
        isMessagePressed = false;
        isAnswerMessage = false;
        idSelectMessage = "";
      });
    } else {}
  }

  Widget _chooseTypeReact(
      {required MessageModel chatMessage,
        required String type,
        required Widget child}) {
    return GestureDetector(
      onTap: () {
        setState(() {
          if (idUserReact == "") {
            _saveUpdateEmojis(chatMessage, type);
            idUserReact = chatMessage.getAuthorId!;
            isMessagePressed = false;
            idSelectMessage = "";
            idUserReact = "";
          } else {
            idUserReact = "";

            /**
                chatMessage.removeMessageReact = chatMessage.getAuthorId!;
                chatMessage.save();
                idUserReact = "";
             */
          }
        });
      },
      child: child,
    );
  }

  _onMessageLongPressed(MessageModel chatMessage) {
    setState(() {
      isMessagePressed = true;
      isAnswerMessage = false;
      selectedMessage = chatMessage;
      if (idSelectMessage == "") {
        idSelectMessage = chatMessage.getObjectId!;
      }
    });
  }

  _onCancelReply() {
    setState(() {
      isMessagePressed = false;
      isAnswerMessage = false;
      selectedMessage = MessageModel();
    });
  }
  Widget messageWithRect(
      {required MessageModel chatMessage,
        required Widget child,
        required bool isMe}) {
    return Column(
      crossAxisAlignment:
      isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onLongPress: () => _onMessageLongPressed(chatMessage),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Row(
                mainAxisAlignment:  isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                children: [
                  child,
                ],
              ),
              Visibility(
                  visible: isMessagePressed &&
                      idSelectMessage == chatMessage.getObjectId,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CustomContainer(
                        width: size.width * 0.6,
                        color: kContentColorDarkTheme,
                        borderRadius: 30.0,
                        child: SizedBox(
                          width: size.width * 0.6,
                          height: 40.0,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: emojisReact.length,
                            // Supondo que ambas as listas tenham o mesmo tamanho
                            itemBuilder: (context, index) {
                              return _chooseTypeReact(
                                chatMessage: chatMessage,
                                type: emojoisReactType[index],
                                child: Image.asset(
                                  emojisReact[index],
                                  width: 40.0,
                                  height: 40.0,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  )),
            ],
          ),
        ),
        /*ReactionsWidget(
          chatMessage:chatMessage,
          isMe:isMe,
        ),*/
        CustomContainer(
          child: chatMessage.getMessageType == MessageModel.messageTypeAudio
              ? CustomContainer(
            child: Row(
              mainAxisAlignment:
              isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
              children: [

                if(!isMe)
                  const SizedBox(width: 40.0,),
                Row(
                  children: List.generate(
                      chatMessage.getMessageEmojis!.length, (index) {
                    return Image.asset(
                      "assets/images/${chatMessage.getMessageEmojis![index]}.png",
                      width: 18.0,
                      height: 18.0,
                    );
                  }),
                ),
                Visibility(
                  visible: chatMessage.getMessageReact!.isNotEmpty,
                  child: CustomText(
                    chatMessage.getMessageReact!.length.toString(),
                    color: kContentColorDarkTheme,
                  ),
                ),
                if(chatMessage.getMessageType == MessageModel.messageTypeAudio)
                  const SizedBox(width: 40.0,),
              ],
            ),
          )
              : _react(chatMessage, isMe),
        ),
      ],
    );
  }

  _getAllFollowers() async {
    QueryBuilder<UserModel> query =
    QueryBuilder<UserModel>(UserModel.forQuery());

    query.whereNotEqualTo(UserModel.keyObjectId, widget.currentUser!.objectId);
    query.whereNotEqualTo(UserModel.keyRole, UserModel.roleAdmin);
    query.whereNotContainedIn(
        UserModel.keyObjectId, widget.currentUser!.getBlockedUsersIDs!);
    //  query.whereContainedIn(UserModel.keyObjectId, followersList);
    query.whereValueExists(UserModel.keyFirstName, true);

    ParseResponse apiResponse = await query.query();

    if (apiResponse.success) {
      if (apiResponse.results != null) {
        return apiResponse.results as List<dynamic>;
      }
    }
  }

  /**
   *
   *
   *
   *  return apiResponse.results!
      .map((obj) => obj.get(ReactMessageModel.keyTypeReact))
      .toSet()
      .toList();
   */

  _getAllReact(String messageId) async {
    final query =
    QueryBuilder<ParseObject>(ParseObject(ReactMessageModel.keyTableName));

    query.whereEqualTo(ReactMessageModel.keyMessageId, messageId);

    ParseResponse apiResponse = await query.query();

    if (apiResponse.success && apiResponse.results != null) {
      return apiResponse.results!
          .map((obj) => obj.get(ReactMessageModel.keyTypeReact))
          .toSet()
          .toList();
    }
  }

  ///
  /// ;

  void _showUserReactions({required MessageModel chatMessage}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      builder: (context) {
        return StatefulBuilder(builder: (context, state) {
          return SizedBox(
            child: DraggableScrollableSheet(
              initialChildSize: 0.5,
              minChildSize: 0.5,
              maxChildSize: 1.0,
              builder: (BuildContext context, scrollController) {
                return StatefulBuilder(builder: (context, setState) {
                  return Stack(
                    children: [
                      CustomContainer(
                        borderWidth: 0,
                        color: kTransparentColor,
                        width: size.width,
                        imageDecoration: "assets/images/app_bg.png",
                      ),
                      ClipRRect(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                          child: CustomContainer(
                            width: size.width,
                          ),
                        ),
                      ),
                      ContainerCorner(
                        color: kTransparentColor,
                        child: Stack(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(10.0),
                              child: DefaultTabController(
                                length: chatMessage.getMessageEmojis!.length,
                                child: Scaffold(
                                  backgroundColor: kTransparentColor,
                                  appBar: AppBar(
                                    backgroundColor: kTransparentColor,
                                    leadingWidth: 0,
                                    title: const CustomText(
                                      'Reations',
                                      color: kContentColorDarkTheme,
                                    ),
                                    bottom: TabBar(
                                      controller: _tabController,
                                      // tabAlignment: TabAlignment.start,
                                      tabs: List.generate(
                                          chatMessage.getMessageEmojis!.length,
                                              (index) {
                                            return Image.asset(
                                              "assets/images/${chatMessage.getMessageEmojis![index]}.png",
                                              width: 18.0,
                                              height: 18.0,
                                            );
                                          }),

                                      /**
                                       *
                                       *   Tab(text: "All"),


                                       */
                                    ),
                                  ),
                                  body: TabBarView(
                                    controller: _tabController,
                                    children: List.generate(
                                        chatMessage.getMessageEmojis!.length,
                                            (index) {
                                          return ReactionsUserList(
                                            currentUser: widget.currentUser!,
                                            messageId: chatMessage.objectId!,
                                            messageModel: chatMessage,
                                            typeEmoji: chatMessage
                                                .getMessageEmojis![index],
                                          );
                                        }),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 10,
                              top: 10,
                              child: GestureDetector(
                                onTap: () =>
                                    MainHelper.hideLoadingDialog(context),
                                child: const Icon(
                                  Icons.close,
                                  color: kContentColorDarkTheme,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                });
              },
            ),
          );
        });
      },
    );
  }

  Widget _react(MessageModel chatMessage, bool isMe) {
    return Row(
        mainAxisAlignment:
        isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              _showUserReactions(chatMessage: chatMessage);
            },
            child: Row(
              children: [
                Row(
                  children: List.generate(chatMessage.getMessageEmojis!.length,
                          (index) {
                        return Image.asset(
                          "assets/images/${chatMessage.getMessageEmojis![index]}.png",
                          width: 18.0,
                          height: 18.0,
                        );
                      }),
                ),
                Visibility(
                  visible: chatMessage.getMessageReact!.isNotEmpty,
                  child: CustomText(
                    chatMessage.getMessageReact!.length.toString(),
                    color: kContentColorDarkTheme,
                  ),
                ),
              ],
            ),
          )
        ]

      /**
       *
       *
       * FutureBuilder(
          future: _getAllReact(chatMessage.getObjectId!),
          builder: (context,snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
          return const CustomContainer();
          } else if (snapshot.hasError) {
          return const CustomContainer();
          } else if (snapshot.hasData) {
          List<dynamic> img = snapshot.data as List<dynamic>;
          return Row(
          children: [
          Row(
          children:List.generate(img.length, (index) {
          return Image.asset(
          "assets/images/${img[index]}.png",
          width: 18.0,
          height: 18.0,
          );
          }
          ),
          ),
          CustomText(
          chatMessage.getMessageReact!.length.toString(),
          color: kContentColorDarkTheme,
          ),
          ],);
          } else {
          return const CustomContainer();
          }
          },

          ),
          Row(
          children: List.generate(
          resultsEmoji.length,
          (index) {

          ReactMessageModel react = resultsEmoji[index];
          return Image.asset(
          "assets/images/${react.getTypeReact!}.png",
          width: 25.0,
          height: 25.0,
          );
          },
          ),
          ),

       **/

    );
  }

  Widget _messagesList(BuildContext showContext) {
    return Stack(
      children: [
        CustomContainer(
          borderWidth: 0,
          color: kTransparentColor,
          width: size.width,
          height: size.height,
          imageDecoration: "assets/images/app_bg.png",
        ),
        ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: CustomContainer(
              width: size.width,
              height: size.height,
            ),
          ),
        ),
        SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 10, right: 10),
                  child: FutureBuilder<List<dynamic>?>(
                      future: _loadMessages(), //_future, //loadUser(),
                      builder: (BuildContext context, AsyncSnapshot snapshot) {
                        if (snapshot.hasData) {
                          results = snapshot.data as List<dynamic>;
                          var reversedList = results.reversed.toList();

                          return StickyGroupedListView<dynamic, DateTime>(
                            elements: reversedList,
                            reverse: true,
                            order: StickyGroupedListOrder.DESC,
                            // Check first
                            groupBy: (dynamic message) {
                              if (message.createdAt != null) {
                                return DateTime(
                                    message.createdAt!.year,
                                    message.createdAt!.month,
                                    message.createdAt!.day);
                              } else {
                                return DateTime(DateTime.now().year,
                                    DateTime.now().month, DateTime.now().day);
                              }
                            },
                            floatingHeader: true,
                            groupComparator:
                                (DateTime value1, DateTime value2) {
                              return value1.compareTo(value2);
                            },
                            itemComparator:
                                (dynamic element1, dynamic element2) {
                              if (element1.createdAt != null &&
                                  element2.createdAt != null) {
                                return element1.createdAt!
                                    .compareTo(element2.createdAt!);
                              } else if (element1.createdAt == null &&
                                  element2.createdAt != null) {
                                return DateTime.now()
                                    .compareTo(element2.createdAt!);
                              } else if (element1.createdAt != null &&
                                  element2.createdAt == null) {
                                return element1.createdAt!
                                    .compareTo(DateTime.now());
                              } else {
                                return DateTime.now().compareTo(DateTime.now());
                              }
                            },
                            groupSeparatorBuilder: (dynamic element) {
                              return Padding(
                                padding:
                                const EdgeInsets.only(bottom: 0, top: 3),
                                child: CustomText(
                                  MainHelper.getMessageTime(
                                      element.createdAt != null
                                          ? element.createdAt!
                                          : DateTime.now()),
                                  textAlign: TextAlign.center,
                                  color: kGreyColor1,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              );
                            },
                            itemBuilder: (context, dynamic chatMessage) {
                              bool isMe = chatMessage.getAuthorId! ==
                                  widget.currentUser!.objectId!
                                  ? true
                                  : false;
                              if (!isMe && !chatMessage.isRead!) {
                                _updateMessageStatus(chatMessage);
                              }

                              if (chatMessage.getMessageList != null &&
                                  chatMessage.getMessageList!.getAuthorId ==
                                      widget.mUser!.objectId) {
                                MessageListModel chatList = chatMessage
                                    .getMessageList as MessageListModel;

                                if (!chatList.isRead! &&
                                    chatList.objectId ==
                                        chatMessage.getMessageListId) {
                                  _updateMessageList(
                                      chatMessage.getMessageList!);
                                }
                              }

                              return Padding(
                                padding: const EdgeInsets.only(left: 5),
                                child: Container(
                                  padding: const EdgeInsets.only(top: 20),
                                  child: isMe
                                      ? _myMessage(chatMessage: chatMessage)
                                      : _otherUserMessage(
                                      chatMessage: chatMessage),
                                ),
                              );
                            },
                            // optional
                            itemScrollController: listScrollController,
                          );
                        } else if (snapshot.hasError) {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ActionsHelper.noContentMessage(
                                context: context,
                                text: 'message_screen.no_message_title'.tr(),
                                pngImage: "assets/images/ic_empty_chat.png",
                              ),
                            ],
                          );
                        } else {
                          return MainHelper.appLoading();
                        }
                      }),
                ),
              ),
              chatInputField(),
            ],
          ),
        ),
      ],
    );
  }

  String searchMessageText(idMessage) {
    return idMessage;
  }

  String nameOrYou(MessageModel message) {
    if (message.getAuthorId == widget.currentUser!.objectId) {
      return "live_streaming.you_".tr();
    } else {
      return message.getAuthor!.getFirstName!;
    }
  }

  Widget showSelectedMessageContent(MessageModel message) {
    if (message.getMessageType == MessageModel.messageTypeText) {
      return CustomContainer(
        color: kGrayColor.withOpacity(0.2),
        marginAll: 5,
        borderRadius: 10,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(5.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    nameOrYou(message),
                    color: kPrimaryColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 17,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  CustomText(
                    message.getMessageText!,
                    color: kContentColorLightTheme.withOpacity(0.8),
                    fontWeight: FontWeight.normal,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Positioned(
              right: 0,
              child: GestureDetector(
                onTap: () => _onCancelReply(),
                child: const Icon(
                  Icons.close,
                  color: kGrayColor,
                ),
              ),
            ),
          ],
        ),
      );
    } else if (message.getMessageType == MessageModel.messageTypePicture) {
      return CustomContainer(
        color: kGrayColor.withOpacity(0.2),
        marginAll: 5,
        borderRadius: 10,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(5.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      CustomText(
                        nameOrYou(message),
                        color: kPrimaryColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 17,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const CustomText('Foto'),
                    ],
                  ),
                  CustomContainer(
                    color: kTransparentColor,
                    // marginTop: 5,
                    marginLeft: 5,
                    marginRight: 5,
                    height: 50,
                    width: 50,
                    marginBottom: 5,
                    child: ActionsHelper.photosWidget(
                        message.getPictureMessage!.saved
                            ? message.getPictureMessage!.url
                            : "",
                        borderRadius: 5,
                        fit: BoxFit.cover,
                        width: 200,
                        height: 200),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 0,
              child: GestureDetector(
                onTap: () => _onCancelReply(),
                child: const Icon(
                  Icons.close,
                  color: kGrayColor,
                ),
              ),
            ),
          ],
        ),
      );
    } else if (message.getMessageType == MessageModel.messageTypeAudio) {
      return CustomContainer(
        color: kGrayColor.withOpacity(0.2),
        marginAll: 5,
        borderRadius: 10,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(5.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      CustomText(
                        nameOrYou(message),
                        color: kPrimaryColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 17,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const CustomText('Message de Audio'),
                    ],
                  ),
                  const CustomContainer(
                      color: kTransparentColor,
                      // marginTop: 5,
                      marginLeft: 5,
                      marginRight: 5,
                      height: 50,
                      width: 50,
                      marginBottom: 5,
                      child: CustomContainer()),
                ],
              ),
            ),
            Positioned(
              right: 0,
              child: GestureDetector(
                onTap: () => _onCancelReply(),
                child: const Icon(
                  Icons.close,
                  color: kGrayColor,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      return Container();
    }
  }

  Widget chatInputField() {
    return _isRecording || _audioPath.isNotEmpty
        ? audioRecordingWidget()
        : Container(
      padding: const EdgeInsets.only(
        top: 10,
        bottom: 20,
        left: 20 / 2,
        right: 20 / 2,
      ),
      decoration: const BoxDecoration(
        color: kTransparentColor,
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: CustomContainer(
                  color: kTransparentColor,
                  borderRadius: 40,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20 * 0.70,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Visibility(
                                visible: isAnswerMessage,
                                child: CustomContainer(
                                  marginAll: 5.0,
                                  width: double.infinity,
                                  borderRadius: 10.0,
                                  color: kContentColorDarkTheme,
                                  child: showSelectedMessageContent(
                                      selectedMessage),
                                ),
                              ),
                              TextField(
                                autocorrect: false,
                                keyboardType: TextInputType.multiline,
                                maxLines: null,
                                controller: messageController,
                                onTap: () {
                                  setState(() {
                                    isEmoji = false;
                                  });
                                },
                                onChanged: (text) {
                                  setState(() {
                                    changeButtonIcon(text);
                                    if (messageController.text.isEmpty) {
                                      controllVoice = true;
                                    } else {
                                      controllVoice = false;
                                    }
                                  });
                                },
                                style: const TextStyle(
                                  color: kContentColorDarkTheme,
                                ),
                                decoration: InputDecoration(
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: const BorderSide(
                                        color: Colors.white, width: 1.0),
                                    // Borda branca
                                    borderRadius:
                                    BorderRadius.circular(10.0),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: const BorderSide(
                                        color: Colors.white, width: 1.5),
                                    borderRadius:
                                    BorderRadius.circular(10.0),
                                  ),
                                  contentPadding:
                                  const EdgeInsets.symmetric(
                                    vertical: 13.0,
                                    horizontal: 16.0,
                                  ),
                                  hintText:
                                  "message_screen.type_message".tr(),
                                  border: InputBorder.none,
                                  hintStyle: const TextStyle(
                                    color: kContentColorDarkTheme,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Visibility(
                visible: !controllVoice,
                child: CustomContainer(
                  marginRight: 10,
                  color: kPrimaryColor,
                  borderRadius: 45,
                  height: 40,
                  width: 40,
                  onTap: () {
                    if (messageController.text.isNotEmpty) {
                      MainHelper.removeFocusOnTextField(context);

                      _saveMessage(messageController.text,
                          messageType: MessageModel.messageTypeText);
                      messageController.text = "";
                      setState(() {
                        controllVoice = !controllVoice;
                      });
                    }
                  },
                  child: CustomContainer(
                    color: kTransparentColor,
                    marginAll: 5,
                    height: 25,
                    width: 25,
                    child: Center(
                      child: Image.asset(
                        "assets/images/ic_arrow_right.png",
                        color: MainHelper.isDarkMode(context)
                            ? kPrimaryColorDark
                            : kContentColorDarkTheme,
                        height: 15,
                        width: 15,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Visibility(
                    visible: _isAudioRecordEnabled,
                    child: GestureDetector(
                        onTap: () => _startRecording(),
                        child: _iconImputs(
                            icon: Icons.keyboard_voice_outlined))),
                Padding(
                  padding: const EdgeInsets.only(left: 5.0),
                  child: GestureDetector(
                      onTap: () {
                        MainHelper.removeFocusOnTextField(context);

                        Future.delayed(const Duration(milliseconds: 25),
                                () {
                              setState(() {
                                isEmoji = !isEmoji;
                              });
                            });
                      },
                      child: isEmoji
                          ? _iconImputs(
                        icon: Icons.keyboard_alt_outlined,
                      )
                          : _iconImputs(
                        icon: Icons.emoji_emotions_outlined,
                      )),
                ),
                GestureDetector(
                  onTap: () => checkPermission(),
                  child: _iconImputs(icon: Icons.image_outlined),
                ),
              ],
            ),
          ),
          conteinerEmojis(),
        ],
      ),
    );
  }

  Widget audioRecordingWidget() {
    return _audioPath.isEmpty
        ? Center(
      child: Container(
        margin: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.0),
          border: Border.all(
            color: kContentColorDarkTheme,
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _cancelRecording,
                  icon: const Icon(Icons.delete, color: Colors.red),
                ),
                Text(
                  _formatDuration(_recordDuration),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: kContentColorDarkTheme,
                  ),
                ),
                IconButton(
                  onPressed: () => _stopRecording(),
                  icon: const Icon(
                    Icons.stop,
                    color: Colors.red,
                  ),
                ),
                /*Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: kPrimaryColor,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: const Center(
                    child: Icon(Icons.graphic_eq,
                        color: Colors.white, size: 18),
                  ),
                ),*/
                /*IconButton(
                  onPressed: (){
                    _stopRecording();
                    _sendMessage();
                  },
                  icon: const Icon(Icons.send, color: kPrimaryColor),
                ),*/
              ],
            ),
          ],
        ),
      ),
    )
        : ContainerCorner(
      color: Colors.white,
      borderRadius: 30,
      width: size.width * 0.85,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => _deleteRecording(),
            child: const Icon(
              Icons.delete,
              color: Colors.red,
              size: 25,
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: !_isPlaying
                ? () => _playRecording()
                : () => _pauseRecording(),
            child: Icon(
              !_isPlaying ? Icons.play_arrow : Icons.pause,
              color: kPrimaryColor,
              size: 30,
            ),
          ),
          Expanded(
            child: Slider(
              value: _currentPosition,
              max: _totalDuration,
              onChanged: (value) {
                setState(() {
                  _currentPosition = value;
                });
                audioPlayer.seek(Duration(seconds: value.toInt()));
              },
            ),
          ),
          CustomContainer(
            marginRight: 10,
            color: kPrimaryColor,
            borderRadius: 45,
            height: 40,
            width: 40,
            onTap: () => _sendMessage(),
            child: CustomContainer(
              color: kTransparentColor,
              marginAll: 5,
              height: 25,
              width: 25,
              child: Center(
                child: Image.asset(
                  "assets/images/ic_arrow_right.png",
                  color: MainHelper.isDarkMode(context)
                      ? kPrimaryColorDark
                      : kContentColorDarkTheme,
                  height: 15,
                  width: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget conteinerEmojis() {
    return Visibility(
      visible: isEmoji,
      child: Column(
        children: [
          const SizedBox(
            height: 5.0,
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width,
            height: 30.0,
            child: Padding(
              padding: const EdgeInsets.only(right: 15.0, left: 15.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [

                  /**
                      selectTitle(tr("design.recent"), isRecent, 0),
                      const SizedBox(
                      width: 20,
                      ),
                      selectTitle(tr("tool"), isTool, 1),
                      const SizedBox(
                      width: 20,
                      ),**/
                  selectTitle(tr("emoji"), isBasic, 2),
                ],
              ),
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          Container(
            height: MediaQuery.of(context).size.height * 0.25,
            width: MediaQuery.of(context).size.width,
            color: Colors.grey,
            child: PageView(
              onPageChanged: (pos) {
                changeContainerCenter(pos);
              },
              controller: pageController,
              children: [
                const Text("1"),
                const Text("2"),
                containerCenter("3"),
              ],
            ),
          ),
          const SizedBox(
            height: 30.0,
          ),
        ],
      ),
    );
  }

  Widget containerCenter(text) {
    return Column(
      children: [
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4, // Define o número de colunas
              crossAxisSpacing: 5.0, // Espaçamento horizontal entre os itens
              mainAxisSpacing: 5.0, // Espaçamento vertical entre os itens
              childAspectRatio:
              1.0, // Define a proporção entre largura e altura dos itens
            ),
            itemCount: AppInfo.gifPaths.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: CustomContainer(
                  width: 20,
                  height: 20,
                  child: GestureDetector(
                    onTap: () {
                      _onGifSelected(AppInfo.gifPaths[index]);
                    },
                    child: Image.asset(
                      width: 20.0,
                      height: 20.0,
                      AppInfo.gifPaths[index],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget selectTitle(String text, bool select, int pos) {
    return GestureDetector(
      onTap: () {
        setState(() {
          pageController.jumpToPage(pos);
        });
        changeContainerCenter(pos);
      },
      child: Text(
        text,
        style: TextStyle(
            fontSize: size.height / 48,
            fontWeight: FontWeight.bold,
            color: select ? kContentColorLightTheme : kColorsGrey),
      ),
    );
  }

  Widget _iconImputs({required IconData icon}) {
    return CustomContainer(
      color: kTransparentColor,
      width: 36.0,
      height: 36.0,
      borderRadius: 18.0,
      borderColor: kContentColorDarkTheme,
      child: Icon(
        icon,
        color: kContentColorDarkTheme,
      ),
    );
  }

  checkAndSendGift(GiftsModel gift) async {
    if (widget.currentUser!.getCredits! >= gift.getCoins!) {
      widget.currentUser!.removeCredit = gift.getCoins!;
      ParseResponse saved = await widget.currentUser!.save();
      if (saved.success) {
        CloudCodeHelper.sendGift(
            author: widget.mUser!, credits: gift.getCoins!);
        widget.currentUser = saved.results!.first! as UserModel;
        _saveMessage(MessageModel.messageTypeGif,
            gif: gift.getFile!, messageType: MessageModel.messageTypeGif);
      }
    }
  }

  Future<ParseFileBase> _loadGifAsParseFile(String assetPath) async {
    final byteData = await rootBundle.load(assetPath);
    final tempFile = File('${(await getTemporaryDirectory()).path}/temp.gif');
    await tempFile.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
    return ParseFile(tempFile);
  }

  Future<void> _onGifSelected(String gifPath) async {
    ParseFileBase gifFile = await _loadGifAsParseFile(gifPath);
    // Chamar a função para salvar no Parse Server
    await _saveMessage("GIF selected",
        pictureFile: gifFile, messageType: MessageModel.messageTypePicture);
  }

  // Save the message
  _saveMessage(String messageText,
      {ParseFileBase? gif,
        required String messageType,
        ParseFileBase? pictureFile}) async {
    if (messageText.isNotEmpty) {
      MessageModel message = MessageModel();

      if (pictureFile != null) {
        message.setPictureMessage = pictureFile;
      }

      if (messageType == MessageModel.messageTypeAudio) {
        final parseFile = ParseFile(File(_audioPath));
        message.setAudioMessage = parseFile;
      }

      if (isAnswerMessage) {

        if (selectedMessage.getMessageType == MessageModel.messageTypeText) {
          message.setIsReply = true;
          message.setOriginalMessageType = MessageModel.messageTypeText;
          message.setOriginalMessageText = selectedMessage.getMessageText!;
          //print("TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT");
        }

        if (selectedMessage.getMessageType == MessageModel.messageTypePicture) {
          message.setIsReply = true;
          message.setOriginalMessageType = MessageModel.messageTypePicture;
          message.setOriginalMessageImage = selectedMessage.getPictureMessage!;

        }

        if (selectedMessage.getMessageType == MessageModel.messageTypeAudio) {
          message.setIsReply = true;
          message.setOriginalMessageType = MessageModel.messageTypeAudio;
          message.setOriginalMessageImage = selectedMessage.getAudioMessage!;
        }
      }

      message.setAuthor = widget.currentUser!;
      message.setAuthorId = widget.currentUser!.objectId!;
      message.setReceiver = widget.mUser!;
      message.setReceiverId = widget.mUser!.objectId!;
      message.setMessageText =
          ProfanityCheck.removeAllProfaneWords(messageText);
      message.setIsMessageFile = false;
      message.setMessageType = messageType;
      message.setIsRead = false;

      if (gif != null) {
        message.setGifMessage = gif;
      }

      setState(() {
        isAnswerMessage = false;
        results.insert(0, message as dynamic);
      });

      await message.save();
      _saveList(message);

      if (_audioPath.isNotEmpty) {


        setState(() {
          _isRecording = false;
          _audioPath = "";
          _isRecording = false;
          _isPlaying = false;
          _isAudioRecordEnabled = false;
          _recordDuration = 0;

        });
      }

      NotificationsHelper.sendPush(
          widget.currentUser!, widget.mUser!, NotificationsHelper.typeChat,
          message: getMessageType(messageType, widget.currentUser!.getFullName!,
              message: messageText));
    }

  }

  // Update or Create message list
  _saveList(MessageModel messageModel) async {
    QueryBuilder<MessageListModel> queryFrom =
    QueryBuilder<MessageListModel>(MessageListModel());
    queryFrom.whereEqualTo(MessageListModel.keyListId,
        widget.currentUser!.objectId! + widget.mUser!.objectId!);

    QueryBuilder<MessageListModel> queryTo =
    QueryBuilder<MessageListModel>(MessageListModel());
    queryTo.whereEqualTo(MessageListModel.keyListId,
        widget.mUser!.objectId! + widget.currentUser!.objectId!);

    QueryBuilder<MessageListModel> queryBuilder =
    QueryBuilder.or(MessageListModel(), [queryFrom, queryTo]);

    ParseResponse parseResponse = await queryBuilder.query();

    if (parseResponse.success) {
      if (parseResponse.results != null) {
        MessageListModel messageListModel = parseResponse.results!.first;

        messageListModel.setAuthor = widget.currentUser!;
        messageListModel.setAuthorId = widget.currentUser!.objectId!;

        messageListModel.setReceiver = widget.mUser!;
        messageListModel.setReceiverId = widget.mUser!.objectId!;

        messageListModel.setMessage = messageModel;
        messageListModel.setMessageId = messageModel.objectId!;
        messageListModel.setText = messageModel.getMessageText!;
        messageListModel.setIsMessageFile = false;

        messageListModel.setMessageType = messageModel.getMessageType!;

        messageListModel.setIsRead = false;
        messageListModel.setListId =
            widget.currentUser!.objectId! + widget.mUser!.objectId!;

        messageListModel.incrementCounter = 1;
        await messageListModel.save();

        messageModel.setMessageList = messageListModel;
        messageModel.setMessageListId = messageListModel.objectId!;

        await messageModel.save();
      } else {
        MessageListModel messageListModel = MessageListModel();

        messageListModel.setAuthor = widget.currentUser!;
        messageListModel.setAuthorId = widget.currentUser!.objectId!;

        messageListModel.setReceiver = widget.mUser!;
        messageListModel.setReceiverId = widget.mUser!.objectId!;

        messageListModel.setMessage = messageModel;
        messageListModel.setMessageId = messageModel.objectId!;
        messageListModel.setText = messageModel.getMessageText!;
        messageListModel.setIsMessageFile = false;

        messageListModel.setMessageType = messageModel.getMessageType!;

        messageListModel.setListId =
            widget.currentUser!.objectId! + widget.mUser!.objectId!;
        messageListModel.setIsRead = false;

        messageListModel.incrementCounter = 1;
        await messageListModel.save();

        messageModel.setMessageList = messageListModel;
        messageModel.setMessageListId = messageListModel.objectId!;
        await messageModel.save();
      }
    }
  }

  String getMessageType(String type, String name, {String? message}) {
    if (type == MessageModel.messageTypeGif) {
      return "push_notifications.new_gif_title".tr(namedArgs: {"name": name});
    } else if (type == MessageModel.messageTypePicture) {
      return "push_notifications.new_picture_title"
          .tr(namedArgs: {"name": name});
    } else {
      return message!;
    }
  }

  Widget gifMessage(ParseFileBase? gifMessage) {
    return Column(
      children: [
        CustomContainer(
          color: kTransparentColor,
          borderRadius: 20,
          child: Column(
            children: [
              CustomContainer(
                color: kTransparentColor,
                marginTop: 5,
                marginLeft: 5,
                marginRight: 5,
                height: 160,
                width: 170,
                marginBottom: 5,
                borderRadius: 20,
                child: Lottie.network(gifMessage!.url!,
                    width: 170, height: 160, animate: true, repeat: true),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String voiceStatus(CallsModel call) {
    String response = "";

    if (!call.getAccepted! &&
        call.getAuthorId! != widget.currentUser!.objectId!) {
      response = "message_screen.missed_call".tr();
    } else if (call.getAuthorId != widget.currentUser!.objectId!) {
      response = "message_screen.out_going_call".tr();
    } else if (call.getAuthorId == widget.currentUser!.objectId!) {
      response = "message_screen.incoming_call".tr();
    }
    return response;
  }

  Widget callMessage(MessageModel messageModel, bool isMe) {
    return Column(
      children: [
        CustomContainer(
          color: kTransparentColor,
          borderRadius: 20,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomContainer(
                marginRight: 50,
                marginLeft: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Visibility(
                      visible: !messageModel.getCall!.getAccepted! &&
                          messageModel.getCall!.getAuthorId! !=
                              widget.currentUser!.objectId!,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.call_received,
                            color: Colors.white,
                          ),
                          CustomText(
                            "message_screen.missed_call".tr(),
                            color: Colors.white,
                            marginLeft: 10,
                          )
                        ],
                      ),
                    ),
                    Visibility(
                      visible: !messageModel.getCall!.getAccepted! &&
                          messageModel.getCall!.getAuthorId! ==
                              widget.currentUser!.objectId!,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.call_made,
                            color: Colors.white,
                          ),
                          CustomText(
                            "message_screen.missed_call".tr(),
                            color: Colors.white,
                            marginLeft: 10,
                          )
                        ],
                      ),
                    ),
                    Visibility(
                      visible: messageModel.getCall!.getAccepted! &&
                          messageModel.getCall!.getAuthorId ==
                              widget.currentUser!.objectId!,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.call_made,
                            color: isMe ? Colors.white : Colors.black,
                          ),
                          CustomText(
                            "message_screen.out_going_call".tr(),
                            color: Colors.white,
                            marginLeft: 10,
                          )
                        ],
                      ),
                    ),
                    Visibility(
                      visible: messageModel.getCall!.getAccepted! &&
                          messageModel.getCall!.getAuthorId !=
                              widget.currentUser!.objectId!,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.call_received,
                            color: Colors.white,
                          ),
                          CustomText(
                            "message_screen.incoming_call".tr(),
                            color: Colors.white,
                            marginLeft: 10,
                          )
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        CustomText(
                          MainHelper.getMessageTime(messageModel.createdAt!,
                              time: true),
                          marginRight: 10,
                          color: Colors.white,
                        ),
                        Visibility(
                          visible: messageModel.getCall!.getAccepted!,
                          child: CustomText(
                            messageModel.getCall!.getDuration!,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
              CustomContainer(
                colors: const [Colors.deepOrangeAccent, kPrimaryColor],
                height: 50,
                marginBottom: 5,
                marginRight: 2,
                marginTop: 5,
                borderRadius: 70,
                child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Icon(
                        messageModel.getCall!.getIsVoiceCall!
                            ? Icons.phone
                            : Icons.videocam,
                        color: Colors.white,
                        size: 25,
                      ),
                    )),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget callInfo(bool appear, IconData icon, String text) {
    return Visibility(
      visible: appear,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: Colors.red,
          ),
          CustomText(
            text,
            color: Colors.red,
            marginLeft: 10,
          )
        ],
      ),
    );
  }

  // ========================= Message Types ==============================
  Widget _otherUserPofilePicture() {
    return Padding(
      padding: const EdgeInsets.only(right: 5.0),
      child: ActionsHelper.avatarWidget(widget.mUser!, width: 35, height: 35),
    );
  }

  Widget _userPofilePicture() {
    return Padding(
      padding: const EdgeInsets.only(right: 5.0),
      child: ActionsHelper.avatarWidget(widget.currentUser!,
          width: 35, height: 35),
    );
  }

  Widget storyMessage(StoriesModel story, bool isRead, bool isMe,
      String message, UserModel author) {
    return CustomContainer(
      color: kTransparentColor,
      borderRadius: 10,
      onTap: () {},
      child: Column(
        children: [
          story.getImage != null
              ? Opacity(
            opacity: 0.5,
            child: CustomContainer(
              color: kTransparentColor,
              marginTop: 5,
              marginLeft: 5,
              marginRight: 5,
              borderWidth: 0,
              height: 150,
              width: 100,
              child: ActionsHelper.photosWidget(
                story.getImage!.saved ? story.getImage!.url : "",
                borderRadius: 10,
                fit: BoxFit.cover,
                height: 170,
                width: 100,
              ),
            ),
          )
              : Opacity(
            opacity: 0.5,
            child: CustomContainer(
              borderRadius: 10,
              height: 150,
              width: 100,
              color: MainHelper.stringToColor(story.getTextBgColors!),
              child: Padding(
                padding: const EdgeInsets.only(left: 10, right: 10),
                child: AutoSizeText(
                  story.getText!,
                  style: GoogleFonts.nunito(
                    fontSize: 20,
                    color: MainHelper.stringToColor(story.getTextColors!),
                  ),
                  minFontSize: 10,
                  stepGranularity: 5,
                  maxLines: 5,
                ),
              ),
            ),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                child: CustomContainer(
                  borderRadius: 5,
                  width: 160,
                  colors: const [Colors.deepOrangeAccent, kPrimaryColor],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        message,
                        color: Colors.white,
                        fontSize: 14,
                        textAlign: TextAlign.left,
                        marginLeft: 5,
                        marginTop: 3,
                        marginBottom: 5,
                        marginRight: 5,
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            CustomText(
                              MainHelper.getMessageTime(story.createdAt!,
                                  time: true),
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 12,
                              marginRight: 10,
                              marginLeft: 10,
                            ),
                            if (isMe)
                              Padding(
                                padding: const EdgeInsets.only(right: 3),
                                child: Icon(
                                  Icons.done_all,
                                  color: isRead ? kBlueColor1 : Colors.white,
                                  size: 15,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _pictureMessage({
    required bool isMe,
    required MessageModel chatMessage,
  }) {
    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Visibility(
          visible: !isMe,
          child: _otherUserPofilePicture(),
        ),
        Column(
          crossAxisAlignment:
          isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            CustomContainer(
              color: kTransparentColor,
              borderRadius: 5,
              onTap: () => openPicture(chatMessage.getPictureMessage!),
              child: Column(
                children: [
                  messageWithRect(
                    chatMessage: chatMessage,
                    isMe: isMe,
                    child: CustomContainer(
                      color:  chatMessage.getOriginalMessageText !=null
                          ? kPrimaryColor.withOpacity(0.5)
                          : kTransparentColor,
                      marginAll: 5.0,
                      radiusTopLeft: 5.0,
                      radiusTopRight: 5.0,
                      radiusBottomRight: 5.0,
                      radiusBottomLeft: 5.0,
                      //  height: 200,
                      width: 160,
                      marginBottom: 5,
                      child: Column(
                        children: [
                          showMessageReplayed(chatMessage),
                          ActionsHelper.photosWidget(
                              chatMessage.getPictureMessage!.saved
                                  ? chatMessage.getPictureMessage!.url
                                  : "",
                              borderRadius: 5,
                              fit: BoxFit.cover,
                              width: 200,
                              height: 200),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CustomText(
                  chatMessage.createdAt != null
                      ? MainHelper.getMessageTime(chatMessage.createdAt!,
                      time: true)
                      : "sending_".tr(),
                  color: kGrayColor,
                  fontSize: 12,
                  marginRight: 10,
                  marginLeft: 10,
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Icon(
                    chatMessage.createdAt != null
                        ? Icons.done_all
                        : Icons.access_time_outlined,
                    color: chatMessage.isRead! ? kBlueColor1 : kGrayColor,
                    size: 15,
                  ),
                ),
              ],
            )
          ],
        ),
        Visibility(
          visible: isMe,
          child: _userPofilePicture(),
        ),
      ],
    );
  }

  Widget _giftMessage({
    required bool isMe,
    required MessageModel chatMessage,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Visibility(
          visible: !isMe,
          child: _otherUserPofilePicture(),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            gifMessage(chatMessage.getGifMessage),
            CustomText(
              chatMessage.createdAt != null
                  ? MainHelper.getMessageTime(chatMessage.createdAt!,
                  time: true)
                  : "sending_".tr(),
              color: kGrayColor,
              fontSize: 12,
              marginRight: 10,
              marginLeft: 10,
            )
          ],
        ),
        Visibility(
          visible: isMe,
          child: _userPofilePicture(),
        ),
      ],
    );
  }

  Widget showMessageReplayed(MessageModel chatMessage) {
    if (chatMessage.getOriginalMessageType == MessageModel.messageTypeText) {
      return Visibility(
        visible: chatMessage.getOriginalMessageText != null,
        child: CustomContainer(
          marginAll: 5.0,
          radiusTopLeft: 5.0,
          radiusTopRight: 5.0,
          radiusBottomRight: 5.0,
          radiusBottomLeft: 5.0,
          color: kColorsGrey,
          child: CustomText(
            chatMessage.getOriginalMessageText ?? '',
            marginBottom: 10,
            marginTop: 10,
            color: kContentColorDarkTheme,
            marginLeft: 10,
            marginRight: 10,
            fontSize: 14,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            softWrap: true,
          ),
        ),
      );
    } else if (chatMessage.getOriginalMessageType ==
        MessageModel.messageTypePicture) {
      return CustomContainer(
        marginAll: 5.0,
        radiusTopLeft: 5.0,
        radiusTopRight: 5.0,
        radiusBottomRight: 5.0,
        radiusBottomLeft: 5.0,
        color: kColorsGrey,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                CustomText(
                  nameOrYou(chatMessage),
                ),
                const CustomText('Foto'),
              ],
            ),
            Visibility(
              visible: chatMessage.getOriginalMessageImage != null,
              child: CustomContainer(
                color: kTransparentColor,
                // marginTop: 5,
                marginLeft: 5,
                marginRight: 5,
                height: 50,
                width: 50,
                marginBottom: 5,
                child: ActionsHelper.photosWidget(
                    chatMessage.getOriginalMessageImage!.saved
                        ? chatMessage.getOriginalMessageImage!.url
                        : "",
                    borderRadius: 5,
                    fit: BoxFit.cover,
                    width: 200,
                    height: 200),
              ),
            ),
          ],
        ),
      );
    } else if (chatMessage.getOriginalMessageType ==
        MessageModel.messageTypeAudio) {
      return CustomContainer(
        marginAll: 5.0,
        radiusTopLeft: 5.0,
        radiusTopRight: 5.0,
        radiusBottomRight: 5.0,
        radiusBottomLeft: 5.0,
        color: kColorsGrey,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  nameOrYou(chatMessage),
                  color: kPrimaryColor,
                ),
                const CustomText(
                  'Message de Voz',
                  fontSize: 10,
                ),
              ],
            ),
            Visibility(
              visible: chatMessage.getOriginalMessageImage != null,
              child: const CustomContainer(
                color: kTransparentColor,
                // marginTop: 5,
                marginLeft: 5,
                marginRight: 5,
                height: 50,
                width: 50,
                marginBottom: 5,
                child: CustomContainer(),
              ),
            ),
          ],
        ),
      );
    } else {
      return const CustomContainer(
        height: 0,
        width: 0,
      );
    }
  }

  Widget showAudio({required MessageModel chatMessage,required bool isMe,required AudioPlayer audioPlayer,}){
    return Row(
      mainAxisAlignment: isMe
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      children: [
        Visibility(
          visible: !isMe,
          child: _otherUserPofilePicture(),
        ),
        ContainerCorner(
          color: isMe ? kPrimaryColor : Colors.white,
          borderRadius: 30,
          width: size.width * 0.6,
          marginRight: 6,
          marginLeft: 6,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(width:10),
              GestureDetector(
                onTap: !_isPlaying
                    ? !_isPaused ? () => _playAudio(chatMessage) : () => _resumeAudio()
                    : () => _pauseAudio(),
                child: Icon(currentAudioId == chatMessage.objectId
                    ?  !_isPlaying ? Icons.play_arrow : Icons.pause
                  : Icons.play_arrow,
                  color: isMe ? kContentColorDarkTheme : kPrimaryColor,
                  size: 30,
                ),
              ),
              Expanded(
                child: Slider(
                  value:currentAudioId == chatMessage.objectId
                      ?_currentPosition:0,
                  max: _totalDuration,
                  activeColor: isMe ? kContentColorDarkTheme : kPrimaryColor,
                  thumbColor: isMe ? kContentColorDarkTheme : kPrimaryColor,
                  onChanged: (value){
                    setState(() {



                      _currentPosition = value;



                    });

                    audioPlayer.seek(Duration(seconds: value.toInt()));
                  },
                ),
              ),
            ],
          ),
        ),
        Visibility(
          visible: isMe,
          child: _userPofilePicture(),
        ),
      ],
    );

  }

  Widget _audioMessageWithEmoji(
      {required Widget child,
        required bool isMe,
        required MessageModel chatMessage}) {
    return CustomContainer(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:
        isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: GestureDetector(
              child: Column(
                crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  messageWithRect(
                      chatMessage: chatMessage, isMe: isMe, child: child),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _textMessage({
    required bool isMe,
    required MessageModel chatMessage,
  }) {
    return CustomContainer(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:
        isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Visibility(
            visible: !isMe,
            child: _otherUserPofilePicture(),
          ),
          Expanded(
            child: GestureDetector(
              child: Column(
                crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  messageWithRect(
                    chatMessage: chatMessage,
                    isMe: isMe,
                    child: Flexible(
                      child: CustomContainer(
                        radiusTopLeft: 10,
                        radiusTopRight: 10,
                        radiusBottomRight: isMe ? 0 : 10,
                        radiusBottomLeft: isMe ? 10 : 0,
                        marginRight: isMe ? 5 : size.width * 0.25,
                        marginLeft: isMe ? size.width * 0.3 : 5,
                        color: isMe
                            ? kPrimaryColor.withOpacity(0.5)
                            : kContentColorDarkTheme.withOpacity(0.2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            showMessageReplayed(chatMessage),
                            CustomText(
                              chatMessage.getMessageText! ?? '',
                              marginBottom: 10,
                              marginTop: 10,
                              color: kContentColorDarkTheme,
                              marginLeft: 10,
                              marginRight: 10,
                              fontSize: 14,
                              softWrap: true,
                            ),

                          ],
                        ),
                      ),
                    ),
                  ),
                  CustomText(
                    chatMessage.createdAt != null
                        ? MainHelper.getMessageTime(chatMessage.createdAt!,
                        time: true)
                        : "sending_".tr(),
                    color: kGrayColor,
                    fontSize: 12,
                    marginRight: 10,
                    marginLeft: 10,
                    marginBottom: 5,
                    marginTop: 5,
                  ),
                ],
              ),
            ),
          ),
          Visibility(
            visible: isMe,
            child: _userPofilePicture(),
          ),
        ],
      ),
    );
  }

  Widget _callMessage({
    required bool isMe,
    required MessageModel chatMessage,
  }) {
    return CustomContainer(
      radiusBottomLeft: 10,
      radiusTopLeft: 10,
      radiusTopRight: 10,
      marginTop: 10,
      marginBottom: 10,
      color: kPrimaryColor,
      child: callMessage(chatMessage, isMe),
    );
  }

  _showMessagePictureBottomSheet(ParseFileBase picture) {
    return GestureDetector(
      onTap: () {}, //() => Navigator.of(context).pop(),
      child: Container(
        color: const Color.fromRGBO(0, 0, 0, 0.005),
        child: DraggableScrollableSheet(
          initialChildSize: 1.0,
          minChildSize: 0.1,
          maxChildSize: 1.0,
          builder: (_, controller) {
            return StatefulBuilder(builder: (context, setState) {
              return Stack(
                children: [
                  CustomContainer(
                    color: Colors.black,
                    width: size.width,
                    height: size.height,
                    child: CustomContainer(
                      color: kTransparentColor,
                      height: MediaQuery.of(context).size.height - 200,
                      child: ActionsHelper.photosWidget(picture.url,
                          borderRadius: 5, fit: BoxFit.contain),
                    ),
                  ),
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: EdgeInsets.only(top: size.height * 0.05),
                      child: IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 25,
                          )),
                    ),
                  ),
                ],
              );
            });
          },
        ),
      ),
    );
  }

  // ======================================================================
  Widget _myMessage({
    required MessageModel chatMessage,
  }) {
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.only(right: 6.0),
        child: Column(
          children: [
            if (chatMessage.getMessageType == MessageModel.messageStoryReply)
              storyMessage(
                  chatMessage.getStoryReplied!,
                  chatMessage.isRead ?? false,
                  true,
                  chatMessage.getMessageText!,
                  chatMessage.getReceiver!),
            if (chatMessage.getMessageType == MessageModel.messageTypeCall)
              _callMessage(
                chatMessage: chatMessage,
                isMe: true,
              ),
            if (chatMessage.getMessageType == MessageModel.messageTypeText)
              _textMessage(
                chatMessage: chatMessage,
                isMe: true,
              ),
            if (chatMessage.getMessageType == MessageModel.messageTypeGif)
              _giftMessage(
                chatMessage: chatMessage,
                isMe: true,
              ),
            if (chatMessage.getMessageType == MessageModel.messageTypePicture)
              _pictureMessage(
                chatMessage: chatMessage,
                isMe: true,
              ),
            if (chatMessage.getMessageType == MessageModel.messageTypeAudio)
              _audioMessageWithEmoji(
                  child: showAudio(
                    chatMessage: chatMessage,
                    isMe: true,
                    audioPlayer: audioPlayer,
                  ),
                  isMe: true,
                  chatMessage: chatMessage),
          ],
        ),
      ),
    );
  }

  Widget _otherUserMessage({
    required MessageModel chatMessage,
  }) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (chatMessage.getMessageType == MessageModel.messageStoryReply)
            storyMessage(
                chatMessage.getStoryReplied!,
                chatMessage.isRead ?? false,
                false,
                chatMessage.getMessageText!,
                chatMessage.getReceiver!),
          if (chatMessage.getMessageType == MessageModel.messageTypeCall)
            _callMessage(
              chatMessage: chatMessage,
              isMe: false,
            ),
          if (chatMessage.getMessageType == MessageModel.messageTypeText)
            _textMessage(
              chatMessage: chatMessage,
              isMe: false,
            ),
          if (chatMessage.getMessageType == MessageModel.messageTypeGif)
            _giftMessage(
              chatMessage: chatMessage,
              isMe: false,
            ),
          if (chatMessage.getMessageType == MessageModel.messageTypePicture)
            _pictureMessage(
              chatMessage: chatMessage,
              isMe: false,
            ),
          if (chatMessage.getMessageType == MessageModel.messageTypeAudio)
            _audioMessageWithEmoji(
                child: showAudio(
                  chatMessage: chatMessage,
                  isMe: false,
                  audioPlayer: audioPlayer,
                ),
                isMe: false,
                chatMessage: chatMessage)
        ],
      ),
    );
  }
}
