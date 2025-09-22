import 'package:flutter/material.dart';

import '../utilities/main_utilities/colors.dart';
import 'components_widgets/custom_container.dart';


class TabRow extends StatelessWidget {

  final int position;
  final String imagePath;
  final Size screenSize;
  final int tabIndex;
  
  const TabRow({
    Key? key,
    required this.position,
    required this.imagePath,
    required this.screenSize,
    required this.tabIndex,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      width: screenSize.width * 0.4,
      marginBottom: 5,
      child: Column(
        children: [
          Image.asset(
            imagePath,
            width:screenSize.height * 0.036,
            height:screenSize.height * 0.036,
            color: tabIndex == position
              ? kContentColorDarkTheme
              : kContentColorDarkTheme.withOpacity(0.4),
          ),
        ],
      ),
    );
  }
}
