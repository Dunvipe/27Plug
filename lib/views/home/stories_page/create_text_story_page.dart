// ignore_for_file: use_build_context_synchronously

import 'package:easy_localization/easy_localization.dart';
import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:challenge/utilities/helper_classes/main_helper.dart';
import 'package:challenge/models/StoriesAuthorsModel.dart';
import 'package:challenge/models/StoriesModel.dart';
import 'package:challenge/models/UserModel.dart';
import 'package:challenge/widgets/custom_widgets/container_with_corner.dart';
import 'package:challenge/utilities/main_utilities/colors.dart';
import 'package:auto_size_text_field/auto_size_text_field.dart';

import '../../../widgets/custom_widgets/text_with_tap.dart';
import '../home_page.dart';

class CreateTextStoryPage extends StatefulWidget {
  final UserModel? currentUser;

  const CreateTextStoryPage(
      {Key? key, this.currentUser})
      : super(key: key);
  static String route = "/stories/create_text_story";

  @override
  State<CreateTextStoryPage> createState() => _CreateTextStoryPageState();
}

class _CreateTextStoryPageState extends State<CreateTextStoryPage> {
  get size => MediaQuery.of(context).size;
  TextEditingController storyTextController = TextEditingController();
  bool showSendButton = false;
  FocusNode focusNode = FocusNode();

  late Color backgroundColor;
  late Color textColor;
  bool isKeyBoardVisible = true;

  @override
  void initState() {
    super.initState();

    backgroundColor = kPrimaryColor; // Material red.
    textColor = Colors.white; // A purple color.
    focusNode.requestFocus();
  }

  // Define custom colors. The 'guide' color values are from
  static const Color guidePrimary = Color(0xFF6200EE);
  static const Color guidePrimaryVariant = Color(0xFF3700B3);
  static const Color guideSecondary = Color(0xFF03DAC6);
  static const Color guideSecondaryVariant = Color(0xFF018786);
  static const Color guideError = Color(0xFFB00020);
  static const Color guideErrorDark = Color(0xFFCF6679);
  static const Color blueBlues = Color(0xFF174378);

  // Make a custom ColorSwatch to name map from the above custom colors.
  final Map<ColorSwatch<Object>, String> colorsNameMap =
      <ColorSwatch<Object>, String>{
    ColorTools.createPrimarySwatch(guidePrimary): 'Guide Purple',
    ColorTools.createPrimarySwatch(guidePrimaryVariant): 'Guide Purple Variant',
    ColorTools.createAccentSwatch(guideSecondary): 'Guide Teal',
    ColorTools.createAccentSwatch(guideSecondaryVariant): 'Guide Teal Variant',
    ColorTools.createPrimarySwatch(guideError): 'Guide Error',
    ColorTools.createPrimarySwatch(guideErrorDark): 'Guide Error Dark',
    ColorTools.createPrimarySwatch(blueBlues): 'Blue blues',
  };

  Future<bool> backgroundColorPicker() async {
    return ColorPicker(
      // Use the dialogPickerColor as start color.
      color: backgroundColor,
      // Update the dialogPickerColor using the callback.
      onColorChanged: (Color color) => setState(() => backgroundColor = color),
      width: 40,
      height: 40,
      borderRadius: 4,
      spacing: 5,
      runSpacing: 5,
      wheelDiameter: 155,
      heading: TextWithTap(
        'colors_picker.select_color'.tr(),
        color: MainHelper.isDarkMode(context) ? Colors.white : Colors.black,
      ),
      subheading: TextWithTap(
        'colors_picker.select_shade'.tr(),
        color: MainHelper.isDarkMode(context) ? Colors.white : Colors.black,
      ),
      wheelSubheading: TextWithTap(
        'colors_picker.select_both'.tr(),
        color: MainHelper.isDarkMode(context) ? Colors.white : Colors.black,
      ),
      showMaterialName: true,
      showColorName: true,
      showColorCode: true,
      copyPasteBehavior: const ColorPickerCopyPasteBehavior(
        longPressMenu: true,
      ),
      materialNameTextStyle: Theme.of(context).textTheme.bodySmall,
      colorNameTextStyle: Theme.of(context).textTheme.bodySmall,
      colorCodeTextStyle: Theme.of(context).textTheme.bodySmall,
      pickersEnabled: const <ColorPickerType, bool>{
        ColorPickerType.both: false,
        ColorPickerType.primary: false,
        ColorPickerType.accent: false,
        ColorPickerType.bw: false,
        ColorPickerType.custom: false,
        ColorPickerType.wheel: true,
      },
      customColorSwatchesAndNames: colorsNameMap,
    ).showPickerDialog(
      context,
      constraints:
          const BoxConstraints(minHeight: 460, minWidth: 300, maxWidth: 320),
    );
  }

  Future<bool> textColorPicker() async {
    return ColorPicker(
      // Use the dialogPickerColor as start color.
      color: textColor,
      // Update the dialogPickerColor using the callback.
      onColorChanged: (Color color) => setState(() => textColor = color),
      width: 40,
      height: 40,
      borderRadius: 4,
      spacing: 5,
      runSpacing: 5,
      wheelDiameter: 155,
      heading: TextWithTap(
        'colors_picker.select_color'.tr(),
        color: MainHelper.isDarkMode(context) ? Colors.white : Colors.black,
      ),
      subheading: TextWithTap(
        'colors_picker.select_shade'.tr(),
        color: MainHelper.isDarkMode(context) ? Colors.white : Colors.black,
      ),
      wheelSubheading: TextWithTap(
        'colors_picker.select_both'.tr(),
        color: MainHelper.isDarkMode(context) ? Colors.white : Colors.black,
      ),
      showMaterialName: true,
      showColorName: true,
      showColorCode: true,
      copyPasteBehavior: const ColorPickerCopyPasteBehavior(
        longPressMenu: true,
      ),
      materialNameTextStyle: Theme.of(context).textTheme.bodySmall,
      colorNameTextStyle: Theme.of(context).textTheme.bodySmall,
      colorCodeTextStyle: Theme.of(context).textTheme.bodySmall,
      pickersEnabled: const <ColorPickerType, bool>{
        ColorPickerType.both: false,
        ColorPickerType.primary: false,
        ColorPickerType.accent: false,
        ColorPickerType.bw: false,
        ColorPickerType.custom: false,
        ColorPickerType.wheel: true,
      },
      customColorSwatchesAndNames: colorsNameMap,
    ).showPickerDialog(
      context,
      constraints:
          const BoxConstraints(minHeight: 460, minWidth: 300, maxWidth: 320),
    );
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: () => MainHelper.removeFocusOnTextField(context),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          backgroundColor: kTransparentColor,
          automaticallyImplyLeading: false,
          leading: const BackButton(
            color: Colors.white,
          ),
        ),
        body: Stack(
          children: [
            ContainerCorner(
              color: backgroundColor,
              child: Stack(
                alignment: AlignmentDirectional.center,
                children: [
                  ContainerCorner(
                    width: size.width,
                    height: size.height,
                    borderWidth: 0,
                    marginBottom: 0,
                    color: backgroundColor,
                    begin: Alignment.bottomRight,
                    end: Alignment.topRight,
                  ),
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 10, right: 10),
                          child: AutoSizeTextField(
                            cursorColor: Colors.white,
                            textAlign: TextAlign.center,
                            focusNode: focusNode,
                            autocorrect: false,
                            minFontSize: 14,
                            fullwidth: true,
                            stepGranularity: 7,
                            maxLines: 5,
                            style: GoogleFonts.nunito(
                              color: textColor,
                              fontSize: 49,
                            ),
                            onChanged: (text) {
                              setState(() {
                                if (text.isEmpty) {
                                  showSendButton = false;
                                } else {
                                  showSendButton = true;
                                }
                              });
                            },
                            keyboardType: TextInputType.multiline,
                            controller: storyTextController,
                            decoration: InputDecoration(
                              hintText: "stories.type_your_story".tr(),
                              border: InputBorder.none,
                              hintStyle: GoogleFonts.nunito(
                                color: textColor.withOpacity(0.4),
                                fontSize: 40,
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: btnActions(),
            ),
          ],
        ),
      ),
    );
  }

  Widget btnActions() {
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Visibility(
        visible:showSendButton,
        child: actionButton(Icons.send, createStories),
      ),
      actionButton(Icons.color_lens, () async {
        final Color colorBeforeDialog = backgroundColor;
        if (!(await backgroundColorPicker())) {
          setState(() {
            backgroundColor = colorBeforeDialog;
          });
        }
      },),
      actionButton(Icons.text_format, () async {
        final Color colorBeforeDialog = textColor;
        if (!(await textColorPicker())) {
          setState(() {
            textColor = colorBeforeDialog;
          });
        }
      }),
    ],
    );
  }

  Widget actionButton(IconData icon, VoidCallback action) {
    return ContainerCorner(
      onTap: action,
      width: size.height * 0.06,
      height: size.height * 0.06,
      marginLeft: 10,
      marginRight: 10,
      marginTop:16,
      marginBottom:16,
      color: kButtonTextColor,
      borderRadius: 50,
      child: Center(
        child: Icon(icon, size: size.height * 0.03,
          color: kContentColorDarkTheme,),
      ),
    );
  }

  //create story author
  createStories() async {
    MainHelper.showLoadingDialog(context);
    StoriesModel story = StoriesModel();

    story.setAuthor = widget.currentUser!;
    story.setAuthorId = widget.currentUser!.objectId!;
    story.setExpireDate = MainHelper.getUntilDateFromDays(1);
    story.setText = storyTextController.text;
    story.setTextBgColors = backgroundColor.toString();
    story.setTextColors = textColor.toString();

    ParseResponse response = await story.save();

    if (response.success) {
      _createAuthor(story);
    } else {
      MainHelper.hideLoadingDialog(context);
      MainHelper.showAppNotificationAdvanced(
        title: "error_creating.error_title".tr(),
        message: "error_creating.error_explain".tr(),
        context: context,
        isError: true,
      );
    }
  }

  //create story author
  _createAuthor(StoriesModel story) async {
    QueryBuilder<StoriesAuthorsModel> query =
        QueryBuilder<StoriesAuthorsModel>(StoriesAuthorsModel());
    query.whereEqualTo(
        StoriesAuthorsModel.keyAuthorId, widget.currentUser!.objectId);
    ParseResponse parseResponse = await query.query();

    if (parseResponse.success) {
      if (parseResponse.results != null) {

        StoriesAuthorsModel storyAuthor = parseResponse.results!.first!;
        storyAuthor.setLastStory = story;
        storyAuthor.setStoriesList = story.objectId!;
        storyAuthor.setLastStoryExpireDate = story.getExpireDate!;
        storyAuthor.setLastStorySeen = false;
        await storyAuthor.save();

        removeExpiredStories(storyAuthor);

      } else {
        StoriesAuthorsModel storyAuthor = StoriesAuthorsModel();
        storyAuthor.setAuthor = widget.currentUser!;
        storyAuthor.setAuthorId = widget.currentUser!.objectId!;
        storyAuthor.setLastStory = story;
        storyAuthor.setStoriesList = story.objectId!;
        storyAuthor.setLastStoryExpireDate = story.getExpireDate!;
        storyAuthor.setLastStorySeen = false;

        ParseResponse response = await storyAuthor.save();

        if(response.success){
          goHome();
        }
      }
    }
  }

  goHome(){
    MainHelper.hideLoadingDialog(context);
    MainHelper.goToNavigatorScreen(
      context,
      HomePage(
        showPageWithIndex: 1,
        currentUser: widget.currentUser,
        key: Key(widget.currentUser!.objectId!),
      ),
      finish: true,
      back: false
    );
  }

  removeExpiredStories(StoriesAuthorsModel storyAuthor) async {

    QueryBuilder<StoriesModel> query =
    QueryBuilder<StoriesModel>(StoriesModel());
    query.whereContainedIn(StoriesModel.keyObjectId,
        storyAuthor.getStoriesList!);
    query.whereLessThan(StoriesModel.keyExpiration, DateTime.now());

    ParseResponse response = await query.query();

    if(response.success){
      if(response.results != null){
        for (StoriesModel storiesModel in response.results!) {
          storyAuthor.removeStoriesFromList = storiesModel.objectId!;
        }
      }
    }

    ParseResponse result = await storyAuthor.save();

    if(result.success){
      goHome();
    }
  }

}
