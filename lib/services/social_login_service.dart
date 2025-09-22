// ignore_for_file: use_build_context_synchronously, unused_import

import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';


import '../configurations/global_config.dart';
import '../configurations/global_setup.dart';
import '../models/UserModel.dart';
import '../utilities/helper_classes/cloud_helper.dart';
import '../utilities/helper_classes/main_helper.dart';
import '../views/global/global_loading_page.dart';

class SocialLogin {
  static final GoogleSignIn _googleSignIn =
      GoogleSignIn(scopes: ['email', 'profile']);

  static Future<void> googleLogin(BuildContext context) async {
    try {
      GoogleSignInAccount? account = await _googleSignIn.signIn();
      GoogleSignInAuthentication authentication = await account!.authentication;

      MainHelper.showLoadingDialog(context);

      QueryBuilder<UserModel> queryBuilder =
          QueryBuilder<UserModel>(UserModel.forQuery());
      // queryBuilder.whereEqualTo(UserModel.keyEmail, account.email);
      queryBuilder.whereEqualTo(UserModel.keyEmailPublic, account.email);
      queryBuilder.whereNotEqualTo(UserModel.keyAccountType, UserModel.accountTypeGoogle);

      ParseResponse result = await queryBuilder.query();

      if (result.success) {
        if (result.results == null) {
          final ParseResponse response = await ParseUser.loginWith(
              'google',
              google(authentication.accessToken!, _googleSignIn.currentUser!.id,
                  authentication.idToken!));

          if (response.success) {
            UserModel? user = await ParseUser.currentUser();

            if (user != null) {
              if (user.getUid == null) {
                getGoogleUserDetails(
                    context, user, account, authentication.idToken!);
              } else {
                goHome(context, user);
              }
            } else {
              MainHelper.hideLoadingDialog(context);
              MainHelper.showAppNotificationAdvanced(
                  context: context,
                  title: "error".tr(),
                  message: "auth.gg_login_error".tr());
            }
          } else {
            MainHelper.hideLoadingDialog(context);
            MainHelper.showAppNotificationAdvanced(
                context: context,
                title: "error".tr(),
                message: "auth.gg_login_error".tr());
            await _googleSignIn.signOut();
          }
        } else {
          MainHelper.hideLoadingDialog(context);
          MainHelper.showAppNotificationAdvanced(
              title: 'auth.email_used_title'.tr(),
              message: 'auth.email_used_message'.tr(),
              context: context);
          await _googleSignIn.signOut();
        }
      } else {
        MainHelper.hideLoadingDialog(context);
        MainHelper.showAppNotificationAdvanced(
            context: context,
            title: "error".tr(),
            message: "auth.gg_login_error".tr());
        await _googleSignIn.signOut();
      }
    } catch (error) {
      if (error == GoogleSignIn.kSignInCanceledError) {
        MainHelper.showAppNotificationAdvanced(
            context: context,
            title: "error".tr(),
            message: "auth.gg_login_cancelled".tr());
      } else if (error == GoogleSignIn.kNetworkError) {
        MainHelper.showAppNotificationAdvanced(
            context: context,
            title: "error".tr(),
            message: "not_connected".tr());
      } else {
        MainHelper.showAppNotificationAdvanced(
            context: context,
            title: "error".tr(),
            message: "auth.gg_login_error".tr());
      }

      await _googleSignIn.signOut();
    }
  }

  static void getGoogleUserDetails(BuildContext context, UserModel user, GoogleSignInAccount googleUser, String idToken) async {
    Map<String, dynamic>? idMap = MainHelper.getInfoFromToken(idToken);

    String firstName = idMap!["given_name"];
    String lastName = idMap["family_name"];

    String username =
        firstName.replaceAll(" ", "") + lastName.replaceAll(" ", "");

    user.setFullName = googleUser.displayName!;
    user.setGoogleId = googleUser.id;
    user.setFirstName = firstName;
    user.setLastName = lastName;
    user.username = username.toLowerCase().trim();
    user.setEmail = googleUser.email;
    user.setEmailPublic = googleUser.email;
    user.setUid = MainHelper.generateUId();
    user.setUserRole = UserModel.roleUser;

    user.setBio = Setup.bio;
    user.setHasPassword = false;
    user.setPhotoVerified = true;
    user.addCredit = Setup.welcomeCredit;
    user.setPrefMinAge = Setup.minimumAgeToRegister;
    user.setPrefMaxAge = Setup.maximumAgeToRegister;
    user.setAccountType = UserModel.accountTypeGoogle;
    user.setIsViewer = false;
    user.setAccountStatus = UserModel.accountStatusActive;

    ParseResponse response = await user.save();

    if (response.success) {
      getPhotoFromUrl(context, user, googleUser.photoUrl!);
    } else {
      MainHelper.hideLoadingDialog(context);
      MainHelper.showErrorResult(context, response.error!.code);
    }
  }

  static void loginApple(BuildContext context) async {
    try{
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final ParseResponse response = await ParseUser.loginWith(
          'apple', apple(credential.identityToken!, credential.userIdentifier!));

      if (response.success) {
        UserModel? user = await ParseUser.currentUser();

        if (user != null) {
          if (user.getUid == null) {
            getAppleUserDetails(context, user, credential);
          } else {
            goHome(context, user);
          }
        } else {
          MainHelper.hideLoadingDialog(context);
          MainHelper.showAppNotificationAdvanced(
              context: context,
              title: "error".tr(),
              message: "auth.apple_login_error".tr());
        }
      } else {
        MainHelper.hideLoadingDialog(context);
        MainHelper.showAppNotificationAdvanced(
            context: context,
            title: "error".tr(),
            message: "auth.apple_login_error".tr());
      }

    } catch (error){
      // MainHelper.hideLoadingDialog(context);
      MainHelper.showAppNotificationAdvanced(
          context: context,
          title: "error".tr(),
          message: "auth.apple_login_error".tr());
    }
  }

  static void getAppleUserDetails(BuildContext context, UserModel user, AuthorizationCredentialAppleID credentialAppleID) async {

    String? firstName = credentialAppleID.givenName;
    String? lastName = credentialAppleID.familyName;

    late String? fullName;
    late String username;

    if(firstName != null && lastName != null){
      fullName = '$firstName $lastName';
      username = firstName.replaceAll(" ", "")
          + lastName.replaceAll(" ", "");

      user.setFullName = fullName;
      user.setAppleId = credentialAppleID.userIdentifier!;
      user.setFirstName = firstName;
      user.setLastName = lastName;
      user.username = username.toLowerCase().trim();
      user.setEmailPublic = Config.vendorUserEmail;
      user.setUid = MainHelper.generateUId();

      user.setUserRole = UserModel.roleUser;
      user.addCredit = Setup.userSignupCredit;
      user.setBio = Setup.bio;
      user.setHasPassword = false;
      user.setAccountType = UserModel.accountTypeApple;
      user.setIsViewer = false;
      user.setAccountStatus = UserModel.accountStatusActive;

      user.setPhotoVerified = true;
      user.addCredit = Setup.welcomeCredit;
      user.setPrefMinAge = Setup.minimumAgeToRegister;
      user.setPrefMaxAge = Setup.maximumAgeToRegister;

      ParseResponse response = await user.save();

      if (response.success) {
        goHome(context, user);
      } else {
        MainHelper.hideLoadingDialog(context);
        MainHelper.showErrorResult(context, response.error!.code);
      }

    } else {
      MainHelper.hideLoadingDialog(context);
      MainHelper.showAppNotificationAdvanced(
          context: context,
          title: "error".tr(),
          message: "auth.apple_login_permission_required".tr(namedArgs: {
            "appName":Config.appName}));
    }
  }

  static void getPhotoFromUrl(BuildContext context, UserModel user, String url) async {
    File avatar = await MainHelper.downloadFile(url, "avatar.jpeg") as File;

    ParseFileBase parseFile;
    if (MainHelper.isWebPlatform()) {
      //Seems weird, but this lets you get the data from the selected file as an Uint8List very easily.
      ParseWebFile file =
          ParseWebFile(null, name: "avatar.jpeg", url: avatar.path);
      await file.download();
      parseFile = ParseWebFile(file.file, name: file.name);
    } else {
      parseFile = ParseFile(File(avatar.path));
    }

    user.setAvatar = parseFile;

    final ParseResponse response = await user.save();
    if (response.success) {
      goHome(context, user);
    } else {
      goHome(context, user);
    }
  }

  static void goHome(BuildContext context, UserModel user) {
    MainHelper.setupInstallationAndSaveUser(user);

    MainHelper.hideLoadingDialog(context);
    MainHelper.goToNavigatorScreen(
        context,
        GlobalLoadingPage(
          currentUser: user,
        ),
        finish: true,
        back: false);
  }

}
