// ignore_for_file: file_names
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import 'ProductCategoryModel.dart';

class ProductSubCategoryModel extends ParseObject implements ParseCloneable {

  static const String keyTableName = "ProductSubCategory";

  ProductSubCategoryModel() : super(keyTableName);
  ProductSubCategoryModel.clone() : this();

  @override
  ProductSubCategoryModel clone(Map<String, dynamic> map) => ProductSubCategoryModel.clone()..fromJson(map);

  static const String keyCreatedAt = "createdAt";

  static const String keyName = "name";
  static const String keyGender = "gender";
  static const String keyDescription = "description";

  static const String keyCategory = "category";
  static const String keyCategoryId = "categoryId";

  static const String keyImage = "image";

  String? get getName => get<String>(keyName);
  set setName(String name) => set<String>(keyName, name);

  String? get getGender => get<String>(keyGender);
  set setGender(String gender) => set<String>(keyGender, gender);

  String? get getDescription => get<String>(keyDescription);
  set setDescription(String description)
                    => set<String>(keyDescription, description);

  ProductCategoryModel? get getCategory
              => get<ProductCategoryModel>(keyCategory);
  set setCategory(ProductCategoryModel category)
              => set<ProductCategoryModel>(keyCategory, category);

  String? get getCategoryId => get<String>(keyCategoryId);
  set setCategoryId(String id) => set<String>(keyCategoryId, id);

  dynamic get getImage => get<dynamic>(keyImage);
  set setImage(ParseFileBase parseFileBase)
                                => set<ParseFileBase>(keyImage, parseFileBase);

}