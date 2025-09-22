// ignore_for_file: must_be_immutable

import 'dart:ui';

import 'package:flutter/material.dart';

import '../utilities/helper_classes/main_helper.dart';
import '../utilities/main_utilities/colors.dart';
import '../utilities/main_utilities/size.dart';
import 'components_widgets/custom_container.dart';
import 'components_widgets/custom_text.dart';

class BottomSheetBody extends StatelessWidget {

  Widget bodyContent;
  double height;
  String? title;
  Function()? onDismiss;

  BottomSheetBody({Key? key,
    required this.bodyContent,
    required this.height,
    this.onDismiss,
    this.title,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color.fromRGBO(0, 0, 0, 0.001),
      child: DraggableScrollableSheet(
        initialChildSize: height,
        minChildSize: 0.1,
        maxChildSize: 1.0,
        builder: (_, controller) {
          return StatefulBuilder(builder: (context, setState) {

            var size = MediaQuery.of(context).size;
            
            return Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(kDefaultBottomSheetAppRadius),
                  topRight: Radius.circular(kDefaultBottomSheetAppRadius),
                ),
              ),
              child: Stack(
                children: [
                  CustomContainer(
                    borderWidth: 0,
                    color: kTransparentColor,
                    width: size.width,
                    radiusBottomRight: kDefaultBottomSheetAppRadius,
                    radiusTopLeft: kDefaultBottomSheetAppRadius,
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
                  Scaffold(
                    backgroundColor: kTransparentColor,
                    extendBodyBehindAppBar: true,
                    appBar: AppBar(
                      automaticallyImplyLeading: false,
                      backgroundColor: kTransparentColor,
                      // centerTitle: true,
                      title: CustomText(
                        title ?? "",
                        color: kContentColorDarkTheme,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                      actions: [
                        IconButton(
                            onPressed: onDismiss ?? () =>
                                MainHelper.goBackToPreviousPage(context),
                            icon: const Icon(
                              Icons.close,
                              color: kContentColorDarkTheme,
                              size: 25,
                            ))
                      ],
                    ),
                    body: CustomContainer(
                      radiusTopRight: 20.0,
                      radiusTopLeft: 20.0,
                      height: size.height * height,
                      child: SafeArea(
                        child: SingleChildScrollView(
                          child: bodyContent,
                        ),
                      ),
                    ),
                  )
                ],
              ),
            );
          });
        },
      ),
    );
  }

}
