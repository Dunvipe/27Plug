// ignore_for_file: must_be_immutable
import 'package:flutter/material.dart';

import '../utilities/main_utilities/colors.dart';
import '../utilities/main_utilities/size.dart';
import 'components_widgets/custom_container.dart';


class TopRoundedContainer extends StatelessWidget {

  final Widget child;
  final double? paddingTop;
  final double? paddingLeft;
  final double? paddingRight;
  final double? paddingBottom;
  final double? paddingAll;
  final bool? marginTopEnabled;
  final Color? backgroundColor;
  final double? height;
  final double? width;
  final bool? isCornerColored;

  const TopRoundedContainer({
    Key? key,
    required this.child,
    this.paddingBottom,
    this.paddingLeft,
    this.paddingRight,
    this.paddingTop,
    this.paddingAll,
    this.marginTopEnabled,
    this.backgroundColor,
    this.height,
    this.width,
    this.isCornerColored,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      color: kTransparentColor,
      borderWidth: 0,
      borderColor: kTransparentColor,
      child: CustomContainer(
        color: kTransparentColor,
        height: height,
        width: width,
        radiusTopLeft: kDefaultAppRadius,
        radiusTopRight: kDefaultAppRadius,
        marginTop: marginTopEnabled == false ? 0 : kContentPaddingTop,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            paddingAll ?? paddingLeft ?? 0,
            paddingAll ?? paddingTop ?? 0,
            paddingAll ?? paddingRight ?? 0,
            paddingAll ?? paddingBottom ?? 0,
          ),
          child: child,
        ),
      ),
    );
  }

}
