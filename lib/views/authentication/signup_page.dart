// ignore_for_file: use_build_context_synchronously
import 'dart:io';
import 'dart:ui';

import 'package:challenge/utilities/main_utilities/shared_manager.dart';
import 'package:challenge/views/authentication/signin_page.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:challenge/utilities/helper_classes/main_helper.dart';
import 'package:challenge/models/CategoryModel.dart';
import 'package:challenge/models/UserModel.dart';
import 'package:challenge/widgets/custom_widgets/container_with_corner.dart';
import 'package:challenge/utilities/main_utilities/colors.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../configurations/app_setup.dart';
import '../../configurations/global_setup.dart';
import '../../services/analytics_service.dart';
import '../../widgets/components_widgets/custom_container.dart';
import '../../widgets/components_widgets/form_input_widget.dart';
import '../../widgets/components_widgets/form_simple_text.dart';
import '../../widgets/components_widgets/option_selection_widget.dart';
import '../../widgets/components_widgets/primary_gradient_button_widget.dart';
import '../../widgets/custom_widgets/text_with_tap.dart';
import '../global/global_loading_page.dart';

import '../../utilities/main_utilities/size.dart';

class SignUpPage extends StatefulWidget {
  static const String route = '/signup';

  const SignUpPage({Key? key}) : super(key: key);

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final Future<SharedPreferences> prefs = SharedPreferences.getInstance();
  get size => MediaQuery.of(context).size;

  bool isViewer = true;
  bool showTopButton = false;
  int index = 0;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _formKey1 = GlobalKey<FormState>();

  bool hidePassword = true;
  bool hideConfirmPassword = true;

  String imageURL = "";
  ParseFileBase? parseFile;

  var categoriesIcons = [
    "assets/svg/ic_cat_dance.svg",
    "assets/svg/ic_cat_art.svg",
    "assets/svg/ic_cat_jokes.svg",
    "assets/svg/ic_cat_sport.svg",
    "assets/svg/ic_cat_logic.svg",
    "assets/svg/ic_cat_fun.svg",
    "assets/svg/ic_cat_cook.svg",
    "assets/svg/ic_cat_sing.svg",
    "assets/svg/ic_cat_inventive.svg",
    "assets/svg/ic_cat_family.svg",
    "assets/svg/ic_cat_jokes.svg",
    "assets/svg/ic_cat_sport.svg"
  ];

  var categoriesLabels = [
    UserModel.categoryDance,
    UserModel.categoryART,
    UserModel.categoryJOKES,
    UserModel.categorySPORT,
    UserModel.categoryLOGIC,
    UserModel.categoryFUN,
    UserModel.categoryCOOK,
    UserModel.categorySING,
    UserModel.categoryINVENTIVE,
    UserModel.categoryFAMILY,
    UserModel.categorySNERVATING,
    UserModel.categoryPENANCE,
  ];

  var genders = [
    UserModel.genderMALE,
    UserModel.genderFEMALE,
    UserModel.genderOTHER,
  ];

  var schools = [
    UserModel.schoolHIGHSCHOOL,
    UserModel.schoolUNIVERSITY,
  ];

  var films = [
    UserModel.filmHORROR,
    UserModel.filmCOMEDY,
    UserModel.filmDRAMATIC,
  ];

  var hobby = [
    UserModel.hobbyDANCE,
    UserModel.hobbyCOOK,
    UserModel.hobbySPORT,
  ];

  var status = [
    UserModel.statusSINGLE,
    UserModel.statusRELATIONSHP,
  ];

  var selectedCategories = [];
  var selectedGender = [];
  var selectedFavoriteFilm = [];
  var selectedHobby = [];
  var selectedStatus = [];
  var selectedSchool = [];

  List<dynamic> allCategories = [];

  bool isFirstCompleteFormValid = false;
  bool isSecondCompleteFormValid = false;

  selectGender(String code) {
    selectedGender.clear();
    selectedGender.add(code);
    setState(() {});

    _validateFirstForm();
  }

  selectSchool(String code) {
    selectedSchool.clear();
    selectedSchool.add(code);
    setState(() {});
  }

  selectFilm(String code) {
    selectedFavoriteFilm.clear();
    selectedFavoriteFilm.add(code);
    setState(() {});
  }

  selectHobby(String code) {
    selectedHobby.clear();
    selectedHobby.add(code);
    setState(() {});
  }

  selectStatus(String code) {
    selectedStatus.clear();
    selectedStatus.add(code);
    setState(() {});
  }

  TextEditingController nameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController userNameController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();
  TextEditingController nationalityController = TextEditingController();
  TextEditingController jobController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController passwordConfirmController = TextEditingController();
  TextEditingController emailController = TextEditingController();

  getAllCategories() async {
    QueryBuilder<CategoryModel> query = QueryBuilder(CategoryModel());
    query.orderByAscending(CategoryModel.keyName);

    ParseResponse response = await query.query();

    if(response.success){
      if(response.result != null){
        setState((){
          allCategories = response.results as List<dynamic>;
        });
      }
    }
  }

  _togglePasswordVisibility(){
    setState(() {
      hidePassword = !hidePassword;
    });
  }

  _toggleConfirmPasswordVisibility(){
    setState(() {
      hideConfirmPassword = !hideConfirmPassword;
    });
  }

  _moveToPage(int pageIndex){
    setState(() {
      index = pageIndex;
    });
  }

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
    getAllCategories();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var size = screenSize;

    return GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: MainHelper.isDarkMode(context)
            ? kWelcomeDarkMode : Colors.white,
          resizeToAvoidBottomInset: false,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            backgroundColor: kTransparentColor,
            title: TextWithTap(
              "auth.sign_up".tr(),
              fontWeight: FontWeight.w600,
              fontSize: size.height * 0.02,
              color: kContentColorDarkTheme,
            ),
            centerTitle: true,
            leading: BackButton(
              color: kContentColorDarkTheme,
              onPressed: (){
                if(index == 0){
                  MainHelper.goBackToPreviousPage(context);
                } else {
                  _moveToPage(0);
                }
              },
            ),
          ),
          body: Stack(
            children: [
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
                  ),
                ),
              ),
              ContainerCorner(
                borderWidth: 0,
                height: size.height,
                width: size.width,
                marginBottom: 10,
                child: Stack(
                  children: [
                    ContainerCorner(
                      borderWidth: 0,
                      height: size.height,
                      width: size.width,
                      child: SafeArea(
                        child: IndexedStack(
                          index: index,
                          children: [
                            formFields(size),
                            secondFormFields(size),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
    );
  }

  // ============= First form ===============
  Widget formFields(var size) {
    return Padding(
      padding: EdgeInsets.only(left: size.width / 20, right: size.width / 20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20,),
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
                const SizedBox(height: 7,),
                FormInput(
                  hintText: "auth.first_name".tr(),
                  inputController: nameController,
                  inputType: TextInputType.text,
                  labelText: "auth.first_name".tr(),
                  borderColor: kContentColorDarkTheme,
                  onChanged: (value) => _validateFirstForm(),
                ),
                FormInput(
                  hintText: "auth.last_name".tr(),
                  inputController: lastNameController,
                  inputType: TextInputType.text,
                  labelText: "auth.last_name".tr(),
                  borderColor: kContentColorDarkTheme,
                  onChanged: (value) => _validateFirstForm(),
                ),
                FormInput(
                  hintText: "auth.nickname_".tr(),
                  inputController: userNameController,
                  inputType: TextInputType.text,
                  labelText: "auth.nickname_".tr(),
                  borderColor: kContentColorDarkTheme,
                  onChanged: (value) => _validateFirstForm(),
                ),
                /*textField(
                  size: size,
                  controller: nameController,
                  text: "auth.first_name",
                  errorMessage: "auth.name_required",
                ),
                textField(
                  size: size,
                  controller: lastNameController,
                  text: "auth.last_name",
                  errorMessage: "auth.lastname_required",
                ),
                textField(
                  size: size,
                  controller: userNameController,
                  text: "auth.nickname_",
                  errorMessage: "auth.nickname_required",
                ),*/
                TextWithTap(
                  "auth.gender".tr(),
                  color: Colors.white,
                  fontSize: size.height * 0.022,
                  marginTop: size.width / 20,
                ),
                _chooseGender(),
              ],
            ),
            PrimaryGradientButton(
              context: context,
              buttonText: "next".tr(),
              backgroundColor: isFirstCompleteFormValid
                  ? kPrimaryColor
                  : kColorsGrey200,
              textColor: isFirstCompleteFormValid
                  ? kColorsGrey200 : kPrimaryColor,
              height: size.width / 7,
              width: size.width / .7,
              onPressed: () {
                if (isFirstCompleteFormValid) {
                  _checkExistentUsername();
                }
              },
            )
          ],
        ),
      ),
    );
  }

  Widget _chooseGender() {
    return Padding(
      padding: EdgeInsets.only(bottom: size.width * 0.04,top: size.width * 0.04),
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

  _validateFirstForm(){
    if(
      nameController.text.trim().isNotEmpty &&
      lastNameController.text.trim().isNotEmpty &&
      userNameController.text.trim().isNotEmpty &&
      selectedGender.isNotEmpty
    ){
      setState(() { isFirstCompleteFormValid = true; });
    } else {
      setState(() { isFirstCompleteFormValid = false; });
    }
  }

  _checkExistentUsername() async {
    MainHelper.showLoadingDialog(context);

    QueryBuilder<UserModel> query =
    QueryBuilder<UserModel>(UserModel.forQuery());
    query.whereEqualTo(UserModel.keyUsername, userNameController.text.trim());

    ParseResponse secondResponse = await query.query();

    if (secondResponse.success && secondResponse.results != null) {
      MainHelper.hideLoadingDialog(context);
      MainHelper.showAppNotificationAdvanced(
        title: 'auth.existent_username_title'.tr(),
        context: context,
        isError: true,
        message: 'auth.existent_username_message'.tr(),
      );
      return;
    } else {
      MainHelper.hideLoadingDialog(context);
      _moveToPage(1);
    }
  }

  // ============== Second Form ================
  Widget secondFormFields(var size) {
      return Center(
        child: Padding(
          padding: EdgeInsets.only(
              left: size.width / 20, right: size.width / 20),
          child: Form(
            key: _formKey1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    const SizedBox(height: 20,),
                    FormInput(
                      hintText: "auth.email_".tr(),
                      inputController: emailController,
                      inputType: TextInputType.emailAddress,
                      labelText: "auth.email_".tr(),
                      borderColor: kContentColorDarkTheme,
                      onChanged: (value) => _validateSecondForm(),
                    ),
                    /*textField(
                      size: size,
                      controller: emailController,
                      text: "auth.email_",
                      errorMessage: "auth.email_required",
                    ),*/
                    _passwordField(
                        controller: passwordController,
                        text: "auth.password_".tr(),
                        isHidden: hidePassword,
                        onTap: () => _togglePasswordVisibility(),
                        onChanged: (value) => _validateSecondForm(),
                    ),
                    _passwordConditions(),
                    _passwordField(
                      controller: passwordConfirmController,
                      text: "auth.password_confirm".tr(),
                      isHidden: hideConfirmPassword,
                      onTap: () => _toggleConfirmPasswordVisibility(),
                      onChanged: (value) => _validateSecondForm(),
                    ),
                  ],
                ),
                PrimaryGradientButton(
                  context: context,
                  buttonText: "next".tr(),
                  marginVertical: 20,
                  padding: const EdgeInsets.all(30),
                  backgroundColor: isSecondCompleteFormValid
                      ? kPrimaryColor : kColorsBlueGrey200,
                  textColor: isSecondCompleteFormValid
                      ? kColorsGrey200 : kPrimaryColor,
                  height: size.height * .055,
                  onPressed: () {
                    if (isSecondCompleteFormValid) {
                      _createAccount();
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      );
  }

  _passwordConditions(){
    return Padding(
      padding: const EdgeInsets.only(top:10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            size: 20,
            color: kContentColorDarkTheme.withOpacity(0.55),
          ),
          const SizedBox(width: 5,),
          Expanded(
            child: FormSimpleText(
              text: 'auth.create_password'.tr(),
              color: kContentColorDarkTheme.withOpacity(0.75),
              fontSize: screenSize.height * 0.015,
              textAlign: TextAlign.start,
            ),
          ),
        ],
      ),
    );
  }

  _validateSecondForm(){
    if(
      emailController.text.trim().isNotEmpty &&
      passwordController.text.trim().length >= 8 &&
      passwordConfirmController.text.trim().length >= 8
    ){
      setState(() { isSecondCompleteFormValid = true; });
    } else {
      setState(() { isSecondCompleteFormValid = false; });
    }
  }

  Widget secondStep(var size) {
    return Center(
      child: Padding(
        padding: EdgeInsets.only(left: size.width / 20, right: size.width / 20),
        child: Form(
          key: _formKey1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextWithTap(
                  "auth.gender".tr().toUpperCase(),
                  color: Colors.white,
                  fontSize: size.height * 0.025,
                  marginTop: size.width / 20,
                  marginBottom: size.width / 20,
                ),
              ),
              Row(
                children: List.generate(
                  genders.length,
                  (index) => ContainerCorner(
                    color: selectedGender.contains(genders[index])
                        ? kPrimaryColor
                        : Colors.white,
                    marginRight: size.width / 30,
                    onTap: () => selectGender(genders[index]),
                    child: TextWithTap(
                      MainHelper.getGenderList(genders[index])
                          .toUpperCase(),
                      marginLeft: 3,
                      marginRight: 3,
                      fontSize: size.height * 0.018,
                      color: selectedGender.contains(genders[index])
                          ? Colors.white
                          : kPrimaryColor,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: size.width / 20,
              ),
              textField(
                size: size,
                controller: nationalityController,
                text: "auth.nationality_",
                errorMessage: "auth.nationality_required",
              ),
              textField(
                size: size,
                controller: emailController,
                text: "auth.email_",
                errorMessage: "auth.email_required",
              ),
              ContainerCorner(
                radiusBottomRight: 20,
                borderWidth: 2,
                imageDecoration: "assets/images/white_btn.png",
                radiusTopLeft: 20,
                marginTop: size.width / 15,
                height: size.height * 0.05,
                marginLeft: size.width / 10,
                marginRight: size.width / 10,
                width: size.width,
                onTap: () {
                  if (_formKey1.currentState!.validate()) {
                    _createAccount();
                  } else {
                    MainHelper.showAppNotificationAdvanced(
                      title: "auth.empty_fields_title".tr(),
                      context: context,
                      isError: true,
                      message: "auth.empty_fields_explain".tr(),
                    );
                  }
                },
                child: Center(
                  child: TextWithTap(
                    "auth.register_".tr().toUpperCase(),
                    color: kPrimaryColor,
                    fontWeight: FontWeight.w900,
                    fontSize: size.height * 0.02,
                  ),
                ),
              ),
              SizedBox(
                height: size.width / 10,
              ),
            ],
          ),
        ),
      ),
    );
  }

  _checkGender() {
    if (selectedGender.isEmpty) {
      MainHelper.showAppNotificationAdvanced(
        title: "auth.gender_error_title".tr(),
        context: context,
        isError: true,
        message: "auth.gender_error_explain".tr(),
      );
      return;
    }

    _moveToPage(1);
  }

  _createAccount() {
    if(passwordController.text.length < 8){
      MainHelper.showAppNotificationAdvanced(
        title: "auth.password_error".tr(),
        context: context,
        isError: true,
        message: "auth.password_length".tr(),
      );
      return;
    }

    if(passwordController.text != passwordConfirmController.text){
      MainHelper.showAppNotificationAdvanced(
        title: "auth.password_error".tr(),
        context: context,
        isError: true,
        message: "auth.password_match".tr(),
      );
      return;
    }

    if(!MainHelper.isValidEmail(emailController.text)){
      MainHelper.showAppNotificationAdvanced(
        title: "auth.email_error_title".tr(),
        context: context,
        isError: true,
        message: "auth.email_error_explain".tr(),
      );
      return;
    }

    _checkExistentEmail();
  }

  _checkExistentEmail() async {
    MainHelper.showLoadingDialog(context);

    QueryBuilder<UserModel> query =
    QueryBuilder<UserModel>(UserModel.forQuery());
      query.whereEqualTo(UserModel.keyEmailPublic,
      emailController.text.trim());

    ParseResponse thirdResponse = await query.query();

   if (thirdResponse.success && thirdResponse.results != null) {
     MainHelper.hideLoadingDialog(context);
      MainHelper.showAppNotificationAdvanced(
        title: 'auth.existent_email_title'.tr(),
        context: context,
        isError: true,
        message: 'auth.existent_email_message'.tr(),
      );
      return;
    }else {
      signUpUser();
    }
  }

  Future<void> signUpUser() async {

    String password = passwordController.text;
    String email = emailController.text;
    String username = userNameController.text;

    UserModel user = UserModel(username, password, email);

    user.setFullName = "${nameController.text} ${lastNameController.text}";
    user.setFirstName = nameController.text;
    user.setEmail = email;
    user.setEmailPublic = email;
    user.username = username.toLowerCase();
    user.setPhotoVerified = true;
    user.setNeedsChangeName = false;
    user.setIsViewer = false; // isViewer;

    user.setGender = selectedGender[0];

    user.setUid = MainHelper.generateUId();

    user.setUserRole = UserModel.roleUser;
    user.setPrefMinAge = Setup.minimumAgeToRegister;
    user.setPrefMaxAge = Setup.maximumAgeToRegister;
    user.setLocationTypeNearBy = true;
    user.addCredit = Setup.welcomeCredit;
    user.setBio = Setup.bio;
    user.setHasPassword = true;

    user.setAccountType = UserModel.accountTypeEmail;
    user.setAccountStatus = UserModel.accountStatusActive;

    ParseResponse userResult = await user.signUp();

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

  void getPhotoFromUrl(
      BuildContext context, UserModel user) async {

    if(imageURL.isNotEmpty){
      parseFile = ParseFile(File(imageURL), name: "avatar.jpg");
      user.setAvatar = parseFile!;
      await user.save();
    }

    MainHelper.hideLoadingDialog(context);

    Analytics analytics = Analytics();
    analytics.seTUserId(user);
    analytics.newSignupEvent('Email/password');

    // updates current installation's user
    prefs.then((SharedPreferences sharedPreferences) {
      MainHelper.initInstallation(user, SharedManager.getDeviceToken(sharedPreferences));
    });


    MainHelper.goToNavigatorScreen(
        context,
        GlobalLoadingPage(
          currentUser: user,
        ),
        back: false,
        finish: true
    );

  }

  selectCategories(String categoryCode) {
    setState(() {
      if (selectedCategories.contains(categoryCode)) {
        selectedCategories.removeAt(selectedCategories.indexOf(categoryCode));
      } else {
        if (selectedCategories.length < 5) {
          selectedCategories.add(categoryCode);
        }
      }
    });
  }

  Widget textField(
      {required var size,
      required TextEditingController controller,
      required String text,
      required String errorMessage,
      bool isPassword = false}) {
    return TextFormField(
      autocorrect: false,
      maxLines: 1,
      obscureText: isPassword,
      controller: controller,
      validator: (value) {
        if (value!.isEmpty) {
          return errorMessage.tr();
        } else {
          return null;
        }
      },
      style: TextStyle(
        color: Colors.white,
        fontSize: size.height * 0.025
      ),
      decoration: InputDecoration(
        hintText: text.tr().toUpperCase(),
        hintStyle: GoogleFonts.azeretMono(
        color: Colors.white,
            fontSize: size.height * 0.025),
      ),
    );
  }

  Widget chooseMode(var size) {
    return Padding(
      padding: EdgeInsets.only(top:size.height*0.25),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            TextWithTap(
              "auth.choose_".tr().toUpperCase(),
              color: Colors.white,
              fontSize: size.height * 0.03,
              fontWeight: FontWeight.w900,
              marginBottom: size.width / 30,
              textAlign: TextAlign.center,
            ),
            ContainerCorner(
              radiusBottomRight: 20,
              borderWidth: 2,
              imageDecoration: "assets/images/btn_design.png",
              radiusTopLeft: 20,
              marginTop: size.width / 30,
              height: size.height * 0.05,
              marginLeft: size.width / 8,
              marginRight: size.width / 8,
              width: size.width,
              onTap: () {
                setState(() {
                  index = 1;
                  isViewer = false;
                  showTopButton = true;
                });
              },
              child: Center(
                child: TextWithTap(
                  "auth.challenger_".tr().toUpperCase(),
                  color: Colors.white,
                  fontSize: size.height * 0.02,
                ),
              ),
            ),
            ContainerCorner(
              radiusBottomRight: 20,
              borderWidth: 2,
              imageDecoration: "assets/images/btn_design.png",
              radiusTopLeft: 20,
              marginTop: size.width / 30,
              height: size.height * 0.05,
              marginLeft: size.width / 8,
              marginRight: size.width / 8,
              width: size.width,
              onTap: () {
                setState(() {
                  index = 1;
                  showTopButton = true;
                });
              },
              child: Center(
                child: TextWithTap(
                  "auth.viewer_".tr().toUpperCase(),
                  color: Colors.white,
                  fontSize: size.height * 0.02,
                ),
              ),
            ),
            TextWithTap(
              "auth.have_account".tr().toUpperCase(),
              color: Colors.white,
              fontWeight: FontWeight.bold,
              marginTop: size.width / 10,
              fontSize: size.height * 0.017,
              onTap: () =>
                  MainHelper.goToNavigatorScreen(context, const SignInPage()),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(40.0),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  runSpacing: 0,
                  spacing: 0,
                  children: [
                    TextWithTap(
                      "agree_with_signup".tr(),
                      color: Colors.white,
                      fontSize: size.height * 0.015,
                    ),
                    TextWithTap(
                      "policy".tr(),
                      color: kPrimaryColor,
                      fontSize: size.height * 0.015,
                      onTap: () => MainHelper.goToWebPage(context,
                          pageType: MainHelper.pageTypePrivacy),
                    ),
                    TextWithTap(
                      "and".tr(),
                      color: Colors.white,
                      fontSize: size.height * 0.015,
                    ),
                    TextWithTap(
                        "terms".tr(),
                        color: kPrimaryColor,
                        fontSize: size.height * 0.015,
                        onTap: () => MainHelper.goToWebPage(context,
                            pageType: MainHelper.pageTypeTerms)
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget passwordField({
    required TextEditingController controller,
    required bool isHidden,
    Function()? onTap,
    String? text,
    String? errorMessage,
  }){
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(right:25.0),
          child: textField(
            size: size,
            controller: controller,
            text: text!,
            errorMessage: errorMessage!,
            isPassword: isHidden,
          ),
        ),
        Positioned(
          right: 0,
          top: size.height * 0.02,
          child: GestureDetector(
            onTap: onTap,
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
    );
  }

  Widget _passwordField({
    required TextEditingController controller,
    required bool isHidden,
    Function()? onTap,
    String? text,
    Function(String)? onChanged,
  }){
    return FormInput(
        hintText: text ?? "",
        inputController:controller,
        inputType: TextInputType.text,
        labelText: text ?? "",
        obscureText: isHidden,
        controlLabel: true,
        paddingRight: 35,
        borderColor: kContentColorDarkTheme,
        onChanged: onChanged,
        isPassWordField: true,
        toggleObscureText: onTap,
    );
  }

  // ======================= User profile picture methods =====================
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
                              onTap: () => MainHelper.hideLoadingDialog(context),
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

}