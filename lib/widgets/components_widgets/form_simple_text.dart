import 'package:challenge/widgets/custom_widgets/text_with_tap.dart';
import 'package:flutter/material.dart';


class FormSimpleText extends StatelessWidget {

  final String text;
  final FontWeight? fontWeight;
  final double? marginTop;
  final double? marginBottom;
  final Function()? onTap;
  final Color? color;
  final double? fontSize;
  final TextAlign? textAlign;

  const FormSimpleText({
    Key? key,
    required this.text,
    this.fontSize,
    this.onTap,
    this.fontWeight,
    this.color,
    this.marginBottom,
    this.marginTop,
    this.textAlign,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextWithTap(
      text, fontWeight: fontWeight,
      color: color,
      fontSize: fontSize,
      marginTop: marginTop ?? 0,
      marginBottom: marginBottom ?? 0,
      onTap: onTap ?? (){},
      textAlign: textAlign,
    );
  }
}
