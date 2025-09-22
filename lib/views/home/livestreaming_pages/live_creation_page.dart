// ignore_for_file: use_build_context_synchronously

import 'dart:ui';

import 'package:challenge/models/LiveDeviceCameraModel.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:challenge/utilities/helper_classes/actions_helper.dart';
import 'package:challenge/utilities/helper_classes/main_helper.dart';
import 'package:challenge/models/ChallengeModel.dart';
import 'package:challenge/models/LiveStreamingModel.dart';
import 'package:challenge/models/UserModel.dart';
import 'package:challenge/widgets/custom_widgets/container_with_corner.dart';
import 'package:challenge/utilities/main_utilities/colors.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../configurations/global_setup.dart';
import '../../../widgets/custom_widgets/text_with_tap.dart';
import 'live_streaming_page.dart';
import 'multi_camera_live_streaming_page.dart';
import 'new_camera_live_streaming_page.dart';

class LiveCreationPage extends StatefulWidget {

  final UserModel? currentUser;
  final int? initialPage;
  final LiveStreamingModel? currentLive;

  const LiveCreationPage({
    Key? key,
    this.currentUser,
    this.initialPage,
    this.currentLive,
  }) : super(key: key);

  static String route = "/live/preview";

  @override
  // ignore: library_private_types_in_public_api
  _LiveCreationPageState createState() => _LiveCreationPageState();
}

class _LiveCreationPageState extends State<LiveCreationPage>
    with TickerProviderStateMixin {
  get size => MediaQuery.of(context).size;

  String agoraAppId = '';

  TextEditingController hashTagsEditTextController = TextEditingController();

  bool goLiveBtnSelected = true;
  bool battleBtnSelected = false;
  bool isFirstTime = false;

  TextEditingController liveTitleTextController = TextEditingController();
  TextEditingController deviceCameraNameController = TextEditingController();
  TextEditingController creditsTextController = TextEditingController();

  int _pageIndex = 0;

  int _selectedOption = 0;

  late LiveStreamingModel currentLive;

  _toggleSelectedOption(int index){
    setState(() {
      _selectedOption = index;
    });
  }

  _moveToPage(int index){
    setState(() {
      _pageIndex = index;
    });
  }

  _setInitialPageIndex() async {
    setState(() {
      _pageIndex = widget.initialPage ?? 0;
      currentLive = widget.currentLive!;
    });
  }

  @override
  void initState() {
    super.initState();
    isFirstLive();

    if(widget.initialPage != null && widget.currentLive != null){
      _setInitialPageIndex();
    }

  }

  @override
  void dispose() {
    liveTitleTextController.clear();
    creditsTextController.clear();
    super.dispose();
  }

  checkPermission(bool isLiveCreation,{
    LiveStreamingModel? liveStreaming,
    LiveDeviceCameraModel? deviceCameraModel,
    int? cameraUid,
  }) async {
    if (MainHelper.isMobile()) {
      if (await Permission.camera.isGranted
        && await Permission.microphone.isGranted
      ) {
        if(isLiveCreation){
          // Create live and go to live page
          createLive();
        } else {
          _goToNewDeviceCameraPage(
            liveStreaming: liveStreaming,
            deviceCameraModel: deviceCameraModel,
            cameraUid: cameraUid,
          );
        }
      } else if (await Permission.camera.isDenied
          || await Permission.microphone.isDenied
      ) {
        MainHelper.showDialogPermission(
            context: context,
            title: "permissions.photo_access".tr(),
            confirmButtonText: "permissions.okay_".tr().toUpperCase(),
            message: "permissions.photo_access_explain"
                .tr(namedArgs: {"app_name": Setup.appName}),
            onPressed: () async {
              MainHelper.hideLoadingDialog(context);

              // You can request multiple permissions at once.
              Map<Permission, PermissionStatus> statuses =
              await [Permission.camera, Permission.microphone].request();

              if (statuses[Permission.camera]!.isGranted
                && statuses[Permission.microphone]!.isGranted
              ) {
                if(isLiveCreation){
                  // Create live and go to live page
                  createLive();
                } else {
                  _goToNewDeviceCameraPage(
                    liveStreaming: liveStreaming,
                    deviceCameraModel: deviceCameraModel,
                    cameraUid: cameraUid,
                  );
                }
              } else {
                MainHelper.showAppNotificationAdvanced(
                    title: "permissions.photo_access_denied".tr(),
                    message: "permissions.photo_access_denied_explain"
                        .tr(namedArgs: {"app_name": Setup.appName}),
                    context: context,
                    isError: true);
              }
            });
      } else if (await Permission.camera.isPermanentlyDenied
        && await Permission.microphone.isPermanentlyDenied
      ) {
        openAppSettings();
      }
    } else {
      if(isLiveCreation){
        // Create live and go to live page
        createLive();
      } else {
        _goToNewDeviceCameraPage(
          liveStreaming: liveStreaming,
          deviceCameraModel: deviceCameraModel,
          cameraUid: cameraUid,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: _pageIndex,
      children: [
        _chooseLiveTypePage(),
        _createNormalLiveFormPage(),
        _currentlyStreamingPage(),
        _addNewCameraFormPage(),
      ],
    );
  }

  Widget _formPage({
    Widget? body,
    String? buttonText,
    VoidCallback? onButtonPressed,
    VoidCallback? onClosePressed,
  }){
    return GestureDetector(
      onTap: () => MainHelper.removeFocusOnTextField(context),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        resizeToAvoidBottomInset: false,
        body: ContainerCorner(
          color: kTransparentColor,
          borderWidth: 0,
          child: Stack(children: [
            ContainerCorner(
              borderWidth: 0,
              color: kTransparentColor,
              width: size.width,
              height: size.height,
              imageDecoration: "assets/images/app_bg.png",
            ),
            ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                child: ContainerCorner(
                  width: size.width,
                  height: size.height,
                  child: body,
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: ContainerCorner(
                radiusBottomRight: 20,
                borderWidth: 2,
                imageDecoration: "assets/images/btn_design.png",
                radiusTopLeft: 20,
                marginTop: size.width / 15,
                marginBottom: size.height * 0.07,
                height: size.height * 0.05,
                marginLeft: size.width * 0.2,
                marginRight: size.width * 0.2,
                width: size.width,
                onTap: onButtonPressed ?? () {},
                child: Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextWithTap(
                        buttonText ?? '',
                        color: Colors.white,
                        marginLeft: 10,
                        fontSize: size.height * 0.017,
                        fontWeight: FontWeight.w700,
                      )
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: ContainerCorner(
                onTap: onClosePressed
                    ?? () => MainHelper.goBackToPreviousPage(context),
                width: size.height * 0.03,
                height: size.height * 0.03,
                marginLeft: 10,
                marginRight: 10,
                marginTop: 10,
                // color: kPrimaryColor,
                borderRadius: 50,
                child: Center(
                  child: Icon(
                    MainHelper.isAndroidPlatform()
                      ? Icons.arrow_back
                      : Icons.arrow_back_ios,
                    size: size.height * 0.03,
                    color: kContentColorDarkTheme,
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _option({
    bool? isSelected,
    String? iconPath,
    required String title,
    required String description,
    required int index
  }){
    return ContainerCorner(
      onTap: () => _toggleSelectedOption(index),
      height: size.height * 0.25,
      width: double.infinity,
      borderRadius: 10,
      marginLeft: 3,
      marginRight: 3,
      borderColor: isSelected != null && isSelected
          ? kPrimaryColor
          : kTransparentColor,
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if(iconPath != null)
              ContainerCorner(
                borderRadius: 50,
                height: 55,
                width: 55,
                color: isSelected != null && isSelected
                    ? kPrimaryColor.withOpacity(0.3)
                    : kContentColorDarkTheme.withOpacity(0.3),
                child: Center(
                  child:Image.asset(iconPath,
                    color: isSelected != null && isSelected
                        ? kPrimaryColor
                        : kContentColorDarkTheme,
                    width: 27,
                    height: 27,
                  ),
                ),
              ),
            TextWithTap(
              title,
              color: kContentColorDarkTheme,
              fontSize: size.height * 0.018,
              fontWeight: FontWeight.w600,
              marginTop: 20,
              textAlign: TextAlign.center,
            ),
            TextWithTap(
              description,
              color: kContentColorDarkTheme,
              fontSize: size.height * 0.015,
              marginTop: 10,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _chooseLiveTypePage(){
    return _formPage(
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.only(top: size.height * 0.15,),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  TextWithTap(
                    'live_streaming.choose_live_title_'.tr(),
                    color: kContentColorDarkTheme,
                    fontSize: size.height * 0.02,
                    marginTop: size.height * 0.05,
                    marginBottom: size.height * 0.01,
                    marginLeft: size.height * 0.01,
                    marginRight: size.height * 0.01,
                    fontWeight: FontWeight.w600,
                  ),
                  TextWithTap(
                    "live_streaming.choose_live_message_".tr(),
                    color: kContentColorDarkTheme,
                    fontSize: size.height * 0.015,
                    marginLeft: size.height * 0.01,
                    marginRight: size.height * 0.01,
                    marginTop: 5,
                    textAlign: TextAlign.center,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal:
                    size.width * 0.07,vertical: size.height * 0.07),
                    child: Row(
                      children: [
                        Flexible(
                          flex: 1,
                          child: _option(
                            isSelected: _selectedOption == 0,
                            iconPath: "assets/images/single_device.png",
                            title: "live_streaming.simple_live_title_".tr(),
                            description: "live_streaming.simple_live_message_".tr(),
                            index: 0,
                          ),
                        ),
                        Flexible(
                          flex: 1,
                          child:_option(
                            isSelected: _selectedOption == 1,
                            iconPath: "assets/images/multi_device.png",
                            title: "live_streaming.live_shopping_title_".tr(),
                            description: "live_streaming.live_shopping_message_".tr(),
                            index: 1,
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
      buttonText: "next".tr(),
      onButtonPressed: () => _moveToPage(1),
    );
  }

  Widget _createNormalLiveFormPage(){
    return _formPage(
      onClosePressed: () => _moveToPage(0),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ContainerCorner(
              width: size.width,
              marginLeft: size.width / 20,
              marginRight: size.width / 20,
              marginTop: size.width / 3,
              marginBottom: size.width / 20,
              color: kTransparentColor,
              borderRadius: 10,
              borderWidth: 0,
              child: Column(
                children: [
                  ContainerCorner(
                    borderWidth: 0,
                    width: 85,
                    height: 85,
                    marginLeft: 10,
                    color: kTransparentColor,
                    child: ActionsHelper.polygonAvatarWidget(
                        currentUser: widget.currentUser!,
                        fontSize: 26),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      TextWithTap(
                        widget.currentUser!.getFullName!,
                        color: Colors.white,
                        fontSize: size.height * 0.02,
                        marginLeft: size.width / 40,
                        marginTop: 10,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  )
                ],
              ),
            ),
            ContainerCorner(
              height: 50,
              width: size.width,
              marginLeft: size.width / 20,
              marginRight: size.width / 20,
              marginTop: size.width / 35,
              color: Colors.black.withOpacity(0.4),
              borderRadius: 10,
              borderWidth: 0,
              child: Padding(
                padding: const EdgeInsets.only(left: 10),
                child: TextFormField(
                  cursorColor: Colors.white,
                  autocorrect: false,
                  keyboardType: TextInputType.multiline,
                  style: GoogleFonts.nunito(
                    color: Colors.white,
                    fontSize: size.height * 0.02,
                  ),
                  maxLines: 1,
                  controller: liveTitleTextController,
                  decoration: InputDecoration(
                    floatingLabelStyle: GoogleFonts.nunito(
                      color: Colors.white,
                      fontSize: size.height * 0.02,
                    ),
                    hintText: "live_streaming.live_title".tr(),
                    hintStyle: GoogleFonts.nunito(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: size.height * 0.02,
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      buttonText: "live_streaming.btn_go_live".tr(),
      onButtonPressed: () {
        if (liveTitleTextController.text.isEmpty) {
          MainHelper.showAppNotificationAdvanced(
            title: "live_streaming.no_title_title".tr(),
            message: "live_streaming.no_title_explain".tr(),
            context: context,
            isError: true,
          );
        }
        else {
          checkPermission(true);
        }
      },
    );
  }

  Widget _currentlyStreamingPage(){
    return  _formPage(
      body: Padding(
        padding: EdgeInsets.only(top: size.height * 0.3,),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ContainerCorner(
              borderWidth: 0,
              width: 85,
              height: 85,
              marginLeft: 10,
              color: kTransparentColor,
              child: Stack(
                children: [
                  ActionsHelper.polygonAvatarWidget(
                      currentUser: widget.currentUser!,
                      fontSize: 26),
                  const Align(
                    alignment: Alignment.bottomLeft,
                    child: ContainerCorner(
                      color: kPrimaryColor,
                      width: 15,
                      height: 15,
                      borderRadius: 50,
                      marginBottom: 17,
                      marginLeft: 2,
                    ),
                  ),
                ],
              ),
            ),
            TextWithTap(
              'live_streaming.currently_streaming_title_'.tr(),
              color: kContentColorDarkTheme,
              fontSize: size.height * 0.02,
              marginTop: size.height * 0.05,
              marginBottom: size.height * 0.01,
              marginLeft: size.height * 0.012,
              marginRight: size.height * 0.012,
              fontWeight: FontWeight.w600,
            ),
            TextWithTap(
              "live_streaming.currently_streaming_message_".tr(),
              color: kContentColorDarkTheme,
              fontSize: size.height * 0.015,
              marginLeft: size.height * 0.012,
              marginRight: size.height * 0.012,
              marginTop: 10,
              marginBottom: size.height * 0.03,
              textAlign: TextAlign.center,
            ),
            TextWithTap(
              "live_streaming.end_live_title_".tr(),
              color: kContentColorDarkTheme,
              fontSize: size.height * 0.015,
              marginLeft: size.height * 0.012,
              marginRight: size.height * 0.012,
              marginTop: 10,
              textAlign: TextAlign.center,
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: ContainerCorner(
                radiusBottomRight: 20,
                borderWidth: 2,
                radiusTopLeft: 20,
                marginTop: size.width / 15,
                marginBottom: size.height * 0.07,
                height: size.height * 0.05,
                marginLeft: size.width * 0.2,
                marginRight: size.width * 0.2,
                width: size.width,
                color: Colors.red,
                onTap: () => _endCurrentLive(),
                child: Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextWithTap(
                        'live_streaming.end_live_btn_'.tr(),
                        color: Colors.white,
                        marginLeft: 10,
                        fontSize: size.height * 0.017,
                        fontWeight: FontWeight.w700,
                      )
                    ],
                  ),
                ),
              ),
            )
          ],
        ),
      ),
      buttonText: "live_streaming.add_camera_btn_".tr(),
      onButtonPressed: () => _moveToPage(3),
    );
  }

  Widget _addNewCameraFormPage(){
    return _formPage(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(top: size.height * 0.15,),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              TextWithTap(
                'live_streaming.add_camera_title_'.tr(),
                color: kContentColorDarkTheme,
                fontSize: size.height * 0.02,
                marginTop: size.height * 0.05,
                marginBottom: size.height * 0.01,
                marginLeft: size.height * 0.012,
                marginRight: size.height * 0.012,
                fontWeight: FontWeight.w600,
              ),
              TextWithTap(
                "live_streaming.add_camera_subtitle_".tr(),
                color: kContentColorDarkTheme,
                fontSize: size.height * 0.015,
                marginLeft: size.height * 0.012,
                marginRight: size.height * 0.012,
                marginTop: 5,
                marginBottom: size.height * 0.03,
                textAlign: TextAlign.center,
              ),
              ContainerCorner(
                height: 50,
                width: size.width,
                marginLeft: size.width / 20,
                marginRight: size.width / 20,
                marginTop: size.width / 35,
                color: Colors.black.withOpacity(0.4),
                borderRadius: 10,
                borderWidth: 0,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: TextFormField(
                    cursorColor: Colors.white,
                    autocorrect: false,
                    keyboardType: TextInputType.multiline,
                    style: GoogleFonts.nunito(
                      color: Colors.white,
                      fontSize: size.height * 0.02,
                    ),
                    maxLines: 1,
                    controller: deviceCameraNameController,
                    decoration: InputDecoration(
                      floatingLabelStyle: GoogleFonts.nunito(
                        color: Colors.white,
                        fontSize: size.height * 0.02,
                      ),
                      hintText: "live_streaming.device_name_".tr(),
                      hintStyle: GoogleFonts.nunito(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: size.height * 0.02,
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      buttonText: "live_streaming.start_streaming_btn_".tr(),
      onButtonPressed: () => _checkIdentificationName(),
    );
  }

  void isFirstLive() async {
    QueryBuilder<LiveStreamingModel> queryBuilder =
        QueryBuilder(LiveStreamingModel());
    queryBuilder.whereEqualTo(
        LiveStreamingModel.keyAuthorId, widget.currentUser!.objectId);

    ParseResponse parseResponse = await queryBuilder.count();

    if (parseResponse.success) {
      if (parseResponse.count > 0) {
        isFirstTime = false;
      } else {
        isFirstTime = true;
      }
    }
  }

  void createLive() async {
    MainHelper.showLoadingDialog(context, isDismissible: false);

    QueryBuilder<LiveStreamingModel> queryBuilder =
        QueryBuilder(LiveStreamingModel());
    queryBuilder.whereEqualTo(
        LiveStreamingModel.keyAuthorId, widget.currentUser!.objectId);
    queryBuilder.whereEqualTo(LiveStreamingModel.keyStreaming, true);

    ParseResponse parseResponse = await queryBuilder.query();
    if (parseResponse.success) {
      if (parseResponse.results != null) {
        LiveStreamingModel live =
            parseResponse.results!.first! as LiveStreamingModel;

        live.setStreaming = false;
        await live.save();

        createLiveFinish();
      } else {
        createLiveFinish();
      }
    } else {
      
      MainHelper.showErrorResult(context, parseResponse.error!.code);
      
      MainHelper.hideLoadingDialog(context);
    }
  }

  createLiveFinish() async {
    LiveStreamingModel streamingModel = LiveStreamingModel();
    streamingModel.setStreamingChannel = widget.currentUser!.getUsername! +
        widget.currentUser!.getUid!.toString();

    streamingModel.setAuthor = widget.currentUser!;
    streamingModel.setAuthorId = widget.currentUser!.objectId!;
    streamingModel.setAuthorUid = widget.currentUser!.getUid!;
    streamingModel.addDiamonds = widget.currentUser!.getPointsTotal!;
    streamingModel.setFirstLive = isFirstTime;
    streamingModel.setLiveTitle = liveTitleTextController.text;
    streamingModel.setLiveType = LiveStreamingModel.liveVideo;

    if(_selectedOption == 1){
      streamingModel.setIsMultiCameraLive = true;
      streamingModel.setCurrentDeviceCameraId = widget.currentUser!.getUid!;
      streamingModel.addDeviceCameraId = widget.currentUser!.getUid!.toString();
    }

    if (widget.currentUser!.getAvatar != null) {
      streamingModel.setImage = widget.currentUser!.getAvatar!;
    }

    streamingModel.setPrivate = false;
    streamingModel.setStreaming = false;
    streamingModel.addViewersCount = 0;
    streamingModel.addDiamonds = 0;

    ParseResponse parseResponse = await streamingModel.save();

    if (parseResponse.success) {
      LiveStreamingModel liveStreaming = parseResponse.results!.first!;

      createChallenge(liveStreaming);

      
      MainHelper.hideLoadingDialog(context);
      
      MainHelper.goToNavigatorScreen(
        context,
        _selectedOption == 0
          ? LiveStreamingPage(
              channelName: streamingModel.getStreamingChannel!,
              isBroadcaster: true,
              currentUser: widget.currentUser!,
              mLiveStreamingModel: liveStreaming,
              mUser: widget.currentUser!,)
          : MultiCameraLiveStreamingPage(
              channelName: streamingModel.getStreamingChannel!,
              isBroadcaster: true,
              currentUser: widget.currentUser!,
              mLiveStreamingModel: liveStreaming,
              mUser: widget.currentUser!,),
      );
    } else {
      
      MainHelper.showErrorResult(context, parseResponse.error!.code);
      
      MainHelper.hideLoadingDialog(context);
    }
  }

  createChallenge(LiveStreamingModel liveStreaming) async {
    ChallengeModel challenge = ChallengeModel();

    challenge.setAuthor = widget.currentUser!;
    challenge.setAuthorId = widget.currentUser!.objectId!;

    challenge.setMode = ChallengeModel.modeLIVESTREAMING;

    challenge.setLiveStreaming = liveStreaming;
    challenge.setLiveStreamingId = liveStreaming.objectId!;

    await challenge.save();
  }
  
  // ===================== Add new camera ==========================
  _checkIdentificationName(){
    if(deviceCameraNameController.text.isEmpty){
      MainHelper.showAppNotificationAdvanced(context: context,
        title: 'live_streaming.required_name_title_'.tr(),
        message: 'live_streaming.required_name_explain_'.tr(),
      );
    } else {
      _createNewDeviceCamera(currentLive);
    }
  }

  _createNewDeviceCamera(LiveStreamingModel liveStreaming) async {
    MainHelper.showLoadingDialog(context,isDismissible: false);

    var randomUid = MainHelper.generateUId();

    LiveDeviceCameraModel deviceCameraModel = LiveDeviceCameraModel();

    deviceCameraModel.setAuthor = widget.currentUser!;
    deviceCameraModel.setAuthorId = widget.currentUser!.objectId!;

    deviceCameraModel.setLiveStream = liveStreaming;
    deviceCameraModel.setLiveStreamId = liveStreaming.objectId!;

    deviceCameraModel.setName = deviceCameraNameController.text.trim();
    deviceCameraModel.setRandomUid = randomUid;
    deviceCameraModel.setIsStreaming = false; // Change this when start streaming

    deviceCameraModel.setIsAudioEnabled = false;
    deviceCameraModel.setIsVideoEnabled = true;

    deviceCameraModel.save();

    // liveStreaming.setDeviceCamera = [deviceCameraModel];

    liveStreaming.addDeviceCameraId = randomUid.toString();
    ParseResponse response = await liveStreaming.save();

    if(response.success){
      _getSavedDeviceCamera(uid: randomUid, liveStreaming:liveStreaming);
    }
  }

  _getSavedDeviceCamera({
    required int uid,
    required LiveStreamingModel liveStreaming
  }) async {

    QueryBuilder<LiveDeviceCameraModel> queryBuilder =
                                         QueryBuilder(LiveDeviceCameraModel());
    queryBuilder.whereEqualTo(LiveDeviceCameraModel.keyRandomUid, uid);

    ParseResponse parseResponse = await queryBuilder.query();
    if (parseResponse.success && parseResponse.results != null) {
        LiveDeviceCameraModel deviceCamera = parseResponse.results!.first!;

        checkPermission(false,
          liveStreaming: liveStreaming,
          deviceCameraModel: deviceCamera,
          cameraUid: deviceCamera.getRandomUid,
        );
    } else {
      _showAddCameraError();
    }

  }

  _showAddCameraError(){
    MainHelper.hideLoadingDialog(context);

    MainHelper.showAppNotificationAdvanced(context: context,
      title: 'live_streaming.add_camera_error_title_'.tr(),
      message: 'live_streaming.add_camera_error_message_'.tr(),
    );
  }

  _goToNewDeviceCameraPage({
    LiveStreamingModel? liveStreaming,
    LiveDeviceCameraModel? deviceCameraModel,
    int? cameraUid,
  }){
    MainHelper.goToNavigatorScreen(context,
      NewCameraLiveStreamingPage(
        channelName: liveStreaming!.getStreamingChannel!,
        isBroadcaster: false,
        currentUser: widget.currentUser!,
        mLiveStreamingModel: liveStreaming,
        mUser: widget.currentUser!,
        deviceCameraModel: deviceCameraModel,
        cameraUid: cameraUid!,
      ),
    );
  }

  _endCurrentLive() async {
    MainHelper.showLoadingDialog(context, isDismissible: false);

    currentLive.setStreaming = false;
    ParseResponse response = await currentLive.save();

    if(response.success){
      MainHelper.hideLoadingDialog(context);
      _moveToPage(0);
    }

  }

}
