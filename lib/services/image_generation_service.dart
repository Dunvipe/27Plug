import 'package:faker/faker.dart';

class VendorImage {

  static String generateUserProfileImage(){
    var faker = Faker();

    return faker.image.image(width: 640, height: 640, keywords: ["nature"]);
  }

}