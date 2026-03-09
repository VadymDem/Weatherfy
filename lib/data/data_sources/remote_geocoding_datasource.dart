import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:weatherfy/core/constants/api_constants.dart';
import 'package:weatherfy/data/models/geocoding_result_model.dart';

abstract class RemoteGeocodingDataSource {
  Future<List<GeocodingResultModel>> searchCitiesByName(String query);
}

class RemoteGeocodingDataSourceImpl implements RemoteGeocodingDataSource {
  @override
  Future<List<GeocodingResultModel>> searchCitiesByName(String query) async {
    final url = Uri.parse('${ApiConstants.openWeatherMapBaseUrl}/direct')
        .replace(queryParameters: {
      'q': query,
      'limit': '8',
      'appid': ApiConstants.openWeatherMapApiKey,
    });

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final jsonList = json.decode(response.body) as List;
      return GeocodingResultModel.fromJsonList(jsonList);
    } else {
      throw Exception('Failed to load cities');
    }
  }
}