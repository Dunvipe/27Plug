import 'package:flutter/material.dart';
import '../../utilities/main_utilities/colors.dart';
import '../custom_widgets/text_with_tap.dart';
import 'custom_container.dart';

class OptionSelection extends StatelessWidget {

  final BuildContext context;
  final String text;
  final Function()? onTap;
  final Color textColor;
  final FontWeight? textFontWeight;
  final double? textFontSize;
  final Color? selectedBackgroundColor;
  final bool isSelected;
  final double? width;
  final double? textHorizontalMargin;
  final double? textVerticalMargin;
  final double? textMarginAll;
  final double borderRadius;
  final double? marginRight;

  const OptionSelection({
    Key? key,
    required this.context,
    required this.text,
    required this.onTap,
    this.width,
    this.isSelected = false,
    this.textFontWeight=FontWeight.bold,
    this.textFontSize,
    this.textHorizontalMargin,
    this.textVerticalMargin,
    this.textMarginAll,
    this.borderRadius = 20,
    this.marginRight,
    this.textColor = kPrimaryColor,
    this.selectedBackgroundColor = kPrimaryColor,
  }) : super(key: key);

  get size => MediaQuery.of(context).size;

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      borderRadius: borderRadius,
      color: isSelected
        ? kPrimaryColor
        : kContentColorDarkTheme,
      marginRight:marginRight ?? 10,
      onTap: onTap ?? (){},
      width: width,
      child: Center(
        child: TextWithTap(
          text,
          marginLeft: textHorizontalMargin ?? 0,
          marginTop: textVerticalMargin ?? 0,
          marginRight: textHorizontalMargin ?? 0,
          marginBottom: textVerticalMargin ?? 0,
          fontWeight: textFontWeight,
          fontSize: textFontSize,
          color: isSelected
            ? kContentColorDarkTheme
            : kPrimaryColor,
        ),
      ),
    );
  }
}
