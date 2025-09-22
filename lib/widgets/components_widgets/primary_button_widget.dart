import 'package:flutter/material.dart';
import '../../utilities/helper_classes/main_helper.dart';
import '../../utilities/main_utilities/colors.dart';
import 'custom_container.dart';
import 'custom_text.dart';

class PrimaryButton extends StatelessWidget {

  final BuildContext context;
  final String buttonText;
  final VoidCallback onPressed;
  final Color textColor;
  final FontWeight? textFontWeight;
  final double? textFontSize;
  final Color? backgroundColor;
  final EdgeInsets padding;
  final double? height;
  final double? width;
  final double? marginBottom;
  final double? marginHorizontal;
  final double? marginVertical;
  final double? marginAll;
  final double borderWidth;
  final Color? borderColor;
  final List<Color>? bgColors;
  final double? borderRadius;
  final String? imagePath;

  const PrimaryButton({
    Key? key,
    required this.context,
    required this.buttonText,
    required this.onPressed,
    this.borderColor,
    this.borderWidth = 2,
    this.borderRadius,
    this.textFontWeight,
    this.textFontSize,
    this.height,
    this.width,
    this.marginBottom,
    this.marginAll,
    this.marginHorizontal,
    this.marginVertical,
    this.textColor = kPrimaryColor,
    this.backgroundColor,
    this.imagePath,
    this.padding = const EdgeInsets.all(20 * 0.75), this.bgColors,
  }) : super(key: key);

  get size => MediaQuery.of(context).size;

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      borderRadius: borderRadius ?? 10,
      borderWidth: borderWidth,
      borderColor: borderColor ?? kTransparentColor,
      color: backgroundColor ?? (MainHelper.isDarkMode(context)
        ? kContentColorDarkTheme
        : kContentColorLightTheme),
      height: height ?? size.height * 0.05,
      width: width ?? size.width,
      onTap: onPressed,
      marginBottom: marginVertical ?? marginBottom ?? 0,
      marginRight: marginHorizontal ?? 0,
      marginLeft: marginHorizontal ?? 0,
      marginTop: marginVertical ?? 0,
      child: imagePath == null
        ? Center(
          child: CustomText(
            buttonText,
            color: textColor,
            fontWeight: textFontWeight ?? FontWeight.w700,
            fontSize: textFontSize ?? 16,
          ),)
       : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomText(
              buttonText,
              color: MainHelper.isDarkMode(context)
                  ? textColor : kContentColorDarkTheme,
              fontWeight: textFontWeight ?? FontWeight.w700,
              fontSize: textFontSize ?? 16,
            ),
            const SizedBox(width: 4,),
            Image.asset(
              imagePath!, height: 25,color: Colors.white,),
          ],
      ),
    );
  }
}
