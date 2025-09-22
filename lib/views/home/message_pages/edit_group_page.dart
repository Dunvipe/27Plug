// ignore_for_file: must_be_immutable, use_build_context_synchronously
import 'dart:io';
import 'dart:ui';
import 'package:challenge/widgets/custom_widgets/input_text_field.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:media_picker_widget/media_picker_widget.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import '../../../models/GroupMessageModel.dart';
import '../../../models/MessageListModel.dart';
import '../../../models/MessageModel.dart';
import '../../../models/UserModel.dart';
import '../../../utilities/helper_classes/actions_helper.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../utilities/main_utilities/colors.dart';
import '../../../utilities/main_utilities/size.dart';
import '../../../widgets/components_widgets/custom_container.dart';
import '../../../widgets/components_widgets/custom_text.dart';
import '../../../widgets/top_rouded_container.dart';


class EditGroupPage extends StatefulWidget {
  UserModel? currentUser;
  MessageGroupModel? messageGroup;

  static const String route = "/chat/editGroup";

  EditGroupPage({
    this.currentUser,
    this.messageGroup,
    Key? key
  }) : super(key: key);

  @override
  State<EditGroupPage> createState() => _EditGroupPageState();
}

class _EditGroupPageState extends State<EditGroupPage> {
  get size => MediaQuery.of(context).size;

  TextEditingController groupNameController = TextEditingController();
  TextEditingController groupDescriptionController = TextEditingController();

  List<Media> mediaList = [];
  dynamic imagePath = [];

  _getGroupInfo(){
    groupNameController.text = widget.messageGroup!.getGroupName!;
    groupDescriptionController.text = widget.messageGroup!.getGroupDescricion!;
  }

  @override
  void dispose() {
    groupNameController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    _getGroupInfo();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return _addGroupNameAndCoverPage();
  }

  Widget _page({
    Function()? backButtonAction,
    required String pageTitle,
    List<Widget>? actions,
    Widget? body,
    FloatingActionButton? actionButton,
  }){
    return GestureDetector(
      onTap: () => MainHelper.removeFocusOnTextField(context),
      child: Scaffold(
        backgroundColor: kTransparentColor,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          centerTitle: MainHelper.isIOSPlatform() ? true : false,
          backgroundColor: kTransparentColor,
          automaticallyImplyLeading: false,
          leading: BackButton(
            color: kContentAboveRounderContainerColor,
            onPressed: backButtonAction
                ?? () => MainHelper.goBackToPreviousPage(context),
          ),
          title: CustomText(
            pageTitle,
            color: kContentAboveRounderContainerColor,
          ),
          actions: actions,
        ),
        floatingActionButton: actionButton,
        body: body,
      ),
    );
  }

  FloatingActionButton _pageActionButton({
    Widget? child,
    Function()? onPressed,
    Color? backgroundColor,
    required String heroTag,
  }){
    return FloatingActionButton(
      heroTag: heroTag,
      onPressed: onPressed ?? (){},
      backgroundColor: kTransparentColor,
      child: CustomContainer(
        borderRadius: kDefaultAppRadius,
        width: double.infinity,
        height: double.infinity,
        color: backgroundColor ?? kPrimaryColor,
        child: child ?? const Icon(
          Icons.arrow_forward,
          color: kContentColorLightTheme,
        ),
      )
    );
  }

  // ================ First page ===============
  Widget _addGroupNameAndCoverPage(){
    return _page(
      pageTitle: "group_creation.edit_group".tr(),
      actionButton: _pageActionButton(
            heroTag: "btn1",
            onPressed: () => _validateName(),
            child: const Icon(
              Icons.check,
              color: kContentColorDarkTheme,
            ),),
      body: _addGroupInfo(),
    );
  }

  Widget _addGroupInfo() {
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
          child: CustomContainer(
            borderWidth: 0,
            child: Column(
              children: [
                Flexible(
                  child: TopRoundedContainer(
                    marginTopEnabled: false,
                    child: CustomContainer(
                      width: size.width,
                      child: Padding(
                        padding: EdgeInsets.only(
                            left: size.width / 23, right: size.width / 23),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _groupPhoto(),
                            InputTextField(
                              controller: groupNameController,
                              hintText: "group_creation.group_name_hint".tr(),
                              labelText: "group_creation.group_name_hint".tr(),
                            ),
                            const SizedBox(height: 10,),
                            InputTextField(
                              controller: groupDescriptionController,
                              hintText: "group_creation.group_description_hint".tr(),
                              labelText: "group_creation.group_description_hint".tr(),
                              labelStyle: GoogleFonts.azeretMono(
                                color: kContentColorDarkTheme,
                              ),
                              hintStyle: GoogleFonts.azeretMono(
                                color: kContentColorDarkTheme,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _groupPhoto(){
    return Center(
      child: Stack(
        children: [
          if(imagePath.isEmpty)
            if(widget.messageGroup!.getGroupCover == null)
              CustomContainer(
                onTap: () => _pickImageFromDevice(context),
                width: 100,
                height: 100,
                borderRadius: 50,
                color: MainHelper.getColorStandard().withOpacity(0.1),
                marginTop: 20,
                child: const Center(
                    child: Icon(
                    Icons.camera_alt,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
            if(widget.messageGroup!.getGroupCover != null)
              CustomContainer(
                marginTop: 20,
                borderWidth: 0,
                child: ActionsHelper.groupCover(widget.messageGroup!,
                    width: 100,height: 100),
              ),
              _imageOverlay(),
          if(imagePath.isNotEmpty)
            _newPicture(),
            _imageOverlay(),
        ],
      ),
    );
  }

  Widget _newPicture(){
    return CustomContainer(
      width: 100,
      height: 100,
      borderRadius: 50,
      color: MainHelper.getColorStandard().withOpacity(0.1),
      marginTop: 20,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(50.0),
        child: Image.file(File(imagePath),
          height: size.height * 0.18,
          width: size.width * 0.26,
          fit: BoxFit.cover,),
      ),
    );
  }

  Widget _imageOverlay(){
    return CustomContainer(
      onTap: () => _pickImageFromDevice(context),
      width: 100,
      height: 100,
      borderRadius: 50,
      color: MainHelper.getColorStandard().withOpacity(0.1),
      marginTop: 20,
      child: const Center(
        child: Icon(
          Icons.camera_alt,
          color: Colors.white,
          size: 30,
        ),
      ),
    );
  }

  _validateName(){
    if(groupNameController.text.trim().isEmpty){
      MainHelper.showAppNotificationAdvanced(
        context: context,
        title: "group_creation.empty_group_name_title".tr(),
        message: "group_creation.empty_group_name_message".tr(),
        isError:true,
      );
    } else {
      _updateGroup();
    }
  }

  _updateGroup() async {
    MainHelper.showLoadingDialog(context);

    late File image;
    bool sendMessage = widget.messageGroup!.getGroupName
        != groupNameController.text.trim();

    widget.messageGroup!.setGroupName = groupNameController.text.trim();
    widget.messageGroup!.setGroupDescricion =
        groupDescriptionController.text.trim();

    if (imagePath.isNotEmpty) {
      image = File(imagePath);
      widget.messageGroup!.setGroupCover = ParseFile(image, name: "group_cover.png");
    }

    ParseResponse response = await widget.messageGroup!.save();

    if (response.success) {
      if(sendMessage){
        _saveMessage();
      }else{
        MainHelper.goBackToPreviousPage(context);
        MainHelper.goBackToPreviousPage(context);
      }
    } else {
      MainHelper.hideLoadingDialog(context);
      MainHelper.showAppNotificationAdvanced(
        title: "group_creation.update_error_title".tr(),
        message: "group_creation.update_error_explain".tr(),
        context: context,
        isError: true,
      );
    }
  }

  // ================== Save the message ==============
  _saveMessage() async {
    MessageModel message = MessageModel();

    message.setMemberIDs = widget.messageGroup!.getMembersIDs!;

    message.setAuthor = widget.currentUser!;
    message.setAuthorId = widget.currentUser!.objectId!;

    message.setGroupReceiver = widget.messageGroup!;
    message.setGroupReceiverId = widget.messageGroup!.objectId!;

    message.setReceiverId = widget.messageGroup!.objectId!;

    message.setMessageText = "group_creation.group_updated_msg".tr(
        namedArgs: {"newName":groupNameController.text.trim()}
    );

    message.setIsMessageFile = false;

    message.setMessageType = MessageModel.messageGroupNotify;

    message.setIsRead = false;

    await message.save();

    _saveList(message);
  }

  _saveList(MessageModel message) async {
    QueryBuilder<MessageListModel> queryFrom =
                          QueryBuilder<MessageListModel>(MessageListModel());

    queryFrom.whereEqualTo(
        MessageListModel.keyGroupReceiverId, widget.messageGroup!.objectId);

    ParseResponse response = await queryFrom.query();

    if(response.success && response.results != null){
      MessageListModel messageList = response.results!.first;

      messageList.setMemberIDs = widget.messageGroup!.getMembersIDs!;

      messageList.setAuthor = message.getAuthor!;
      messageList.setAuthorId = message.getAuthorId!;

      messageList.setGroupReceiver = widget.messageGroup!;
      messageList.setReceiverId = widget.messageGroup!.objectId!;
      messageList.setGroupReceiverId = widget.messageGroup!.objectId!;

      messageList.setMessage = message;
      messageList.setMessageId = message.objectId!;
      messageList.setText = message.getMessageText!;
      messageList.setIsMessageFile = false;

      messageList.setMessageType = MessageModel.messageGroupNotify;

      messageList.setIsRead = false;

      messageList.incrementCounter = 1;
      await messageList.save();

      message.setMessageList = messageList;
      message.setMessageListId = messageList.objectId!;

      ParseResponse parseResponse = await message.save();

      if(parseResponse.success){
        MainHelper.goBackToPreviousPage(context);
        MainHelper.goBackToPreviousPage(context);
      }

    }else{
      MainHelper.goBackToPreviousPage(context);
      MainHelper.goBackToPreviousPage(context);
    }

  }


  // ============== Image picker method ===============
  void _pickImageFromDevice(BuildContext context) {
    showModalBottomSheet(
        context: context,
        builder: (context) {
          return MediaPicker(
            mediaList: mediaList,
            onPicked: (selectedList) {
              Navigator.pop(context);
              cropPhoto(selectedList.first.file!.path,true);
            },
            onCancel: () => Navigator.pop(context),
            mediaCount: MediaCount.single,
            mediaType: MediaType.image,
            decoration: PickerDecoration(
              actionBarPosition: ActionBarPosition.top,
              cancelIcon: const Icon(Icons.close),
              blurStrength: 2,
              completeText: 'upload'.tr(),
              loadingWidget: MainHelper.appLoading(),
            ),
          );
        });
  }

  void cropPhoto(String path, bool isAvatar) async {
    MainHelper.showLoadingDialog(context);

    CroppedFile? croppedFile = (await ImageCropper().cropImage(
      sourcePath: path,
      aspectRatioPresets: [
        isAvatar == true
            ? CropAspectRatioPreset.square
            : CropAspectRatioPreset.ratio16x9,
      ],
      aspectRatio: isAvatar == true
          ? const CropAspectRatio(ratioX: 4, ratioY: 4)
          : const CropAspectRatio(ratioX: 16, ratioY: 9),
      uiSettings: [
        AndroidUiSettings(
            toolbarTitle: "edit_photo".tr(),
            toolbarColor: kButtonTextColor,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: isAvatar == true
                ? CropAspectRatioPreset.square
                : CropAspectRatioPreset.ratio16x9,
            lockAspectRatio: false),
        IOSUiSettings(
          minimumAspectRatio: 1.0,
        )
      ],
    )); // as File;

    if (croppedFile != null) {
      setState(() {
        imagePath = croppedFile.path;
      });
    }

    MainHelper.hideLoadingDialog(context);
  }

}
