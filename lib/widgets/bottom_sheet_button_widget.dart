// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';




import '../utilities/main_utilities/colors.dart';
import 'custom_widgets/button_with_icon.dart';class BottomSheetButton extends StatelessWidget {

  String buttonText;
  IconData? icon;
  Color? iconColor;
  Function()? onTap;
  Color? textColor;

  BottomSheetButton({
    Key? key,
    required this.buttonText,
    this.icon,
    this.iconColor,
    this.onTap,
    this.textColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ButtonWithIcon(
          text: buttonText,
          // icon: icon,
          iconColor: iconColor ?? kContentColorDarkTheme,
          height: 40,
          marginRight: 10,
          marginLeft: 10,
          borderRadius: 5,
          backgroundColor: kTransparentColor,
          mainAxisAlignment: MainAxisAlignment.start,
          textColor: textColor ?? kContentColorDarkTheme,
          fontSize: 18,
          fontWeight: FontWeight.w500,
          onTap: onTap ?? (){},
        ),
        Divider(color: kContentColorDarkTheme.withOpacity(0.2),),
      ],
    );
  }
}
