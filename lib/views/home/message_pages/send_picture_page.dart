// ignore_for_file: use_build_context_synchronously, must_be_immutable

import 'dart:io';

import 'package:camera/camera.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_compression_flutter/image_compression_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import '../../../models/GroupMessageModel.dart';
import '../../../models/MessageListModel.dart';
import '../../../models/MessageModel.dart';
import '../../../models/UserModel.dart';
import '../../../utilities/edition_files_pages/crop_image_page.dart';
import '../../../utilities/helper_classes/actions_helper.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../utilities/helper_classes/notifications_helper.dart';
import '../../../utilities/main_utilities/colors.dart';
import '../../../widgets/camera_buttons.dart';
import '../../../widgets/components_widgets/custom_container.dart';


class SendPicturePage extends StatefulWidget {
  final UserModel? currentUser, mUser;
  CameraController? controller;
  MessageModel?  selectedMessage;
  bool?  isAnswerMessage;
  MessageGroupModel? groupModel;

  SendPicturePage(
      {Key? key, this.mUser, this.groupModel, this.currentUser, this.controller,this.selectedMessage,this.isAnswerMessage})
      : super(key: key);
  static String route = "/message/send_picture";

  @override
  State<SendPicturePage> createState() => _SendPicturePageState();
}

class _SendPicturePageState extends State<SendPicturePage> {
  get size => MediaQuery.of(context).size;

  List<CameraDescription>? cameras; //list out the camera available
  XFile? image; //for captured image

  String uploadPhoto = "";
  ParseFileBase? parseFile;
  String uploadedPic = "";
  TextEditingController storyCaptionController = TextEditingController();

  bool visibleKeyBoard = false;

  int currentCameraIndex = 0;

  @override
  void initState() {
    storyCaptionController = TextEditingController();
    setState(() {});
    super.initState();
  }

  @override
  void dispose() {
    storyCaptionController.dispose();
    super.dispose();
  }

  _switchCamera() async {
    cameras = await availableCameras();
    if(cameras != null && cameras!.length > 1) {
      if (kDebugMode) {
        print(cameras);
      }
      widget.controller = CameraController(
          cameras![currentCameraIndex == 0 ? 1 : 0], ResolutionPreset.max);

      widget.controller!.initialize().then((_) {
        if (!mounted) {
          return;
        }
        setState(() {});
      });

      currentCameraIndex = currentCameraIndex == 0 ? 1 : 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kTransparentColor,
      body: _body(),
    );
  }

  Widget _body() {
    var size = MediaQuery.of(context).size;

    if (widget.controller != null) {
      return CustomContainer(
          borderWidth: 0,
          child: Stack(children: [
            Center(
              child: CustomContainer(
                  width: size.width,
                  child: AspectRatio(
                    aspectRatio: 9/16,
                    child: CameraPreview(
                        widget.controller!
                    ),
                  )
              ),
            ),
            CustomContainer(
              onTap: () => MainHelper.goBackToPreviousPage(context),
              width: size.width / 15,
              height: size.width / 15,
              marginTop: size.height / 15,
              marginLeft: 10,
              borderRadius: 50,
              child: Center(
                child: Icon(MainHelper.isIOSPlatform()
                    ? Icons.arrow_back_ios
                    : Icons.arrow_back,
                  color:Colors.white,
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: CameraButtons(
                onCameraSwitch: () => _switchCamera(),
                onCapture: () async {
                  try {
                    if (widget.controller != null) {
                      //check if controller is not null
                      if (widget.controller!.value.isInitialized) {
                        //check if controller is initialized
                        image = await widget.controller!
                            .takePicture(); //capture image
                        setState(() {
                          //update UI
                        });
                        if (image != null) {
                          cropPhoto(image: image!.path);
                        }
                      }
                    }
                  } catch (e) {
                    e.toString(); //show error
                  }
                },
                onPickFromGallery: () => _choosePhoto(),
              ),
            ),
          ]));
    } else {
      return Scaffold(
          backgroundColor: kPrimaryColorDark,
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            leading: const BackButton(
              color: kContentColorDarkTheme,
            ),
            backgroundColor: kTransparentColor,
            centerTitle: true,
          ),
          body: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: ActionsHelper.pageWithoutContent(
                  context: context,
                  message: 'reels_page.camera_off'.tr(),
                  textColor: kContentColorDarkTheme,
                  textSize: size.width / 25,
                  buttonText: "message_screen.upload_image".tr(),
                  onButtonPress: () => _choosePhoto(),
                  buttonHeight: size.width / 9,
                  buttonWidth: size.width * 0.77,
                  enabledButton: true,
                  icon:Icons.no_photography_outlined,
                  iconSize: 50,
                  imageColor: kContentColorDarkTheme,
                ),
              ),

            ],
          ));
    }
  }

  _choosePhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      cropPhoto(image: image.path);
    } else {
      MainHelper.showAppNotificationAdvanced(
        context: context,
        title: "crop_image_scree.cancelled_by_user".tr(),
        message: "crop_image_scree.image_not_selected".tr(),
      );
    }
  }

  void compressImage(Future<ImageFile> image) {
    MainHelper.showLoadingDialogWithText(context,
        description: "crop_image_scree.optimizing_image".tr());

    image.then((value) {
      Future.delayed(const Duration(seconds: 1), () async {
        var result = await MainHelper.compressImage(value,
            quality: value.sizeInBytes >= 1000000 ? 30 : 50);

        if (result != null) {
          MainHelper.hideLoadingDialog(context);
          MainHelper.showLoadingDialogWithText(context,
              description: "crop_image_scree.optimizing_image_uploading".tr());
          uploadFile(result);
        } else {
          MainHelper.hideLoadingDialog(context);

          MainHelper.showAppNotificationAdvanced(
            context: context,
            title: "crop_image_scree.cancelled_by_user".tr(),
            message: "crop_image_scree.image_not_cropped_error".tr(),
          );
        }
      });
    }).onError((error, stackTrace) {
      MainHelper.showAppNotificationAdvanced(
        context: context,
        title: "error".tr(),
        message: "try_again_later".tr(),
      );
    });
  }

  void cropPhoto({dynamic image}) async {
    MainHelper.showLoadingDialog(context);

    var result = await MainHelper.goToNavigatorScreenForResult(
        context,
        CropImagePage(
          pathOrBytes: image,
          aspectRatio: CropImagePage.aspectRatioSquare,
        ),
        route: CropImagePage.route);

    if (result != null) {
      XFile? xFile =
      MainHelper.isWebPlatform() ? XFile.fromData(result) : XFile(result);

      MainHelper.hideLoadingDialog(context);
      compressImage(xFile.asImageFile);
    } else {
      MainHelper.hideLoadingDialog(context);
      MainHelper.showAppNotificationAdvanced(
        context: context,
        title: "crop_image_scree.cancelled_by_user".tr(),
        message: "crop_image_scree.image_not_cropped_error".tr(),
      );
    }
  }

  uploadFile(ImageFile imageFile) async {
    setState(() {
      if (imageFile.filePath.isNotEmpty) {
        parseFile = ParseFile(File(imageFile.filePath), name: "avatar.jpg");
      } else {
        parseFile = ParseWebFile(imageFile.rawBytes, name: "avatar.jpg");
      }
    });

    ParseResponse parseResponse = await parseFile!.save();

    if (parseResponse.success) {
      if (parseResponse.results!.isNotEmpty) {
        MainHelper.hideLoadingDialog(context);
      //  preparePhoto(parseResponse.results![0]["url"]);
        _saveMessage();
      }
    } else {
      MainHelper.hideLoadingDialog(context);
      return;
    }
  }

  preparePhoto(String imageURL) {
    var size = MediaQuery.of(context).size;

    return showDialog(
        context: context,
        builder: (context) {
          return GestureDetector(
            onTap: () => MainHelper.removeFocusOnTextField(context),
            child: StatefulBuilder(
              builder: (context, setState) {
                return CustomContainer(
                  onTap: () => MainHelper.removeFocusOnTextField(context),
                  color: kTransparentColor,
                  borderWidth: 0,
                  width: size.width,
                  height: size.height,
                  child: Scaffold(
                    extendBodyBehindAppBar: true,
                    backgroundColor: kTransparentColor,
                    appBar: AppBar(
                      backgroundColor: kTransparentColor,
                      automaticallyImplyLeading: false,
                      leading: TextButton(
                          onPressed: () =>
                              MainHelper.goBackToPreviousPage(context),
                          child: const Icon(
                            Icons.close,
                            size: 25,
                            color: Colors.white,
                          )),
                      actions:[
                        CustomContainer(
                          onTap: () {
                            _saveMessage();
                          },
                          color: kTransparentColor,
                          marginAll: 5,
                          height: 35,
                          width: 35,
                          child: const Center(
                            child: Icon(
                              Icons.check,
                              color: kContentColorDarkTheme,
                            ),
                          ),
                        )
                      ],
                    ),
                    body: SingleChildScrollView(
                      child: Stack(
                        children: [
                          CustomContainer(
                            borderWidth: 0,
                            height: size.height,
                            width: size.width,
                            color: Colors.black,
                            onTap: () =>
                                MainHelper.removeFocusOnTextField(context),
                          ),
                          CustomContainer(
                            onTap: () =>
                                MainHelper.removeFocusOnTextField(context),
                            height: size.height,
                            width: size.width,
                            child: ActionsHelper.photosWidget(imageURL,
                                borderRadius: 0, fit: BoxFit.contain),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        });
  }

  // Save the message
  _saveMessage() async {
    MainHelper.appLoading();

    MessageModel message = MessageModel();

    message.setAuthor = widget.currentUser!;
    message.setAuthorId = widget.currentUser!.objectId!;
    message.setPictureMessage = parseFile!;

    if(widget.mUser != null){
      message.setReceiver = widget.mUser!;
      message.setReceiverId = widget.mUser!.objectId!;


    }

    if(widget.groupModel != null){
      message.setGroupReceiver = widget.groupModel!;
      message.setGroupReceiverId = widget.groupModel!.objectId!;
      message.setReceiverId = widget.groupModel!.objectId!;
    }


   if(widget.mUser != null){
     if (widget.isAnswerMessage!) {

       if (widget.selectedMessage!.getMessageType == MessageModel.messageTypeText) {
         message.setIsReply = true;
         message.setOriginalMessageType = MessageModel.messageTypeText;
         message.setOriginalMessageText = widget.selectedMessage!.getMessageText!;
       }

       if (widget.selectedMessage!.getMessageType == MessageModel.messageTypePicture) {
         message.setIsReply = true;
         message.setOriginalMessageType = MessageModel.messageTypePicture;
         message.setOriginalMessageImage = widget.selectedMessage!.getPictureMessage!;
       }

       if (widget.selectedMessage!.getMessageType == MessageModel.messageTypeAudio) {
         message.setIsReply = true;
         message.setOriginalMessageType = MessageModel.messageTypeAudio;
         message.setOriginalMessageAudio =  "Audio";
       }
     }
     message.setMessageText = MessageModel.messageTypePicture;
     message.setMessageType = MessageModel.messageTypePicture;

    }else{

     if (widget.isAnswerMessage!) {

       if (widget.selectedMessage!.getMessageType == MessageModel.textMessageForGroup) {
         message.setIsReply = true;
         message.setOriginalMessageType = MessageModel.textMessageForGroup;
         message.setOriginalMessageText = widget.selectedMessage!.getMessageText!;
       }

       if (widget.selectedMessage!.getMessageType == MessageModel.pictureMessageForGroup) {
         message.setIsReply = true;
         message.setOriginalMessageType = MessageModel.pictureMessageForGroup;
         message.setOriginalMessageImage = widget.selectedMessage!.getPictureMessage!;
       }

       if (widget.selectedMessage!.getMessageType == MessageModel.audioMessageForGroup) {
         message.setIsReply = true;
         message.setOriginalMessageType = MessageModel.audioMessageForGroup;
         message.setOriginalMessageAudio = "Audio";
       }
     }


     message.setMessageText = MessageModel.pictureMessageForGroup;
     message.setMessageType = MessageModel.pictureMessageForGroup;
     message.setMemberIDs = widget.groupModel!.getMembersIDs!;

   }

    message.setIsMessageFile = false;

    message.setIsRead = false;
    ParseResponse response = await message.save();


    if (response.success) {
      _saveList(message);

      if(widget.mUser != null){
        NotificationsHelper.sendPush(
            widget.currentUser!, widget.mUser!, NotificationsHelper.typeChat,
            message: "push_notifications.new_picture_title"
                .tr(namedArgs: {"name": widget.currentUser!.getFullName!}));
      }else{
        NotificationsHelper.sendPush(
            widget.currentUser!,  widget.currentUser!, NotificationsHelper.typeChat,
            message: "push_notifications.new_picture_title"
                .tr(namedArgs: {"name": widget.currentUser!.getFullName!}));
      }


    } else {}

    MainHelper.goBackToPreviousPage(context);

  }

  // Update or Create message list
  _saveList(MessageModel messageModel) async {
    QueryBuilder<MessageListModel> queryFrom =
    QueryBuilder<MessageListModel>(MessageListModel());

    if(widget.groupModel != null) {
      queryFrom.whereEqualTo(MessageListModel.keyListId,
          widget.currentUser!.objectId! +   widget.groupModel!.objectId!);
      QueryBuilder<MessageListModel> queryTo =
      QueryBuilder<MessageListModel>(MessageListModel());
      queryTo.whereEqualTo(MessageListModel.keyListId,
          widget.groupModel!.objectId! + widget.currentUser!.objectId!);

    }else{
      queryFrom.whereEqualTo(MessageListModel.keyListId,
          widget.currentUser!.objectId! + widget.mUser!.objectId!);
      QueryBuilder<MessageListModel> queryTo =
      QueryBuilder<MessageListModel>(MessageListModel());
      queryTo.whereEqualTo(MessageListModel.keyListId,
          widget.mUser!.objectId! + widget.currentUser!.objectId!);

    }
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

        if(widget.groupModel != null){
          messageListModel.setGroupReceiver = widget.groupModel!;
          messageListModel.setGroupReceiverId = widget.groupModel!.objectId!;
          messageListModel.setReceiverId = widget.currentUser!.objectId! + widget.groupModel!.objectId!;
        }else{
          messageListModel.setReceiver = widget.mUser!;
          messageListModel.setReceiverId = widget.mUser!.objectId!;
          messageListModel.setListId = widget.currentUser!.objectId! + widget.mUser!.objectId!;
        }



        messageListModel.setMessage = messageModel;
        messageListModel.setMessageId = messageModel.objectId!;
        messageListModel.setText = messageModel.getMessageText!;
        messageListModel.setIsMessageFile = false;

        messageListModel.setMessageType = messageModel.getMessageType!;

        messageListModel.setIsRead = false;


        messageListModel.incrementCounter = 1;
        await messageListModel.save();

        messageModel.setMessageList = messageListModel;
        messageModel.setMessageListId = messageListModel.objectId!;

        await messageModel.save();
      } else {
        MessageListModel messageListModel = MessageListModel();

        messageListModel.setAuthor = widget.currentUser!;
        messageListModel.setAuthorId = widget.currentUser!.objectId!;



        if(widget.groupModel != null){
          messageListModel.setGroupReceiver = widget.groupModel!;
          messageListModel.setGroupReceiverId = widget.groupModel!.objectId!;
          messageListModel.setReceiverId = widget.currentUser!.objectId! + widget.groupModel!.objectId!;
        }else{
          messageListModel.setReceiver = widget.mUser!;
          messageListModel.setReceiverId = widget.mUser!.objectId!;
          messageListModel.setListId = widget.currentUser!.objectId! + widget.mUser!.objectId!;
        }

        messageListModel.setMessage = messageModel;
        messageListModel.setMessageId = messageModel.objectId!;
        messageListModel.setText = messageModel.getMessageText!;
        messageListModel.setIsMessageFile = false;

        messageListModel.setMessageType = messageModel.getMessageType!;

        messageListModel.setIsRead = false;

        messageListModel.incrementCounter = 1;
        await messageListModel.save();

        messageModel.setMessageList = messageListModel;
        messageModel.setMessageListId = messageListModel.objectId!;
        await messageModel.save();
      }

      MainHelper.goBackToPreviousPage(context);
      MainHelper.goBackToPreviousPage(context);
    }
  }

  Widget btnActions() {
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      actionButton(Icons.photo, () => _choosePhoto(),),
      actionButton(Icons.camera, () async {
        try {
          if (widget.controller != null) {
            //check if controller is not null
            if (widget.controller!.value.isInitialized) {
              //check if controller is initialized
              image = await widget.controller!
                  .takePicture(); //capture image
              setState(() {
                //update UI
              });
              if (image != null) {
                cropPhoto(image: image!.path);
              }
            }
          }
        } catch (e) {
          e.toString(); //show error
        }
      },),
      actionButton(Icons.switch_camera, () async {
        _switchCamera();
      }),
    ]
    );
  }

  Widget actionButton(IconData icon, VoidCallback action) {
    return CustomContainer(
      onTap: action,
      width:size.width/8,
      height:size.width/8,
      marginLeft: 10,
      marginRight: 10,
      marginTop:16,
      marginBottom:16,
      color: kButtonTextColor,
      borderRadius: 50,
      child: Center(
        child: Icon(icon, size: size.width/15,color: kContentColorDarkTheme,),
      ),
    );
  }

}
