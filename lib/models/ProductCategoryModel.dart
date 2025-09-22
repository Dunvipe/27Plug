// ignore_for_file: file_names
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

class ProductCategoryModel extends ParseObject implements ParseCloneable {

  static const String keyTableName = "ProductCategory";

  ProductCategoryModel() : super(keyTableName);
  ProductCategoryModel.clone() : this();

  @override
  ProductCategoryModel clone(Map<String, dynamic> map) => ProductCategoryModel.clone()..fromJson(map);

  static const String keyCreatedAt = "createdAt";

  static const String keyName = "name";
  static const String keySubCategoriesQuantity = "subQuantity";
  static const String keyDescription = "description";

  static const String keyImage = "image";

  String? get getName => get<String>(keyName);
  set setName(String name) => set<String>(keyName, name);

  int? get getSubCategoriesQuantity => get<int>(keySubCategoriesQuantity);
  set setSubCategoriesQuantity(int quantity)
                      => setIncrement(keySubCategoriesQuantity, quantity);

  String? get getDescription => get<String>(keyDescription);
  set setDescription(String description)
                      => set<String>(keyDescription, description);

  dynamic get getImage => get<dynamic>(keyImage);
  set setImage(ParseFileBase parseFileBase)
                      => set<ParseFileBase>(keyImage, parseFileBase);

}