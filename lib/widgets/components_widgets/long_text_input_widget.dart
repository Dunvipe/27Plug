// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


import '../../utilities/helper_classes/main_helper.dart';
import 'custom_container.dart';
import 'custom_text.dart';

class LongTextInput extends StatelessWidget {

  String? hintText;
  TextEditingController? inputController;
  TextInputType? inputType;
  String? labelText;
  bool? isLabelVisible;
  bool? obscureText;
  double? marginLeft;
  double? marginRight;

  LongTextInput({
    Key? key,
    required this.inputController,
    this.hintText,
    this.inputType,
    this.labelText,
    this.obscureText,
    this.isLabelVisible,
    this.marginLeft,
    this.marginRight,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

    return Padding(
      padding: EdgeInsets.only(top: size.width * 0.02,),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Visibility(
            visible: isLabelVisible ?? true,
            child: CustomText(
              hintText ?? '',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              marginLeft: marginLeft ?? 0,
              marginRight: marginRight ?? 0,
            ),
          ),
          CustomContainer(
            borderRadius: 5,
            color: MainHelper.getColorStandard().withOpacity(0.06),
            marginTop: size.width * 0.01,
            // marginBottom: size.width / 30,
            marginLeft: marginLeft ?? 0,
            marginRight: marginRight ?? 0,
            width: size.width,
            child: Padding(
              padding: const EdgeInsets.only(right:10.0, left:10.0,bottom:10),
              child: TextFormField(
                controller: inputController,
                maxLength: 500,
                minLines: 1,
                maxLines: 100,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                style: TextStyle(
                  color: MainHelper.getColorStandard(),
                ),
                keyboardType: TextInputType.multiline,
                validator: (value) {
                  return null;
                },
                decoration: InputDecoration(
                  hintText: hintText,
                  focusedBorder: InputBorder.none,
                  border: InputBorder.none,
                  hintStyle: GoogleFonts.poppins(
                      color: MainHelper.getColorStandard().withOpacity(0.3),
                      fontSize: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
