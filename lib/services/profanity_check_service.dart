import 'package:profanity_filter/profanity_filter.dart';

class ProfanityCheck {

  static ProfanityFilter filter = ProfanityFilter();

  static bool hasProfanity(String text){
    return filter.hasProfanity(text);
  }

  static List<String> getAllProfaneWords(String text){
    return filter.getAllProfanity(text);
  }

  static String removeAllProfaneWords(String text){
    return filter.censor(text);
  }

}