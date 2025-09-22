// ignore_for_file: close_sinks, prefer_function_declarations_over_variables, use_build_context_synchronously
import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:challenge/models/TempPhoneModel.dart';
import 'package:challenge/services/twilio_service.dart';
import 'package:challenge/views/authentication/phone_auth_signin_page.dart';
import 'package:challenge/views/authentication/signup_page.dart';
import 'package:flutter/foundation.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../configurations/app_setup.dart';
import '../../configurations/global_config.dart';
import '../../configurations/global_setup.dart';
import '../../configurations/parse_config.dart';
import '../../models/UserModel.dart';
import '../../services/social_login_service.dart';
import '../../utilities/helper_classes/cloud_helper.dart';
import '../../utilities/helper_classes/main_helper.dart';
import '../../utilities/main_utilities/colors.dart';
import '../../utilities/main_utilities/shared_manager.dart';
import '../../utilities/main_utilities/size.dart';
import '../../widgets/components_widgets/custom_container.dart';
import '../../widgets/components_widgets/custom_text.dart';
import '../../widgets/components_widgets/form_input_widget.dart';
import '../../widgets/components_widgets/form_simple_text.dart';
import '../../widgets/components_widgets/option_selection_widget.dart';
import '../../widgets/components_widgets/primary_gradient_button_widget.dart';
import '../../widgets/components_widgets/social_login_button.dart';
import '../../widgets/custom_widgets/container_with_corner.dart';
import '../../widgets/custom_widgets/terms_and_policy.dart';
import '../../widgets/custom_widgets/text_with_tap.dart';
import '../global/global_loading_page.dart';

class PhoneAuthSignUpPage extends StatefulWidget {
  static const String route = '/phone_auth_sign_up';

  final ParseConfigParams? parseConfig;

  const PhoneAuthSignUpPage({Key? key, this.parseConfig}) : super(key: key);

  @override
  // ignore: library_private_types_in_public_api
  _PhoneAuthSignUpPageState createState() => _PhoneAuthSignUpPageState();
}

class _PhoneAuthSignUpPageState extends State<PhoneAuthSignUpPage> {
  get size => MediaQuery.of(context).size;

  final Future<SharedPreferences> prefs = SharedPreferences.getInstance();

  TextEditingController passwordController = TextEditingController();
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController userNameController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();

  final TextEditingController _pinCodeController = TextEditingController();

  bool isValidBirthday = false;
  bool isValidNickName = false;
  bool isValidGender = false;
  bool isValidBirthdayNickName = false;
  bool isCompleteFormValid = false;

  String imageURL = "";

  bool isUserExist = false;
  String myBirthday = "";
  String mySelectedGender = "";
  String userBirthday = "";
  String userGender = "";

  String userAvatar = "";
  String userCover = "";

  StreamController<ErrorAnimationType>? errorController;
  bool hasError = false;

  int _pageIndex = 0;

  ParseFileBase? parseFile;
  late UserModel userData;

  bool isPhoneFormFieldNotEmptyAndValid = false;
  bool isValidationPassword = false;
  String phoneNumber = "";
  String countryCode = "";
  String countryDialCode = "";
  String _pinCode = "";
  PhoneNumber initialNumber = PhoneNumber(isoCode: Config.initialCountry);

  List<dynamic> genders = [
    UserModel.genderMALE,
    UserModel.genderFEMALE,
    UserModel.genderOTHER,
  ];

  late TempPhoneModel phone;

  String selectedGender = '';
  bool isHidden = true;

  bool phoneNumberCreated = false;

  Widget _checkedImage() {
    if (imageURL.isEmpty) {
      return const Icon(
        Icons.photo_camera,
        size: 40,
      );
    } else {
      return Container(
        width: 80.0,
        height: 80.0,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40),
            image: DecorationImage(
                image: AssetImage(imageURL), fit: BoxFit.cover)),
      );
    }
  }

  @override
  void initState() {
    errorController = StreamController<ErrorAnimationType>();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: _pageIndex,
      children: [
        _phoneNumberFormPage(),
        _pinFormPage(),
        _passwordFormPage(),
        _completeProfileFormPage(),
      ],
    );
  }

  Widget _formPage(
      {Function()? leadingAction,
      Widget? bodyContent,
      bool? resizeToAvoidBottomInset,
      String? title,
      bool? showLeading}) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: kTransparentColor,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset ?? false,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: Visibility(
            visible: title != null,
            child: TextWithTap(
              title ?? "",
              fontWeight: FontWeight.w600,
              fontSize: size.height * 0.02,
              color: kContentColorDarkTheme,
            ),
          ),
          backgroundColor: kTransparentColor,
          centerTitle: true,
          leading: Visibility(
            visible: showLeading ?? true,
            child: BackButton(
              onPressed: leadingAction ??
                  () => MainHelper.goBackToPreviousPage(context),
              color: kContentColorDarkTheme,
            ),
          ),
        ),
        body: Stack(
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
            Padding(
              padding: EdgeInsets.only(
                  left: size.width / 23, right: size.width / 23),
              child: bodyContent!,
            ),
          ],
        ),
      ),
    );
  }

  _moveToPage(int index) {
    setState(() {
      _pageIndex = index;
    });
  }

  Widget _chooseGender() {
    return Padding(
      padding:
          EdgeInsets.only(bottom: size.width * 0.04, top: size.width * 0.04),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(
              genders.length,
              (index) => Column(
                children: [
                  OptionSelection(
                    context: context,
                    isSelected: selectedGender.contains(genders[index]),
                    text: MainHelper.getGenderList(genders[index]),
                    textHorizontalMargin: 20,
                    textVerticalMargin: 6,
                    borderRadius: 10,
                    onTap: () => selectGender(genders[index]),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  selectGender(String gender) {
    setState(() {
      selectedGender = gender;
      isValidGender = true;
    });

    _validateForm();
  }

  // ========= First form page ==========
  Widget _phoneNumberFormPage() {
    return _formPage(
      showLeading: false,
      bodyContent: CustomContainer(
        borderWidth: 0,
        height: size.height,
        width: size.width,
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      TextWithTap(
                        "auth.signup_for".tr(namedArgs: {
                          "appName": Config.appName,
                        }),
                        color: Colors.white,
                        fontSize: size.height * 0.03,
                        fontWeight: FontWeight.w900,
                      ),
                      const SizedBox(height: 50),
                      //_phoneNumberForm(),
                      _socialLoginButtons(),
                    ],
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TermsAndPolicy(
                      fontSize: screenSize.height * 0.013,
                      padding: const EdgeInsets.only(
                        bottom: 40,
                      ),
                    ),
                    Wrap(
                      alignment: WrapAlignment.center,
                      runSpacing: 0,
                      spacing: 0,
                      children: [
                        TextWithTap(
                          "auth.have_account_".tr(),
                          color: Colors.white,
                          fontSize: size.height * 0.015,
                        ),
                        TextWithTap(
                          "auth.sign_in_".tr(),
                          color: kPrimaryColor,
                          fontSize: size.height * 0.015,
                          fontWeight: FontWeight.w600,
                          onTap: () => MainHelper.goToNavigatorScreen(
                            context,
                            PhoneAuthSignInPage(
                                parseConfig: widget.parseConfig),
                          ),
                          marginLeft: 10,
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(
                  height: screenSize.height * 0.06,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  _phoneNumberForm() {
    return Visibility(
      visible: widget.parseConfig!.parseConfig != null &&
              widget.parseConfig!.parseConfig.isNotEmpty
          ? widget.parseConfig!.parseConfig[ParseConfigParams.phoneLoginEnabled]
          : true,
      child: Column(
        children: [
          InternationalPhoneNumberInput(
            inputDecoration: InputDecoration(
              hintText: "auth.number_phone".tr(),
              hintStyle:
                  TextStyle(color: kContentColorDarkTheme.withOpacity(0.5)),
              enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(
                  color: kContentColorDarkTheme,
                ),
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(
                  color: kPrimaryColor,
                ),
              ),
              errorBorder: const OutlineInputBorder(
                borderSide: BorderSide(
                  color: kColorsRed,
                ),
              ),
              focusedErrorBorder: const OutlineInputBorder(
                borderSide: BorderSide(
                  color: kColorsRed,
                ),
              ),
            ),
            errorMessage: "auth.invalid_phone_number".tr(),
            searchBoxDecoration: InputDecoration(
              hintText: "auth.country_input_hint".tr(),
            ),
            onInputChanged: (PhoneNumber number) {
              phoneNumber = number.phoneNumber!;
              countryCode = number.isoCode!;
              countryDialCode = number.dialCode!;
            },
            onInputValidated: (bool valid) {
              setState(() {
                isPhoneFormFieldNotEmptyAndValid = valid;
              });
            },
            countrySelectorScrollControlled: true,
            selectorConfig: SelectorConfig(
                selectorType: PhoneInputSelectorType.DIALOG,
                showFlags: true,
                useEmoji: MainHelper.isWebPlatform() ? false : true,
                setSelectorButtonAsPrefixIcon: true,
                trailingSpace: true,
                leadingPadding: 5),
            ignoreBlank: false,
            spaceBetweenSelectorAndTextField: 10,
            autoValidateMode: AutovalidateMode.onUserInteraction,
            textStyle: const TextStyle(
              color: kContentColorDarkTheme,
            ),
            selectorTextStyle: const TextStyle(
                color: kContentColorDarkTheme,
                fontSize: 16,
                fontWeight: FontWeight.normal),
            // countries: AppSetup.allowedCountries,
            textFieldController: phoneNumberController,
            initialValue: initialNumber,
            formatInput: true,
            autoFocus: false,
            autoFocusSearch: true,
            keyboardType: const TextInputType.numberWithOptions(
                signed: false, decimal: false),
          ),
          PrimaryGradientButton(
            context: context,
            buttonText: "continue_".tr(),
            marginVertical: 20,
            padding: const EdgeInsets.all(30),
            backgroundColor: isPhoneFormFieldNotEmptyAndValid
                ? kPrimaryColor
                : kColorsGrey200,
            textColor: isPhoneFormFieldNotEmptyAndValid
                ? kColorsGrey200
                : kPrimaryColor,
            height: size.height * .055,
            onPressed: () {
              if (isPhoneFormFieldNotEmptyAndValid) {
                _checkUser();
              }
            },
          ),
          _loginAlternativeSeparator(),
        ],
      ),
    );
  }

  _loginAlternativeSeparator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        CustomContainer(
          width: size.width * 0.35,
          color: kContentColorDarkTheme.withOpacity(0.5),
        ),
        CustomContainer(
          width: size.width * 0.13,
          child: CustomText(
            'or_'.tr(),
            color: kContentColorDarkTheme.withOpacity(0.5),
            textAlign: TextAlign.center,
          ),
        ),
        CustomContainer(
          width: size.width * 0.35,
          color: kContentColorDarkTheme.withOpacity(0.5),
        ),
      ]),
    );
  }

  void _checkUser() async {
    MainHelper.showLoadingDialog(context);

    QueryBuilder<UserModel> query =
        QueryBuilder<UserModel>(UserModel.forQuery());
    query.whereEqualTo(UserModel.keyPhoneNumberFull, phoneNumber);

    ParseResponse response = await query.query();

    if (response.success && response.results != null) {
      MainHelper.hideLoadingDialog(context);
      MainHelper.showAppNotificationAdvanced(
        context: context,
        title: "auth.existent_phone_title".tr(),
        message: "auth.existent_phone_message".tr(),
      );
    } else {
      if (phoneNumberCreated) {
        _sendPhoneVerificationCode();

        MainHelper.hideLoadingDialog(context);
        _moveToPage(1);
      } else {
        _createNewTemporaryPhone();
      }
    }
  }

  _createNewTemporaryPhone() async {
    phone = TempPhoneModel();
    phone.setPhoneNumber = phoneNumber;

    ParseResponse result = await phone.save();

    if (result.success && result.result != null) {
      phoneNumberCreated = true;
      _sendPhoneVerificationCode();

      MainHelper.hideLoadingDialog(context);
      _moveToPage(1);
    } else {
      MainHelper.hideLoadingDialog(context);
      MainHelper.showAppNotificationAdvanced(
        context: context,
        message: "error".tr(),
      );
    }
  }

  // ========= Second form page =========
  Widget _pinFormPage() {
    return _formPage(
      leadingAction: () => _emptyPinCodeForm(),
      title: "auth.verify_your_number_".tr(),
      bodyContent: CustomContainer(
        borderWidth: 0,
        height: size.height,
        width: size.width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              height: 10.0,
            ),
            FormSimpleText(
              text: "auth.verification_code_"
                  .tr(namedArgs: {"phoneNumber": phoneNumber}),
              color: kContentColorDarkTheme,
              fontSize: screenSize.height * 0.016,
              textAlign: TextAlign.center,
            ),
            const SizedBox(
              height: 40,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: PinCodeTextField(
                appContext: context,
                length: AppSetup.verificationCodeDigits,
                keyboardType: TextInputType.number,
                obscureText: false,
                animationType: AnimationType.fade,
                autoFocus: true,
                cursorColor: kPrimaryColor,
                cursorHeight: 17,
                textStyle: const TextStyle(
                  color: kContentColorDarkTheme,
                ),
                pinTheme: PinTheme(
                  borderWidth: 0.0,
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(5),
                  fieldHeight: 50,
                  fieldWidth: 40,
                  inactiveColor: kColorsGrey200,
                  inactiveFillColor: kTransparentColor,
                  activeFillColor: kTransparentColor,
                  activeColor: kPrimaryColor,
                  selectedColor: kPrimaryColor,
                  selectedFillColor: Colors.transparent,
                ),
                animationDuration: const Duration(milliseconds: 300),
                backgroundColor: Colors.transparent,
                enableActiveFill: true,
                errorAnimationController: errorController,
                controller: _pinCodeController,
                autovalidateMode: AutovalidateMode.always,
                validator: (value) {
                  return null;
                },
                useHapticFeedback: true,
                hapticFeedbackTypes: HapticFeedbackTypes.selection,
                onCompleted: (code) {
                  MainHelper.showLoadingDialog(context);

                  _pinCode = code;
                  _checkAuthenticationCode();
                },
                beforeTextPaste: (text) {
                  //if you return true then it will show the paste confirmation dialog. Otherwise if false, then nothing will happen.
                  //but you can show anything you want here, like your pop up saying wrong paste format or etc
                  return true;
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FormSimpleText(
                  text: 'auth.resent'.tr(),
                  marginTop: size.width * 0.01,
                  fontSize: size.height * 0.016,
                  color: kPrimaryColor,
                  fontWeight: FontWeight.bold,
                  onTap: () => _sendPhoneVerificationCode(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  _emptyPinCodeForm() {
    setState(() {
      _pinCodeController.text = '';
    });

    _moveToPage(0);
  }

  // ============= Third form page ================
  Widget _passwordFormPage() {
    return _formPage(
      leadingAction: () => _moveToPage(0),
      title: "auth.Password".tr(),
      resizeToAvoidBottomInset: false,
      bodyContent: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 40.0,
                  ),
                  FormSimpleText(
                    text: 'auth.create_password'.tr(),
                    color: kContentColorDarkTheme,
                    fontSize: size.height * 0.023,
                    fontWeight: FontWeight.bold,
                  ),
                  const SizedBox(
                    height: 20.0,
                  ),
                  Stack(
                    children: [
                      FormInput(
                          hintText: 'auth.password_'.tr(),
                          inputController: passwordController,
                          inputType: TextInputType.text,
                          labelText: 'auth.password_'.tr(),
                          controlLabel: false,
                          obscureText: isHidden,
                          paddingRight: 35,
                          borderColor: kContentColorDarkTheme,
                          onChanged: (value) {
                            String password = passwordController.text;
                            int numCharacter = password.length;

                            if (numCharacter >= 8) {
                              setState(() {
                                isValidationPassword = true;
                              });
                            }
                          }),
                      Positioned(
                        right: 10,
                        top: 20,
                        bottom: 0,
                        child: GestureDetector(
                          onTap: () => _showOrHidePassword(),
                          child: Image.asset(
                            isHidden
                                ? "assets/images/ic_show_password.png"
                                : "assets/images/ic_hide_password.png",
                            width: size.height * 0.023,
                            height: size.height * 0.023,
                            color: kContentColorDarkTheme,
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
            PrimaryGradientButton(
              context: context,
              buttonText: "next".tr(),
              marginVertical: 20,
              padding: const EdgeInsets.all(30),
              backgroundColor:
                  isValidationPassword ? kPrimaryColor : kColorsBlueGrey200,
              textColor: isValidationPassword ? kColorsGrey200 : kPrimaryColor,
              height: size.height * .055,
              onPressed: () {
                if (isValidationPassword) {
                  _moveToPage(3);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  _showOrHidePassword() {
    setState(() {
      isHidden = !isHidden;
    });
  }

  // ============= Six form page ================
  Widget _completeProfileFormPage() {
    return _formPage(
      leadingAction: () => _moveToPage(0),
      title: 'auth.complete_profile'.tr(),
      resizeToAvoidBottomInset: false,
      bodyContent: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  const SizedBox(
                    height: 20,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => checkPermission(true),
                        child: Container(
                          width: 80.0,
                          height: 80.0,
                          decoration: BoxDecoration(
                            color: kColorsGrey200,
                            borderRadius: BorderRadius.circular(40),
                            border: Border.all(
                              color: kContentColorDarkTheme,
                              width: 2,
                            ),
                          ),
                          child: _checkedImage(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 7,
                  ),
                  _accountInfoForm(),
                ],
              ),
            ),
            PrimaryGradientButton(
              context: context,
              buttonText: "auth.register_".tr(),
              backgroundColor:
                  isCompleteFormValid ? kPrimaryColor : kColorsGrey200,
              textColor: isCompleteFormValid ? kColorsGrey200 : kPrimaryColor,
              height: size.width / 7,
              width: size.width / .7,
              onPressed: () {
                if (isCompleteFormValid) {
                  _checkExistentUsername();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _accountInfoForm() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormInput(
          hintText: 'profile_screen.enter_first_name'.tr(),
          inputController: firstNameController,
          inputType: TextInputType.text,
          labelText: 'profile_screen.first_name'.tr(),
          borderColor: kContentColorDarkTheme,
          onChanged: (value) => _validateForm(),
        ),
        FormInput(
          hintText: 'profile_screen.enter_last_name'.tr(),
          inputController: lastNameController,
          inputType: TextInputType.text,
          labelText: 'profile_screen.last_name'.tr(),
          borderColor: kContentColorDarkTheme,
          onChanged: (value) => _validateForm(),
        ),
        FormInput(
          hintText: 'auth.username_'.tr(),
          inputController: userNameController,
          inputType: TextInputType.text,
          labelText: 'auth.username'.tr(),
          borderColor: kContentColorDarkTheme,
          onChanged: (value) => _validateForm(),
        ),
        TextWithTap(
          "auth.gender".tr(),
          color: Colors.white,
          fontSize: size.height * 0.022,
          marginTop: size.width / 20,
        ),
        _chooseGender(),
      ],
    );
  }

  _validateForm() {
    if (firstNameController.text.trim().isNotEmpty &&
        lastNameController.text.trim().isNotEmpty &&
        userNameController.text.trim().isNotEmpty &&
        isValidGender) {
      setState(() {
        isCompleteFormValid = true;
      });
    } else {
      setState(() {
        isCompleteFormValid = false;
      });
    }
  }

  // ----- Phone number verification methods ------
  _sendPhoneVerificationCode() {
    TwilioService.sendVerificationCode(
      to: phoneNumber,
      objectId: phone.objectId!,
      isSignup: true,
    );
  }

  _checkAuthenticationCode() async {
    ParseResponse response = await CloudCodeHelper.verifyCodeSent(
        objectId: phone.objectId!, code: _pinCode, isSignup: true);

    if (response.success && response.result == true) {
      _removePinCodeAndHideLoading();
      _moveToPage(2);

      phone.delete();
      phoneNumberCreated = false;
    } else {
      _removePinCodeAndHideLoading();
      MainHelper.showAppNotificationAdvanced(
        context: context,
        message: "auth.invalid_code".tr(),
      );
    }
  }

  _removePinCodeAndHideLoading() {
    MainHelper.hideLoadingDialog(context);

    setState(() {
      _pinCodeController.text = "";
    });
  }

  // Sign up user method
  _checkExistentUsername() async {
    MainHelper.showLoadingDialog(context);

    QueryBuilder<UserModel> query =
        QueryBuilder<UserModel>(UserModel.forQuery());
    query.whereEqualTo(UserModel.keyUsername, userNameController.text.trim());

    ParseResponse response = await query.query();

    if (response.success && response.results != null) {
      MainHelper.hideLoadingDialog(context);
      MainHelper.showAppNotificationAdvanced(
        context: context,
        title: "auth.existent_username_title".tr(),
        message: "auth.existent_username_message".tr(),
      );
    } else {
      _signUpUser();
    }
  }

  Future<void> _signUpUser() async {
    String password = passwordController.text.trim();
    String username = userNameController.text.trim();

    UserModel user = UserModel(username, password, null);

    user.setFullName = "${firstNameController.text} ${lastNameController.text}";
    user.setFirstName = firstNameController.text;
    user.username = username.toLowerCase();
    user.setPhotoVerified = true;
    user.setNeedsChangeName = false;
    user.setIsViewer = false;

    user.setGender = selectedGender;
    user.setUid = MainHelper.generateUId();

    user.setPhoneNumber = phoneNumberController.text;
    user.setPhoneNumberFull = phoneNumber;
    user.setCountryCode = countryCode;
    user.setCountryDialCode = countryDialCode;

    user.setUserRole = UserModel.roleUser;
    user.setPrefMinAge = Setup.minimumAgeToRegister;
    user.setPrefMaxAge = Setup.maximumAgeToRegister;
    user.setLocationTypeNearBy = true;
    user.addCredit = Setup.welcomeCredit;
    user.setBio = Setup.bio;
    user.setHasPassword = true;

    user.setAccountType = UserModel.accountTypePhone;
    user.setAccountStatus = UserModel.accountStatusActive;

    ParseResponse userResult = await user.signUp(allowWithoutEmail: true);

    if (userResult.success) {
      getPhotoFromUrl(context, user);
    } else if (userResult.error!.code == 100) {
      MainHelper.hideLoadingDialog(context);
      MainHelper.showAppNotificationAdvanced(
          context: context, title: "error".tr(), message: "not_connected".tr());
    } else {
      MainHelper.hideLoadingDialog(context);
      MainHelper.showAppNotificationAdvanced(
          context: context,
          title: "error".tr(),
          message: "try_again_later".tr());
    }
  }

  void getPhotoFromUrl(BuildContext context, UserModel user) async {
    if (imageURL.isNotEmpty) {
      parseFile = ParseFile(File(imageURL), name: "avatar.jpg");
      user.setAvatar = parseFile!;
      await user.save();
    }

    MainHelper.hideLoadingDialog(context);

    // updates current installation's user
    prefs.then((SharedPreferences sharedPreferences) {
      MainHelper.initInstallation(
          user, SharedManager.getDeviceToken(sharedPreferences));
    });

    MainHelper.goToNavigatorScreen(
        context,
        GlobalLoadingPage(
          currentUser: user,
        ),
        back: false,
        finish: true);
  }

  Future<void> checkPermission(
    bool isAvatar,
  ) async {
    if (MainHelper.isAndroidPlatform()) {
      PermissionStatus status = await Permission.storage.status;
      PermissionStatus status3 = await Permission.photos.status;
      PermissionStatus status2 = await Permission.camera.status;

      checkStatus(
        status,
        status2,
        status3,
        isAvatar,
      );
    } else if (MainHelper.isIOSPlatform()) {
      PermissionStatus status3 = await Permission.storage.status;
      PermissionStatus status = await Permission.photos.status;
      PermissionStatus status2 = await Permission.camera.status;

      checkStatus(
        status,
        status2,
        status3,
        isAvatar,
      );
    } else {
      _chooseGalleryCamera();
    }
  }

  void checkStatus(
    PermissionStatus status,
    PermissionStatus status2,
    PermissionStatus status3,
    bool isAvatar,
  ) {
    if ((status.isDenied && status3.isDenied) || status2.isDenied) {
      MainHelper.showDialogPermission(
          context: context,
          title: "permissions.photo_access".tr(),
          confirmButtonText: "permissions.okay_".tr().toUpperCase(),
          message: "permissions.photo_access_explain"
              .tr(namedArgs: {"app_name": AppSetup.appName}),
          onPressed: () async {
            MainHelper.hideLoadingDialog(context);

            if (MainHelper.isAndroidPlatform()) {
              // You can request multiple permissions at once.
              Map<Permission, PermissionStatus> statuses = await [
                Permission.camera,
                Permission.storage,
                Permission.photos
              ].request();

              if (statuses[Permission.camera]!.isGranted ||
                  statuses[Permission.storage]!.isGranted ||
                  statuses[Permission.photos]!.isGranted) {
                _chooseGalleryCamera();
              }
            } else {
              // You can request multiple permissions at once.
              Map<Permission, PermissionStatus> statuses = await [
                Permission.camera,
                Permission.photos,
                Permission.storage,
              ].request();

              if (statuses[Permission.camera]!.isGranted ||
                  statuses[Permission.photos]!.isGranted ||
                  statuses[Permission.storage]!.isGranted) {
                _chooseGalleryCamera();
              }
            }
          });
    } else if ((status.isPermanentlyDenied && status3.isPermanentlyDenied) ||
        status2.isPermanentlyDenied) {
      MainHelper.showDialogPermission(
          context: context,
          title: "permissions.photo_access_denied".tr(),
          confirmButtonText: "permissions.okay_settings".tr().toUpperCase(),
          message: "permissions.photo_access_denied_explain"
              .tr(namedArgs: {"app_name": AppSetup.appName}),
          onPressed: () {
            MainHelper.hideLoadingDialog(context);

            openAppSettings();
          });
    } else if (status2.isGranted && (status.isGranted || status3.isGranted)) {
      _chooseGalleryCamera();
    }
  }

  void _chooseGalleryCamera() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      builder: (context) {
        return SizedBox(
          child: DraggableScrollableSheet(
            initialChildSize: 0.2,
            minChildSize: 0.2,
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
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                PrimaryGradientButton(
                                  context: context,
                                  buttonText: "camera".tr(),
                                  borderRadius: 10,
                                  marginVertical: size.width / 10,
                                  padding: const EdgeInsets.all(30),
                                  backgroundColor: kPrimaryColor,
                                  textColor: kContentColorDarkTheme,
                                  height: size.width / 7,
                                  width: size.width / 2.5,
                                  onPressed: () {
                                    MainHelper.hideLoadingDialog(context);
                                    _choosePhoto(true, false);
                                  },
                                ),
                                const SizedBox(
                                  width: 20.0,
                                ),
                                PrimaryGradientButton(
                                  context: context,
                                  buttonText: "gallery".tr(),
                                  borderRadius: 10,
                                  marginVertical: 15,
                                  padding: const EdgeInsets.all(30),
                                  backgroundColor: kPrimaryColor,
                                  textColor: kContentColorDarkTheme,
                                  height: size.width / 7,
                                  width: size.width / 2.5,
                                  onPressed: () {
                                    MainHelper.hideLoadingDialog(context);
                                    _choosePhoto(true, true);
                                  },
                                ),
                              ],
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
      },
    );
  }

  void cropPhoto(String path, bool isAvatar) async {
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
        imageURL = croppedFile.path;
      });
    }
    /**

        if (parseResponse.success) {
        widget.currentUser = parseResponse.results!.first as UserModel;
        MainHelper.hideLoadingDialog(context);
        _getUser();

        MainHelper.goToNavigatorScreen(
        context,
        HomePage(
        currentUser: widget.currentUser,
        showPageWithIndex: 4,
        ),
        finish: true,
        back: false,
        );
        }
        } else {
        MainHelper.hideLoadingDialog(context);
        return;
        }
     **/
  }

  _choosePhoto(bool isAvatar, bool isGalleryImage) async {
    final ImagePicker picker = ImagePicker();
    late XFile? image;

    if (isGalleryImage) {
      image = await picker.pickImage(source: ImageSource.gallery);
    } else {
      image = await picker.pickImage(source: ImageSource.camera);
    }

    //final XFile? camera = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      try {
        cropPhoto(image.path, isAvatar);
      } catch (e) {
        if (AppSetup.isDebug) {
          if (kDebugMode) {
            print('Error:$e');
          }
        }
      }
    }
  }

  // ====================== Social Logins ==========================
  Widget _socialLoginButtons() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SocialLoginButton(
          buttonText: 'auth.continue_with_email_'.tr(),
          pngButtonIcon: "assets/images/ic_login_email.png",
          onTap: () => MainHelper.goToNavigatorScreen(
            context,
            const SignUpPage(),
          ),
          iconColor: kContentColorDarkTheme,
        ),
        Visibility(
          visible: MainHelper.isIOSPlatform() &&
                  widget.parseConfig!.parseConfig != null &&
                  widget.parseConfig!.parseConfig.isNotEmpty
              ? widget
                  .parseConfig!.parseConfig[ParseConfigParams.appleLoginEnabled]
              : MainHelper.isIOSPlatform()
                  ? true
                  : false,
          child: SocialLoginButton(
            buttonText: 'auth.apple_login'.tr(),
            pngButtonIcon: "assets/images/apple-logo.png",
            onTap: () => SocialLogin.loginApple(context),
            iconColor: kColorsGrey,
          ),
        ),
        Visibility(
          visible: widget.parseConfig!.parseConfig != null &&
                  widget.parseConfig!.parseConfig.isNotEmpty
              ? widget.parseConfig!
                  .parseConfig[ParseConfigParams.googleLoginEnabled]
              : true,
          child: SocialLoginButton(
            buttonText: 'auth.google_login'.tr(),
            pngButtonIcon: "assets/images/google-logo.png",
            onTap: () => SocialLogin.googleLogin(context),
          ),
        ),
      ],
    );
  }
}
