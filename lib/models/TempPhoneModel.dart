// ignore_for_file: file_names
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

class TempPhoneModel extends ParseObject implements ParseCloneable {

  static const String keyTableName = "TemporaryPhone";

  TempPhoneModel() : super(keyTableName);
  TempPhoneModel.clone() : this();

  @override
  TempPhoneModel clone(Map<String, dynamic> map) => TempPhoneModel.clone()..fromJson(map);

  static String keyCreatedAt = "createdAt";
  static String keyObjectId = "objectId";

  static String keyPhoneNumber = "phoneNumber";
  static String keySecurity = "security";

  String? get getPhoneNumber => get<String>(keyPhoneNumber);
  set setPhoneNumber(String phoneNumber) => set<String>(keyPhoneNumber, phoneNumber);

  String? get getSecurity => get<String>(keySecurity);
  set setSecurity(String security) => set<String>(keySecurity, security);

}