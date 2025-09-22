import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';


import '../configurations/parse_config.dart';
import '../models/UserModel.dart';

class Controller extends GetxController {

  // Parameter for Parse Config
  late Rx<ParseConfigParams> parseConfig;

  // Parameter for current logged in user
  late Rx<UserModel?> currentUser;

  // Parameter for current language
  late RxString currentLanguage;

  // Parameter for current theme
  late RxString currentTheme;

  // Parameter for system preferences
  late Rx<SharedPreferences> sharedPreferences;

  // Controller's initialize method
  initialize() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    sharedPreferences = pref.obs;

    // parseConfig = parseConfigInstance.obs;

    // loadCurrentTheme(pref);
    // loadCurrentLanguage(pref);

    //UserModel? user = await UserViewModel.getLoggedInUser();
    //currentUser = user.obs;
  }

  // ================ Current user methods =================
  updateCurrentUser(UserModel? updatedUser){
    currentUser = updatedUser.obs;
  }

  deleteLoggedUser(){
    currentUser = null.obs;
  }

  // ================ Current language methods ===============
  /*loadCurrentLanguage(SharedPreferences pref) {
    currentLanguage = SharePreferencesManager.getCurrentLanguage(pref).obs;
  }

  setCurrentLanguage(String langCode,SharedPreferences pref){
    SharePreferencesManager.setCurrentLanguage(pref, langCode);
    currentLanguage = langCode.obs;
  }

  // =================== Current theme methods =====================
  loadCurrentTheme(SharedPreferences pref) {
    currentTheme = SharePreferencesManager.getCurrentTheme(pref).obs;
  }

  setCurrentTheme(String theme,SharedPreferences pref){
    SharePreferencesManager.setCurrentTheme(pref, theme);
    currentTheme = theme.obs;
  }*/

}