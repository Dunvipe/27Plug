// ignore_for_file: must_be_immutable
import 'dart:math';

import 'package:challenge/models/AdModel.dart';
import 'package:flutter/material.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../widgets/custom_widgets/container_with_corner.dart';

class MediumImageAd extends StatefulWidget {

  AdModel? ad;
  MediumImageAd({Key? key, this.ad}) : super(key: key);

  @override
  State<MediumImageAd> createState() => _MediumImageAdState();
}

class _MediumImageAdState extends State<MediumImageAd> {
  get size => MediaQuery.of(context).size;

  List<dynamic> mediumImageAdList = [];

  _getAllMediumImageAds() async {
    QueryBuilder<AdModel> query = QueryBuilder<AdModel>(AdModel());
    query.whereEqualTo(AdModel.keyType, AdModel.adTypeMediumImage);
    query.whereEqualTo(AdModel.keyActive, true);

    ParseResponse response = await query.query();

    if(response.success && response.results != null){
      setState(() {
        mediumImageAdList = response.results!;
      });
    }
  }
  
  @override
  void initState() {
    if(widget.ad != null){
      _getAllMediumImageAds();
    }
    super.initState();
  }
  
  @override
  Widget build(BuildContext context) {
    return mediumImageAdList.isNotEmpty || widget.ad != null
        ? _showMediumImageAd() : const SizedBox();
  }

  Widget _showMediumImageAd(){
    late AdModel ad;

    if(widget.ad != null){
      ad = widget.ad!;
    } else {
      if(mediumImageAdList.length > 1){
        ad = mediumImageAdList[Random().nextInt(mediumImageAdList.length)];
      }else{
        ad = mediumImageAdList[0];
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