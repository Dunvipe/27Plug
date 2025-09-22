import 'package:flutter/material.dart';

import '../../utilities/helper_classes/main_helper.dart';
import '../custom_widgets/text_with_tap.dart';

class FormTitle extends StatelessWidget {

  final String text;
  final double? fontSize;
  final Color? color;

  const FormTitle({
    Key? key,
    required this.text,
    this.fontSize,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

    return TextWithTap(
      text,
      fontSize: fontSize ?? size.width / 13,
      fontWeight: FontWeight.w500,
      color: color ?? MainHelper.getColorStandard(),
      textAlign: TextAlign.left,
    );
  }
}
