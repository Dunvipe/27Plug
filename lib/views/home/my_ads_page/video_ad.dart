// ignore_for_file: must_be_immutable

import 'dart:async';
import 'dart:math';

import 'package:challenge/views/home/my_ads_page/video_ad_player.dart';
import 'package:flutter/material.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

import '../../../configurations/global_config.dart';
import '../../../models/AdModel.dart';
import '../../../utilities/helper_classes/main_helper.dart';
import '../../../widgets/custom_widgets/container_with_corner.dart';
import '../../../widgets/custom_widgets/text_with_tap.dart';

class VideoAd extends StatefulWidget {

  AdModel? ad;
  VoidCallback? onVideoEnd;
  VoidCallback? onOptOut;

  VideoAd({Key? key,
    this.ad,
    this.onVideoEnd,
    this.onOptOut,
  }) : super(key: key);

  @override
  State<VideoAd> createState() => _VideoAdState();
}

class _VideoAdState extends State<VideoAd> {
  get size => MediaQuery.of(context).size;

  List<dynamic> videoAdList = [];

  late Timer _optOutTimer;

  int optOutDelay = Config.oupOutTimeDelay;
  bool isOptOutVisible = false;

  _getAllVideoAds() async {
    QueryBuilder<AdModel> query = QueryBuilder<AdModel>(AdModel());
    query.whereEqualTo(AdModel.keyType, AdModel.adTypeVideo);
    query.whereEqualTo(AdModel.keyActive, true);

    ParseResponse response = await query.query();

    if(response.success && response.results != null){
      setState(() {
        videoAdList = response.results!;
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
      _getAllVideoAds();
    }
    // _optOutTimeCounter();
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
    return videoAdList.isNotEmpty || widget.ad != null
        ? Stack(
          children: [
            _showVideoAd(),
            _topLeftElement(isVisible: !isOptOutVisible, child: counter()),
            _topLeftElement(isVisible: isOptOutVisible, child: closeAdButton()),
          ],
        ) : const SizedBox();
  }

  Widget _showVideoAd(){
    late AdModel ad;

    if(widget.ad != null){
      ad = widget.ad!;
    } else {
      if(videoAdList.length > 1){
        ad = videoAdList[
        Random().nextInt(videoAdList.length)];
      }else{
        ad = videoAdList[0];
      }
    }

    return ContainerCorner(
      width: size.width,
      height: size.height,
      borderWidth: 0,
      color: Colors.black.withOpacity(0.9), // 50% opacity
      child: SafeArea(
        child: VideoAdPlayer(
          ad: ad,
          onVideoEnd: widget.onVideoEnd ?? (){},
          onVideoStart: () => _optOutTimeCounter(),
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
