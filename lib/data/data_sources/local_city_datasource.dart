import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:weatherfy/core/constants/asset_paths.dart';
import 'package:weatherfy/data/models/city_model.dart';

abstract class LocalCityDataSource {
  Future<List<CityModel>> getCitiesFromJson();
}

class LocalCityDataSourceImpl implements LocalCityDataSource {
  @override
  Future<List<CityModel>> getCitiesFromJson() async {
    final jsonString = await rootBundle.loadString(AssetPaths.citiesJson);
    final jsonList = json.decode(jsonString) as List;
    return CityModel.fromJsonList(jsonList);
  }
}