// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import '../../utilities/helper_classes/actions_helper.dart';
import '../../utilities/helper_classes/main_helper.dart';
import '../models/ProductModel.dart';
import 'components_widgets/custom_container.dart';
import 'components_widgets/custom_text.dart';


class ProductWidget extends StatelessWidget {

  BuildContext context;
  ProductsModel product;
  Function()? onTap;
  Function()? onIconTap;
  bool? isFavorite;
  double? imageHeight;
  double? height;
  double? width;

  ProductWidget(
    {Key? key,
    required this.product,
    required this.context,
    this.onTap,
    this.onIconTap,
    this.isFavorite,
    this.imageHeight,
    this.height,
    this.width,
  }) : super(key: key);

  get size => MediaQuery.of(context).size;

  @override
  Widget build(BuildContext context) {
    return  GestureDetector(
      onTap: onTap ?? (){},
      child: CustomContainer(
        height: height,
        width: width,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ActionsHelper.productImageWidget(
                    product, size.width * 0.5,
                    imageHeight ?? size.height * 0.25),
              ),
              Padding(
                padding: const EdgeInsets.only(top:5.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            product.getName ?? "",
                            textAlign: TextAlign.start,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            fontWeight: FontWeight.w600,
                            fontSize: size.height * 0.017,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top:0.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Visibility(
                                  visible: product.getOldPrice != null
                                      && product.getOldPrice!.isNotEmpty,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      CustomText(
                                        '\$${product.getOldPrice}',
                                        // marginRight: 7,
                                        fontSize: size.height * 0.019,
                                      ),
                                      CustomContainer(
                                        width: 25,
                                        color: MainHelper.getColorStandard(),
                                        /*marginRight: 7,
                                        marginLeft: 7,*/
                                        borderWidth: 0.5,
                                      )
                                    ],
                                  ),
                                ),
                                CustomText(
                                  '\$${product.getPrice}',
                                  color: Colors.red,
                                  fontSize: size.height * 0.018,
                                  marginRight: 5,
                                  marginLeft: 5,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: onIconTap ?? () {},
                      child: Icon(
                        isFavorite ?? false
                            ? Icons.star
                            : Icons.star_outline,
                        color: MainHelper.getColorStandard(),
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ]
        ),
      ),
    );
  }
}
