import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../utilities/helper_classes/main_helper.dart';

class PhoneAuth {
  FirebaseAuth auth;
  late ConfirmationResult confirmationResult;
  late UserCredential userCredential;

  String? _verificationId;
  int? _tokenResend;

  PhoneAuth(this.auth);

  setVerificationId(String verificationId){
    _verificationId = verificationId;
  }

  setTokenResend(int tokenResend){
    _tokenResend = tokenResend;
  }

  String? getVerificationId(){
    return _verificationId;
  }

  int? getTokenResend(){
    return _tokenResend;
  }

  Future<void> sendVerificationCode({
    required String? phoneNumber,
    required Function(PhoneAuthCredential)? verificationCompleted,
    required Function(String verificationId,
        [int? forceResendingToken])? codeSent,
    required Function(FirebaseAuthException e)? verificationIdFailed,
    required Function(String verificationId)? codeAutoRetrievalTimeout,
  }) async {
    try {
      if (MainHelper.isWebPlatform()) {
        confirmationResult =
            await auth.signInWithPhoneNumber(phoneNumber!);
        //userCredential = await confirmationResult.confirm('123456');
      } else {
        await auth.verifyPhoneNumber(
            phoneNumber: phoneNumber,
            timeout: const Duration(seconds: 5),
            verificationCompleted: verificationCompleted!,
            verificationFailed: verificationIdFailed!,
            codeSent: codeSent!,
            forceResendingToken: _tokenResend,
            codeAutoRetrievalTimeout: codeAutoRetrievalTimeout!,
        );
      }
    } on FirebaseAuthException catch (e) {
      verificationIdFailed!(e);
    }
  }

  Future<void> verifyCode({
    required String? pinCode,
    required VoidCallback? onSuccess,
    required Function(FirebaseAuthException e)? verificationCodeFailed,
  }) async {
    try {
      if (MainHelper.isWebPlatform()) {
        userCredential = await confirmationResult.confirm(pinCode!);

        final User? user =
            (await auth.signInWithCredential(userCredential.credential!)).user;

        if (user != null) {
          onSuccess!();
        }
      } else {
        final PhoneAuthCredential credential = PhoneAuthProvider.credential(
          verificationId: getVerificationId()!,
          smsCode: pinCode!,
        );

        final User? user = (await auth.signInWithCredential(credential)).user;

        if (user != null) {
          onSuccess!();
        }
      }
    } on FirebaseAuthException catch (e) {
      verificationCodeFailed!(e);
    }
  }

}