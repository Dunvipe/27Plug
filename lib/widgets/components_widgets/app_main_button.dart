import 'package:flutter/material.dart';

import '../../utilities/main_utilities/colors.dart';
import '../../utilities/main_utilities/size.dart';
import '../custom_widgets/container_with_corner.dart';
import '../custom_widgets/text_with_tap.dart';

class AppMainButton extends StatelessWidget {
  
  final Function()? onPressed;
  final String buttonText;
  
  const AppMainButton({super.key,
    required this.buttonText,
    this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ContainerCorner(
      radiusBottomRight: 20,
      borderWidth: 2,
      imageDecoration: "assets/images/white_btn.png",
      radiusTopLeft: 20,
      marginTop: screenSize.width / 20,
      height: screenSize.height * 0.05,
      marginLeft: screenSize.width / 10,
      marginRight: screenSize.width / 10,
      width: screenSize.width,
      onTap: onPressed,
      child: Center(
        child: TextWithTap(
          buttonText.toUpperCase(),
          color: kPrimaryColor,
          fontWeight: FontWeight.w900,
          fontSize: screenSize.height * 0.02,
        ),
      ),
    );
  }
}
