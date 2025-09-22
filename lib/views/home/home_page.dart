// ignore_for_file: must_be_immutable, library_private_types_in_public_api
import 'package:challenge/models/UserModel.dart';
import 'package:challenge/views/home/profile_pages/profile_edit_page.dart';
import 'package:challenge/views/home/profile_pages/profile_page.dart';
import 'package:challenge/views/home/reels_page/all_reels_page.dart';
import 'package:challenge/views/home/video_pages/friends_videos_page.dart';
import 'package:challenge/widgets/custom_widgets/button_widget.dart';
import 'package:challenge/widgets/custom_widgets/container_with_corner.dart';
import 'package:challenge/utilities/main_utilities/colors.dart';
import 'package:challenge/utilities/helper_classes/main_helper.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:wakelock/wakelock.dart';

import '../../widgets/custom_widgets/text_with_tap.dart';
import 'challenge_pages/start_challenge_page.dart';
import 'message_pages/message_list_page.dart';

class HomePage extends StatefulWidget {
  static const String route = '/home';

  UserModel? currentUser;
  int? showPageWithIndex;

  HomePage({Key? key, this.currentUser, this.showPageWithIndex})
      : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  get size => MediaQuery.of(context).size;

  TextEditingController inviteTextController = TextEditingController();
  bool hasNotification = false;
  int _selectedIndex = 0;

  @override
  void initState() {
    _selectedIndex = widget.showPageWithIndex ?? _selectedIndex;

    super.initState();

    Future.delayed(const Duration(seconds: 1), () {
      if (widget.currentUser!.getNeedsChangeName! ||
          widget.currentUser!.getFullName ==
              widget.currentUser!.getPhoneNumberFull) {
        showNameModal();
      }
    });
  }

  double iconSize = 30;

  void onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    // getUser(updateLocation: false);
    _enableOrDisableScreenOn();
  }

  _enableOrDisableScreenOn() {
    if (_selectedIndex == 0) {
      Wakelock.enable();
    } else {
      Wakelock.disable();
    }
  }

  List<Widget> _widgetOptions() {
    //_checkNotifications();

    List<Widget> widgets = [
      AllReelsPage(
        currentUser: widget.currentUser,
      ),
      FriendsVideoPage(
        currentUser: widget.currentUser,
      ),
      StartChallengePage(
        currentUser: widget.currentUser,
      ),
      MessagesListPage(
        currentUser: widget.currentUser,
      ),
      ProfilePage(
        currentUser: widget.currentUser,
      )
    ];

    return widgets;
  }

  BottomNavigationBarItem _bottomNavigationBarItem({
    required String label,
    required String icon,
    required bool active,
  }) {
    return BottomNavigationBarItem(
      backgroundColor: kTransparentColor,
      label: label,
      icon: Image.asset(
        icon,
        width: size.height * 0.04,
        height: size.height * 0.04,
        color: active
            ? kPrimaryColor
            : kContentColorDarkTheme, // MainHelper.getColorStandard(),
      ),
    );
  }

  bool _checkTap(int currentPosition) => _selectedIndex == currentPosition;

  Widget _centerBottomNavigationBarItem() {
    return Center(
      child: ContainerCorner(
        height: size.height * 0.055,
        width: size.height * 0.055,
        onTap: () {
          onItemTapped(2);
        },
        child: widget.currentUser!.getIsViewer!
            ? Stack(alignment: AlignmentDirectional.center, children: [
                Image.asset(
                  "assets/images/ic_start_elimination.png",
                  color: kContentColorDarkTheme,
                  width: size.height * 0.055,
                  height: size.height * 0.055,
                ),
              ])
            : Stack(
                alignment: AlignmentDirectional.center,
                children: [
                  Image.asset(
                    _selectedIndex == 2
                        ? "assets/images/ic_tab_challenge_selected.png"
                        : "assets/images/ic_tab_challenge.png",
                    color: kContentColorDarkTheme,
                    width: size.height * 0.055,
                    height: size.height * 0.055,
                  ),
                ],
              ),
      ),
    );
  }

  Widget bottomNavBar() {
    return BottomNavigationBar(
      showSelectedLabels: false,
      showUnselectedLabels: false,
      items: [
        _bottomNavigationBarItem(
          label: "bottom_menu.menu_feed".tr(),
          icon: "assets/images/ic_tab_home2.png",
          active: _checkTap(0),
        ),
        _bottomNavigationBarItem(
          label: "stories.tab_states".tr(),
          icon: "assets/images/ic_tab_home.png",
          active: _checkTap(1),
        ),
        /*if (_selectedIndex == 2)
          BottomNavigationBarItem(
            backgroundColor: kTransparentColor,
            icon: _centerBottomNavigationBarItem(),
            label: "bottom_menu.menu_live".tr(),
          ),
        if (_selectedIndex != 2)*/
        _bottomNavigationBarItem(
          label: "bottom_menu.menu_coins".tr(),
          icon: "assets/images/ic_tab_create.png",
          active: _checkTap(2),
        ),
        _bottomNavigationBarItem(
          label: "bottom_menu.menu_coins".tr(),
          icon: "assets/images/ic_tab_messa.png",
          active: _checkTap(3),
        ),
        _bottomNavigationBarItem(
          label: "bottom_menu.menu_chat".tr(),
          icon: "assets/images/ic_tab_profile.png",
          active: _checkTap(4),
        ),
      ],
      type: BottomNavigationBarType.fixed,
      elevation: 2, //_getElevation(),
      currentIndex: _selectedIndex,
      onTap: (index) => onItemTapped(index),
    );
  } 

  getUser({bool? updateLocation}) async {
    widget.currentUser!.clearUnsavedChanges();

    ParseResponse? parseResponse = await ParseUser.getCurrentUserFromServer(
        widget.currentUser!.getSessionToken!);
    if (parseResponse != null &&
        parseResponse.success &&
        parseResponse.results != null) {
      widget.currentUser = parseResponse.results!.first! as UserModel;
      widget.currentUser = parseResponse.results!.first! as UserModel;
    }

    if (updateLocation != null && updateLocation == true) {
      if (widget.currentUser!.getBirthday != null) {
        widget.currentUser!.setAge =
            MainHelper.getAgeFromDate(widget.currentUser!.getBirthday!);
        await widget.currentUser!.save();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (value, result) {
        if (_selectedIndex > 0) {
          onItemTapped(0);
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            _widgetOptions().elementAt(_selectedIndex),
            Align(
              alignment: Alignment.bottomCenter,
              child: bottomNavBar(),
            ),
          ],
        ),
      ),
    );
  }

  void showNameModal() {
    showModalBottomSheet(
        context: (context),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        enableDrag: false,
        isDismissible: false,
        builder: (context) {
          return _showBottomSheetUpdateName();
        });
  }

  Widget _showBottomSheetUpdateName() {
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
              return StatefulBuilder(
                builder: (context, setState) {
                  return Container(
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(25.0),
                        topRight: Radius.circular(25.0),
                      ),
                    ),
                    child: ContainerCorner(
                      radiusTopRight: 25.0,
                      radiusTopLeft: 25.0,
                      color: MainHelper.isDarkMode(context)
                          ? kContentColorLightTheme
                          : Colors.white,
                      child: SafeArea(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                children: [
                                  TextWithTap(
                                    "profile_screen.change_name_title".tr(),
                                    marginTop: 10,
                                    marginBottom: 20,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  TextWithTap(
                                    "profile_screen.change_name_explain".tr(),
                                    fontSize: 16,
                                    textAlign: TextAlign.center,
                                    marginLeft: 20,
                                    marginRight: 20,
                                  ),
                                ],
                              ),
                              ButtonWidget(
                                width: 100,
                                height: 30,
                                padding:
                                    const EdgeInsets.only(left: 10, right: 10),
                                marginBottom: 20,
                                borderRadiusAll: 30,
                                color: kPrimaryColor,
                                child: TextWithTap(
                                  "profile_screen.change_btn".tr(),
                                  color: Colors.white,
                                ),
                                onTap: () async {
                                  MainHelper.hideLoadingDialog(context);

                                  UserModel? user = await MainHelper
                                      .goToNavigatorScreenForResult(
                                          context,
                                          ProfileEditPage(
                                            currentUser: widget.currentUser,
                                          ),
                                          route: ProfileEditPage.route);

                                  if (user != null) {
                                    widget.currentUser = user;
                                  }
                                },
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  showError(int code) {
    MainHelper.hideLoadingDialog(context);
    MainHelper.showErrorResult(context, code);
  }
}
