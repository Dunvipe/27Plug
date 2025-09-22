// ignore_for_file: must_be_immutable, implementation_imports, deprecated_member_use, use_build_context_synchronously, library_private_types_in_public_api

import 'package:easy_localization/src/public_ext.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:challenge/utilities/helper_classes/actions_helper.dart';
import 'package:challenge/utilities/helper_classes/main_helper.dart';
import 'package:challenge/models/InvitedUsersModel.dart';
import 'package:challenge/models/UserModel.dart';
import 'package:challenge/utilities/main_utilities/colors.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:whatsapp_unilink/whatsapp_unilink.dart';

import '../../../configurations/global_setup.dart';
import '../../../widgets/custom_widgets/button_with_icon.dart';
import '../../../widgets/custom_widgets/container_with_corner.dart';
import '../../../widgets/custom_widgets/text_with_tap.dart';

class InvitedUsers extends StatefulWidget {
  UserModel? currentUser;
  static const String route = "InvitedUsers";

  InvitedUsers({Key? key, this.currentUser}) : super(key: key);

  @override
  _InvitedUsersState createState() => _InvitedUsersState();
}

class _InvitedUsersState extends State<InvitedUsers> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MainHelper.isDarkMode(context)
          ? kContentColorLightTheme
          : Colors.white,
      appBar: AppBar(
        backgroundColor: MainHelper.isDarkMode(context)
            ? kContentColorLightTheme
            : Colors.white,
        automaticallyImplyLeading: false,
        leading: const BackButton(
          color: kGrayColor,
        ),
        title: TextWithTap(
          "invited_users.title_screen".tr(),
          color: MainHelper.isDarkMode(context) ? Colors.white : Colors.black,
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () => openSheet(),
            child: const Icon(
              Icons.announcement_outlined,
              color: kRedColor1,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _invitedFriends(context),
           Column(
             children: [
               buttonsToInvite(),
               creditsToInvite(),
             ],
           )
          ],
        ),
      ),
    );
  }

  Widget _invitedFriends(BuildContext showContext) {

    QueryBuilder<InvitedUsersModel> query = QueryBuilder<InvitedUsersModel>(InvitedUsersModel());
    query.whereEqualTo(InvitedUsersModel.keyInvitedById, widget.currentUser!.objectId);

    query.includeObject([
      InvitedUsersModel.keyInvitedBy,
      InvitedUsersModel.keyAuthor,
    ]);

    return ParseLiveListWidget<InvitedUsersModel>(
      query: query,
      reverse: true,
      shrinkWrap: true,
      lazyLoading: false,
      duration: const Duration(milliseconds: 200),
      childBuilder: (BuildContext context,
          ParseLiveListElementSnapshot<InvitedUsersModel> snapshot) {
        InvitedUsersModel invitedUsersModel = snapshot.loadedData!;

        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: ()=> ActionsHelper.showUserProfile(context, widget.currentUser!, invitedUsersModel.getAuthor!),
            child: Row(
              children: [
                ActionsHelper.avatarWidget(invitedUsersModel.getAuthor!,
                  width: 50,
                  height: 50,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextWithTap(invitedUsersModel.getAuthor!.getFullName!, marginBottom: 5,
                      marginLeft: 10,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ContainerCorner(
                          marginRight: 10,
                          marginLeft: 10,
                          child: Row(
                            children: [
                              TextWithTap(
                                "invite_friends.exp_valid".tr(namedArgs: {"date" : MainHelper.getTimeAndDate(invitedUsersModel.getValidUntil!)}),
                                fontSize: 14,
                                marginLeft: 3,
                                fontWeight: FontWeight.normal,
                                color: kGrayDark,
                              ),
                            ],
                          ),
                        ),
                        ContainerCorner(
                          marginRight: 10,
                          child: Row(
                            children: [
                              SvgPicture.asset(
                                "assets/svg/ic_diamond.svg",
                                height: 24,
                              ),
                              TextWithTap(
                                invitedUsersModel.getDiamonds.toString(),
                                fontSize: 14,
                                marginLeft: 3,
                                fontWeight: FontWeight.bold,
                                color: kGrayColor,
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  ],
                )
              ],
            ),
          ),
        );
      },
      listLoadingElement: const Center(
        child: CircularProgressIndicator(),
      ),
      queryEmptyElement: Center(
        child: ActionsHelper.noContentFound(
            "invite_friends.none_invited_yet".tr(),
            "invite_friends.none_invited_yet_explain".tr(),
            "assets/svg/ic_referral_menu.svg"),
      ),
    );
  }

  Widget buttonsToInvite() {
    return ContainerCorner(
      child: Column(
        children:[
          ButtonWithIcon(
            text: "profile_screen.op_invite_friends".tr().toUpperCase(),
            fontSize: 17,
            textColor: Colors.white,
            backgroundColor: kPrimaryColor,
            borderRadius: 50,
            onTap: (){},
            //onTap: () => _initialDyna(widget.currentUser!, false, context),
            marginLeft: 20,
            marginRight: 20,
            height: 50,
            marginBottom: 20,
            marginTop: 10,
          ),
        ],
      ),
    );
  }

  Widget creditsToInvite() {

    return ContainerCorner(
      color: kPrimacyGrayColor,
      height: 50,
      borderRadius: 50,
      marginBottom: 20,
      marginLeft: 20,
      marginRight: 20,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children:[
          TextWithTap(
            "invite_friends.turn_over_this_month".tr().toUpperCase(),
            fontSize: 14,
            color: Colors.white,
            textAlign: TextAlign.center,
            alignment: Alignment.center,
          ),
          TextWithTap(
            "${MainHelper.convertDiamondsToMoney(widget.currentUser!.getPointsAgency!).toStringAsFixed(2)} USD",
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            textAlign: TextAlign.center,
            alignment: Alignment.center,
          ),
        ],
      ),
    );
  }

  void openSheet() async {
    showModalBottomSheet(
        context: (context),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        enableDrag: true,
        isDismissible: true,
        builder: (context) {
          return _showInviteUserOptionsBottomSheet();
        });
  }

  Widget _showInviteUserOptionsBottomSheet() {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        color: const Color.fromRGBO(0, 0, 0, 0.001),
        child: GestureDetector(
          onTap: () {},
          child: DraggableScrollableSheet(
            initialChildSize: 0.3,
            minChildSize: 0.1,
            maxChildSize: 1.0,
            builder: (_, controller) {
              return StatefulBuilder(builder: (context, setState) {
                return Container(
                  decoration: BoxDecoration(
                    color: MainHelper.isDarkMode(context)
                        ? kContentColorLightTheme
                        : Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(25.0),
                      topRight: Radius.circular(25.0),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          const ContainerCorner(
                            color: kGrayColor,
                            height: 3,
                            width: 30,
                            borderRadius: 50,
                            marginTop: 10,
                          ),
                          TextWithTap(
                            "invite_friends.need_help".tr(),
                            marginTop: 20,
                            marginBottom: 20,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          TextWithTap(
                            "invite_friends.contact_us_via_whatsapp".tr(namedArgs: {"app_name": Setup.appName}),
                            fontSize: 16,
                            textAlign: TextAlign.center,
                            marginLeft: 20,
                            marginRight: 20,
                          ),
                        ],
                      ),
                      ButtonWithIcon(
                        text: "invited_users.whatsapp_".tr().toUpperCase(),
                        textColor: Colors.white,
                        backgroundColor: kGreenColor,
                        icon: Icons.whatshot,
                        iconColor: Colors.white,
                        borderRadius: 50,
                        onTap: sendWhatAppMessage,
                        marginLeft: 20,
                        height: 50,
                        marginRight: 20,
                        fontSize: 17,
                        marginTop: 20,
                        marginBottom: 20,
                      ),
                    ],
                  ),
                );
              });
            },
          ),
        ),
      ),
    );
  }

  sendWhatAppMessage() async {

    MainHelper.hideLoadingDialog(context);

    MainHelper.hideLoadingDialog(context);

    final link = WhatsAppUnilink(
      phoneNumber: Setup.agencySupportNumber,
      text: "invite_friends.need_help_agency".tr(namedArgs: {"id" : widget.currentUser!.objectId!}),
    );
    // Convert the WhatsAppUnilink instance to a string.
    // Use either Dart's string interpolation or the toString() method.
    // The "launch" method is part of "url_launcher".
    await launch('$link', forceSafariVC: false,);

    //String url = "https://api.whatsapp.com/send?phone=${Setup.agencySupportNumber}&text=Hello";
    //String url = "https://api.whatsapp.com/send?phone=${Setup.agencySupportNumber}&text=${"invite_friends.need_help_agency".tr(namedArgs: {"id" : widget.currentUser!.objectId!}).replaceAll(" ", "%20")}";
    //MainHelper.launchInWebViewWithJavaScript(url);

    //print("URL: $url");
  }
}


