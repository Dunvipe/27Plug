import 'package:flutter/material.dart';

import '../../utilities/helper_classes/main_helper.dart';
import '../../utilities/main_utilities/colors.dart';
import '../custom_widgets/container_with_corner.dart';
import '../custom_widgets/text_with_tap.dart';

class CheckBoxSelection extends StatelessWidget {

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

  const CheckBoxSelection({
    Key? key,
    required this.context,
    required this.text,
    required this.onTap,
    this.width,
    this.isSelected = false,
    this.textFontWeight,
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
    return ConstrainedBox(
      constraints: BoxConstraints.loose(size),
      child: ContainerCorner(
        marginRight:marginRight ?? size.width / 30,
        onTap: onTap ?? (){},
        width: width,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isSelected
                ? Icons.check_box
                : Icons.check_box_outline_blank,
              color: isSelected
                ? kPrimaryColor
                : MainHelper.getColorStandard(),
              size: size.height * 0.022,
            ),
            Expanded(
              child: TextWithTap(
                text,
                marginLeft: 4,
                marginTop: textVerticalMargin ?? 0,
                marginRight: textHorizontalMargin ?? 0,
                marginBottom: textVerticalMargin ?? 0,
                fontWeight: textFontWeight,
                fontSize: textFontSize,
              ),
            ),
          ],
        ),
      ),
    );
  }

}
