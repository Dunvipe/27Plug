// ignore_for_file: must_be_immutable
import 'dart:async';
import 'dart:math';

import 'package:challenge/models/AdModel.dart';
import 'package:flutter/material.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../configurations/global_config.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../widgets/custom_widgets/container_with_corner.dart';
import '../../../widgets/custom_widgets/text_with_tap.dart';

class FullImageAd extends StatefulWidget {

  AdModel? ad;
  VoidCallback? onOptOut;

  FullImageAd({Key? key,this.ad,this.onOptOut}) : super(key: key);

  @override
  State<FullImageAd> createState() => _FullImageAdState();
}

class _FullImageAdState extends State<FullImageAd> {
  get size => MediaQuery.of(context).size;

  List<dynamic> fullScreenImageAdList = [];

  late Timer _optOutTimer;
  int optOutDelay = Config.oupOutTimeDelay;
  bool isOptOutVisible = false;

  _getAllFullScreenAds() async {
    QueryBuilder<AdModel> query = QueryBuilder<AdModel>(AdModel());
    query.whereEqualTo(AdModel.keyType, AdModel.adTypeMediumImage);
    query.whereEqualTo(AdModel.keyActive, true);

    ParseResponse response = await query.query();

    if(response.success && response.results != null){
      setState(() {
        fullScreenImageAdList = response.results!;
      });
    }
  }

  _optOutTimeCounter() {
    _optOutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        optOutDelay -= 1;
      });

      if(optOutDelay == 0){
        setState(() {
          isOptOutVisible = true;
        });

        _optOutTimer.cancel();
      }

    });
  }

  @override
  void initState() {
    if(widget.ad == null){
      _getAllFullScreenAds();
    }
    _optOutTimeCounter();
    super.initState();
  }

  @override
  void dispose() {
    _optOutTimer.cancel();
    super.dispose();
  }

  void optOutAd(){
    if(widget.onOptOut != null){
      widget.onOptOut!() as Function();
    } else {
      MainHelper.hideLoadingDialog(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return fullScreenImageAdList.isNotEmpty || widget.ad != null
        ? Stack(
          children: [
            _showFullScreenImageAd(),
            _topLeftElement(isVisible: !isOptOutVisible, child: counter()),
            _topLeftElement(isVisible: isOptOutVisible, child: closeAdButton()),
          ],
        ) : const SizedBox();
  }

  Widget _showFullScreenImageAd(){
    late AdModel ad;

    if(widget.ad != null){
      ad = widget.ad!;
    } else {
      if(fullScreenImageAdList.length > 1){
        ad = fullScreenImageAdList[
        Random().nextInt(fullScreenImageAdList.length)];
      }else{
        ad = fullScreenImageAdList[0];
      }
    }

    return ContainerCorner(
      width: size.width,
      height: size.height,
      borderWidth: 0,
      color: Colors.black.withOpacity(0.9),
      child: Center(
        child: ContainerCorner(
            borderWidth: 0,
            onTap: (){
              ad.setClick = 1;
              ad.save();

              launchUrl(Uri.parse(ad.getLink!));
            },
            width: size.width * 0.95,
            child: Image.network(
              ad.getFile!.url!,
              fit: BoxFit.cover,
            )
        ),
      ),
    );
  }

  Widget _topLeftElement({
    required bool isVisible,
    required Widget child,
  }){
    return Visibility(
      visible: isVisible,
      child: SafeArea(
        child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(
                right: 20,
                top: 20,
              ),
              child: child,
            )
        ),
      ),
    );
  }

  Widget counter(){
    return ContainerCorner(
      height: 30,
      width: 30,
      color: Colors.grey.withOpacity(0.5),
      borderRadius: 50,
      child: Center(
        child: TextWithTap(
          optOutDelay.toString(),
          color: Colors.white,
          fontSize: size.height * 0.02,
        ),
      ),
    );
  }

  Widget closeAdButton(){
    return ContainerCorner(
      onTap: () => optOutAd(),
      height: 30,
      width: 30,
      color: Colors.grey.withOpacity(0.5),
      borderRadius: 50,
      child: Center(
        child: Icon(
          Icons.close,
          size: size.height * 0.022,
          color: Colors.white,
        ),
      ),
    );
  }
  
}