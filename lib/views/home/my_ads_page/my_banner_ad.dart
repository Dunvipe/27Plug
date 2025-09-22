// ignore_for_file: must_be_immutable
import 'dart:math';

import 'package:challenge/widgets/custom_widgets/container_with_corner.dart';
import 'package:flutter/material.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../models/AdModel.dart';

class MyBannerAd extends StatefulWidget {

  AdModel? ad;
  MyBannerAd({Key? key, this.ad}) : super(key: key);

  @override
  State<MyBannerAd> createState() => _MyBannerAdState();
}

class _MyBannerAdState extends State<MyBannerAd> {
  get size => MediaQuery.of(context).size;

  List<dynamic> bannerList = [];

  _getAllBanners() async {
    QueryBuilder<AdModel> query = QueryBuilder<AdModel>(AdModel());
    query.whereEqualTo(AdModel.keyType, AdModel.adTypeBanner);
    query.whereEqualTo(AdModel.keyActive, true);

    ParseResponse response = await query.query();

    if(response.success && response.results != null){
      setState(() {
        bannerList = response.results!;
      });
    }
  }

  @override
  void initState() {
    if(widget.ad == null){
      _getAllBanners();
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return bannerList.isNotEmpty || widget.ad != null
        ? _showBanner() : const SizedBox();
  }

  Widget _showBanner(){
    late AdModel ad;

    if(widget.ad != null){
      ad = widget.ad!;
    } else {
      if(bannerList.length > 1){
        ad = bannerList[Random().nextInt(bannerList.length)];
      }else{
        ad = bannerList[0];
      }
    }

    return ContainerCorner(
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
    );
  }

}
