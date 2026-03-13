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
    final url = Uri.parse('${ApiConstants.geocodingBaseUrl}/search')
        .replace(queryParameters: {
      'q': query,
      'limit': '8',
      'format': 'json',
      'addressdetails': '1',
      'featuretype': 'city',
    });

    final response = await http.get(url, headers: {
      // Nominatim требует User-Agent
      'User-Agent': 'Weatherfy/1.0',
    });

    if (response.statusCode == 200) {
      final jsonList = json.decode(response.body) as List;
      return GeocodingResultModel.fromNominatimList(jsonList);
    } else {
      throw Exception('Failed to load cities: ${response.statusCode}');
    }
  }
}