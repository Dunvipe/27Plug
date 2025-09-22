// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../utilities/main_utilities/colors.dart';
import 'components_widgets/custom_container.dart';


class CameraButtons extends StatefulWidget {

  Function()? onCameraSwitch;
  Function()? onCapture;
  Function()? onStopCapture;
  Function()? onPickFromGallery;
  bool isRecording;

  CameraButtons({
    Key? key,
    this.onCameraSwitch,
    this.onCapture,
    this.onStopCapture,
    this.onPickFromGallery,
    this.isRecording = false,
  }) : super(key: key);

  @override
  State<CameraButtons> createState() => _CameraButtonsState();
}

class _CameraButtonsState extends State<CameraButtons> {
  get size => MediaQuery.of(context).size;

  @override
  Widget build(BuildContext context) {
    return widget.isRecording
      ? _stopRecordButton()
      : _recordButton();
  }

  Widget _recordButton(){
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom:size.height * 0.1),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Visibility(
                visible: widget.onCameraSwitch != null,
                child: CustomContainer(
                  onTap: widget.onCameraSwitch,
                  child: Image.asset(
                    "assets/images/ic_camera_switch.png",
                    color: Colors.white,
                    width: 33,
                    height: 33,
                  ),
                ),
              ),
              CustomContainer(
                onTap: widget.onCapture,
                width: 75,
                height: 75,
                borderColor: Colors.white,
                borderWidth: 4,
                borderRadius: 50,
                marginRight: size.width * 0.15,
                marginLeft: size.width * 0.15,
                child: const CustomContainer(
                  width: 70,
                  height: 70,
                  borderRadius: 50,
                  color: kButtonTextColor,
                  marginAll: 4,
                ),
              ),
              Visibility(
                visible: widget.onPickFromGallery != null,
                child: CustomContainer(
                  onTap: widget.onPickFromGallery,
                  child: SvgPicture.asset(
                    "assets/svg/foto.svg",
                    color: Colors.white,
                    width: 33,
                    height: 33,
                  ),
                ),
              ),
            ],
          ),
        )
      ],
    );
  }

  Widget _stopRecordButton(){
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom:size.height * 0.1),
          child: GestureDetector(
            onTap: widget.onStopCapture,
            child: CustomContainer(
              width: 75,
              height: 75,
              borderColor: Colors.white,
              borderWidth: 4,
              borderRadius: 50,
              marginRight: size.width * 0.15,
              marginLeft: size.width * 0.15,
              child: const Center(
                child: CustomContainer(
                  width: 20,
                  height: 20,
                  // borderRadius: 50,
                  color: kButtonTextColor,
                  marginAll: 4,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
