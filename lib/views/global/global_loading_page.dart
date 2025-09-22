import 'package:challenge/models/UserModel.dart';
import 'package:flutter/material.dart';

import '../../configurations/parse_config.dart';
import '../authentication/phone_auth_signin_page.dart';
import '../home/home_page.dart';

class GlobalLoadingPage extends StatefulWidget {
  static String route = "/check";

  final UserModel? currentUser;
  const GlobalLoadingPage({Key? key, this.currentUser}) : super(key: key);

  @override
  // ignore: library_private_types_in_public_api
  _GlobalLoadingPageState createState() => _GlobalLoadingPageState();
}

class _GlobalLoadingPageState extends State<GlobalLoadingPage> {
  ParseConfigParams parseConfig = ParseConfigParams();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return widget.currentUser != null
        ? HomePage(
            currentUser: widget.currentUser,
          )
        : PhoneAuthSignInPage(parseConfig: parseConfig);
  }
}
