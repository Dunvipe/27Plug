// ignore_for_file: file_names

import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';


import 'ProductCategoryModel.dart';
import 'ProductSubCategoryModel.dart';
import 'UserModel.dart';

class ProductsModel extends ParseObject implements ParseCloneable {

  static const String keyTableName = "Products";

  ProductsModel() : super(keyTableName);
  ProductsModel.clone() : this();

  @override
  ProductsModel clone(Map<String, dynamic> map) => ProductsModel.clone()..fromJson(map);

  static const String variationAttributeColor = "color";
  static const String variationAttributeLetterSize = "letter_size";
  static const String variationAttributeNumericSize = "numeric_size";

  static const String colorTermWhiteHexadecimalCode = "0xFFFFFFFF";
  static const String colorTermBlackHexadecimalCode = "0xFF000000";
  static const String colorTermGreenHexadecimalCode = "0xFF009B4D";
  static const String colorTermYellowHexadecimalCode = "0xFFFFCC00";
  static const String colorTermRedHexadecimalCode = "0xFFFF0000";
  static const String colorTermPinkHexadecimalCode = "0xFFFFC0CB";
  static const String colorTermBlueHexadecimalCode = "0xFF0000FF";
  static const String colorTermPurpleHexadecimalCode = "0xFF800080";
  static const String colorTermBrownHexadecimalCode = "0xFFA52A2A";

  static const String sizeTermLatterSizeExtraSmall = "XS";
  static const String sizeTermLatterSizeSmall = "S";
  static const String sizeTermLatterSizeMedium = "M";
  static const String sizeTermLatterSizeLarge = "L";
  static const String sizeTermLatterSizeExtraLarge = "XL";
  static const String sizeTermLatterSizeDoubleExtraLarge = "XXL";
  static const String sizeTermLatterSizeTripleExtraLarge = "XXXL";
  static const String sizeTermLatterSizeDoubleExtraSmall = "XXS";
  static const String sizeTermLatterSizeTripleExtraSmall = "XXXS";
  static const String sizeTermLatterSizeOneSize = "OS";
  static const String sizeTermLatterSizePetiteSmall = "PS";
  static const String sizeTermLatterSizePetiteMedium = "PM";
  static const String sizeTermLatterSizePetiteLarge = "PL";
  static const String sizeTermLatterSizePetiteExtraLarge = "PXL";
  static const String sizeTermLatterSizeStandard = "ST";
  static const String sizeTermLatterSizeRegular = "REG";
  static const String sizeTermLatterSizeLongTall = "LT";
  static const String sizeTermLatterSizeExtraLongTall = "XLT";
  static const String sizeTermLatterSizeDoubleExtraLongTall = "XXLT";
  static const String sizeTermLatterSizeTripleExtraLongTall = "XXXLT";

  static const String sizeTermNumericSize35 = "35";
  static const String sizeTermNumericSize36 = "36";
  static const String sizeTermNumericSize37 = "37";
  static const String sizeTermNumericSize38 = "38";
  static const String sizeTermNumericSize39 = "39";
  static const String sizeTermNumericSize40 = "40";
  static const String sizeTermNumericSize41 = "41";
  static const String sizeTermNumericSize42 = "42";
  static const String sizeTermNumericSize43 = "43";
  static const String sizeTermNumericSize44 = "44";
  static const String sizeTermNumericSize45 = "45";
  static const String sizeTermNumericSize46 = "46";
  static const String sizeTermNumericSize47 = "47";
  static const String sizeTermNumericSize48 = "48";
  static const String sizeTermNumericSize49 = "49";
  static const String sizeTermNumericSize50 = "50";
  static const String sizeTermNumericSize51 = "51";
  static const String sizeTermNumericSize52 = "52";
  static const String sizeTermNumericSize53 = "53";
  static const String sizeTermNumericSize54 = "54";
  static const String sizeTermNumericSize55 = "55";
  static const String sizeTermNumericSize56 = "56";
  static const String sizeTermNumericSize57 = "57";
  static const String sizeTermNumericSize58 = "58";
  static const String sizeTermNumericSize59 = "59";
  static const String sizeTermNumericSize60 = "60";

  static const String productGenderMan = "Man";
  static const String productGenderWoman = "Woman";
  static const String productGenderBoth = "Both";

  static const String productStatusPending = "Pending";
  static const String productStatusAvailable = "Available";
  static const String productStatusRemoved = "Removed";
  static const String productStatusOutOfStock = "Out_Of_Stock";

  static const String keyCreatedAt = "createdAt";
  static const String keyId = "objectId";

  static const String keyAuthor = "author";
  static const String keyAuthorId = "authorId";

  static const String keyCategory = "category";
  static const String keyCategoryId = "categoryId";

  static const String keySubCategory = "subCategory";
  static const String keySubCategoryId = "subCategoryId";

  static const String keyHasVariation = "hasVariation";
  static const String keyAttributes = "attributes";
  static const String keyColors = "colors";
  static const String keySizes = "sizes";
  static const String keyVariations = "variations";
  static const String keyProductType = "productType";

  static const String keyItemStatus = "status";
  static const String keyItemName = "name";
  static const String keyItemPrice = "price";
  static const String keyItemOldPrice = "oldPrice";
  static const String keyShippingPrice = "shippingPrice";
  static const String keyItemGender = "gender";
  static const String keyItemCurrency = "currency";
  static const String keyItemQuantity = "quantity";
  static const String keyItemSizes = "sizes";
  static const String keyItemDescription = "description";
  static const String keyItemDelivery = "delivery";

  static const String keyFavorites = "favorites";
  static const String keyRelated = "related";

  static const String keyPictures = "gallery";
  static const String keyImage = "image";

  static const String keyPurchaseQuantity = "purchaseQuantity";

  String? get getId => get<String>(keyId);

  UserModel? get getAuthor => get<UserModel>(keyAuthor);
  set setAuthor(UserModel author) => set<UserModel>(keyAuthor, author);

  String? get getAuthorId => get<String>(keyAuthorId);
  set setAuthorId(String authorId) => set<String>(keyAuthorId, authorId);

  ProductCategoryModel? get getCategory
            => get<ProductCategoryModel>(keyCategory);
  set setCategory(ProductCategoryModel category)
            => set<ProductCategoryModel>(keyCategory, category);

  ProductSubCategoryModel? get getSubCategory
                        => get<ProductSubCategoryModel>(keySubCategory);
  set setSubCategory(ProductSubCategoryModel category)
                        => set<ProductSubCategoryModel>(keySubCategory, category);

  String? get getCategoryId => get<String>(keyCategoryId);
  set setCategoryId(String categoryId) => set<String>(keyCategoryId, categoryId);

  String? get getSubCategoryId => get<String>(keySubCategoryId);
  set setSubCategoryId(String subCategoryId)
                        => set<String>(keySubCategoryId, subCategoryId);

  String? get getType => get<String>(keyProductType);
  set setType(String type) => set<String>(keyProductType, type);

  String? get getName => get<String>(keyItemName);
  set setName(String name) => set<String>(keyItemName, name);

  String? get getStatus => get<String>(keyItemStatus);
  set setStatus(String status) => set<String>(keyItemStatus, status);

  String? get getPrice => get<String>(keyItemPrice);
  set setPrice(String price) => set<String>(keyItemPrice, price);

  String? get getOldPrice => get<String>(keyItemOldPrice);
  set setOldPrice(String price) => set<String>(keyItemOldPrice, price);

  String? get getShippingPrice => get<String>(keyShippingPrice);
  set setShippingPrice(String price) => set<String>(keyShippingPrice, price);

  String? get getItemGender => get<String>(keyItemGender);
  set setItemGender(String gender) => set<String>(keyItemGender, gender);

  String? get getCurrency => get<String>(keyItemCurrency);
  set setCurrency(String currency) => set<String>(keyItemCurrency, currency);

  int? get getQuantity => get<int>(keyItemQuantity);
  set setQuantity(int quantity) => set(keyItemQuantity, quantity);
  set removeQuantity(int quantity) => setDecrement(keyItemQuantity, quantity);

  List<dynamic>? get getSizes{

    List<dynamic>? sizes = get<List<dynamic>>(keySizes);
    if(sizes != null && sizes.isNotEmpty){
      return sizes;
    } else {
      return [];
    }
  }
  set setSizes(String size) => setAddUnique(keySizes, size);
  set setAllSizes(List<dynamic> sizes) => setAddAllUnique(keySizes, sizes);
  set removeSizes(String size) => setRemove(keySizes, size);
  set removeAllSizes(List<dynamic> sizes) => setRemoveAll(keySizes, sizes);

  List<dynamic>? get getColors{

    List<dynamic>? colors = get<List<dynamic>>(keyColors);
    if(colors != null && colors.isNotEmpty){
      return colors;
    } else {
      return [];
    }
  }
  set setColors(String color) => setAddUnique(keyColors, color);
  set setAllColors(List<dynamic> colors) => setAddAllUnique(keyColors, colors);
  set removeColors(String color) => setRemove(keyColors, color);
  set removeAllColors(List<dynamic> colors) => setRemoveAll(keyColors, colors);

  String? get getDescription => get<String>(keyItemDescription);
  set setDescription(String description)
                  => set<String>(keyItemDescription, description);

  String? get getDelivery => get<String>(keyItemDelivery);
  set setDelivery(String delivery) => set<String>(keyItemDelivery, delivery);

  List<dynamic>? get getFavorites{

    List<dynamic>? favorites = get<List<dynamic>>(keyFavorites);
    if(favorites != null && favorites.isNotEmpty){
      return favorites;
    } else {
      return [];
    }
  }
  set setFavorites(String favorite) => setAddUnique(keyFavorites, favorite);
  set setAllFavorites(List<dynamic> favorites)
                                => setAddAll(keyFavorites, favorites);
  set removeFavorites(String favorite) => setRemove(keyFavorites, favorite);

  List<dynamic>? get getRelated{

    List<dynamic>? related = get<List<dynamic>>(keyRelated);
    if(related != null && related.isNotEmpty){
      return related;
    } else {
      return [];
    }
  }
  set setRelated(String related) => setAddUnique(keyRelated, related);
  set setAllRelated(List<dynamic> related)
                                => setAddAll(keyRelated, related);
  set removeRelated(String related) => setRemove(keyRelated, related);

  int? get getPurchaseQuantity => get<dynamic>(keyPurchaseQuantity);
  set setPurchaseQuantity(int quantity)
                                => set<int>(keyPurchaseQuantity, quantity);

  ParseFileBase? get getImage => get<ParseFileBase>(keyImage);
  set setImage(ParseFileBase parseFileBase) => set<ParseFileBase>(keyImage, parseFileBase);

  ParseRelation<ParseObject> get getPictures => getRelation(keyPictures);
  set setPictures(List<ParseObject> pictures)
                                  => addRelation(keyPictures, pictures);
  set removePicture(List<ParseObject> pictures)
                                  => removeRelation(keyPictures, pictures);

  bool? get getHasVariation => get<bool>(keyHasVariation);
  set setHasVariation(bool value) => set<bool>(keyHasVariation, value);

  List<dynamic>? get getAttributes{

    List<dynamic>? attributes = get<List<dynamic>>(keyAttributes);
    if(attributes != null && attributes.isNotEmpty){
      return attributes;
    } else {
      return [];
    }
  }
  set setAttributes(String attribute) => setAddUnique(keyAttributes, attribute);
  set setAllAttributes(List<dynamic> attributes)
                                      => setAddAllUnique(keyAttributes, attributes);
  set removeAttributes(String attribute) => setRemove(keyAttributes, attribute);
  set removeAllAttributes(List<dynamic> attributes)
                                     => setRemoveAll(keyAttributes, attributes);


  ParseRelation<ParseObject> get getVariations => getRelation(keyVariations);
  set setVariations(List<ParseObject> variations)
                                    => addRelation(keyVariations, variations);
  set removeVariation(List<ParseObject> variations)
                                    => removeRelation(keyVariations, variations);

}