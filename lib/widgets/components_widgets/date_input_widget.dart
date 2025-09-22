// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../utilities/helper_classes/main_helper.dart';
import 'DateTextFormatter.dart';
import 'custom_container.dart';
import 'custom_text.dart';

class DateInput extends StatelessWidget {

  final String hintText;
  final TextEditingController inputController;
  final TextInputType inputType;
  final String labelText;

  const DateInput({
    Key? key,
    required this.inputController,
    required this.hintText,
    required this.inputType,
    required this.labelText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

    return Padding(
      padding: EdgeInsets.only(top: size.height * 0.02,),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            hintText,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          CustomContainer(
            borderRadius: 5,
            color: MainHelper.getColorStandard().withOpacity(0.06),
            marginTop: size.width * 0.01,
            height: 50,
            width: size.width,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0,right: 8.0),
              child: Center(
                child: TextField(
                  autocorrect: false,
                  obscureText: false,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp("[0-9/]")),
                    LengthLimitingTextInputFormatter(10),
                    DateFormatter(),
                  ],
                  keyboardType: inputType,
                  minLines: 1,
                  textInputAction: TextInputAction.done,
                  textAlign: TextAlign.start,
                  controller: inputController,
                  style: TextStyle(
                    color: MainHelper.getColorStandard(),
                  ),
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: GoogleFonts.poppins(
                        color: MainHelper.getColorStandard().withOpacity(0.3),
                        fontSize: size.width / 28),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
