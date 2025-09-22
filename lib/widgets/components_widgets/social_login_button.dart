import 'package:challenge/utilities/main_utilities/size.dart';
import 'package:flutter/material.dart';

import '../../utilities/main_utilities/colors.dart';
import '../custom_widgets/text_with_tap.dart';
import 'custom_container.dart';

class SocialLoginButton extends StatelessWidget {

  final Function()? onTap;
  final String buttonText;
  final String? pngButtonIcon;
  final Color? iconColor;

  const SocialLoginButton({
   super.key,
   required this.buttonText,
   this.iconColor,
   this.onTap,
   this.pngButtonIcon,
  });

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      onTap: onTap,
      height: screenSize.height * 0.054,
      marginTop: 20,
      color: kTransparentColor,
      borderRadius: 10,
      borderColor: kContentColorDarkTheme,
      child: Stack(
        children: [
          if (pngButtonIcon != null)
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 20.0, right: 15),
                  child: Image.asset(
                    pngButtonIcon!,
                    width: screenSize.width * 0.06,
                    height: screenSize.width * 0.06,
                    color: iconColor,
                  ),
                ),
              ],
            ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Center(
                child: TextWithTap(
                  buttonText,
                  color: kContentColorDarkTheme,
                  fontSize: 14,
                  marginLeft: 10,
                  fontWeight: FontWeight.bold,
                  marginTop: 3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
