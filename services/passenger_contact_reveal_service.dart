import 'base_api_service.dart';

enum PassengerRevealField {
  email('email'),
  mobile('mobile');

  const PassengerRevealField(this.queryValue);
  final String queryValue;
}

class RevealedPassengerContact {
  final String? email;
  final String? mobile;

  const RevealedPassengerContact({this.email, this.mobile});

  factory RevealedPassengerContact.fromJson(Map<String, dynamic> json) {
    return RevealedPassengerContact(
      email: json['email'] as String?,
      mobile: json['mobile'] as String?,
    );
  }
}

class PassengerContactRevealService extends BaseApiService {
  static const _passengersRoute = '/reservations/v1/passengers';

  Future<RevealedPassengerContact> revealContactFields(
    int passengerId, {
    required List<PassengerRevealField> fields,
  }) async {
    final selectedFields = fields
        .map((field) => field.queryValue)
        .toSet()
        .join(',');

    final response = await get(
      '$_passengersRoute/$passengerId/reveal',
      params: {'fields': selectedFields},
      config: {'cache': false, 'refresh': true},
    );

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Invalid passenger reveal response.');
    }

    final data = response['data'] as Map;
    final rawFields = data['fields'];
    if (rawFields is! Map) {
      throw Exception('Invalid passenger reveal fields payload.');
    }

    return RevealedPassengerContact.fromJson(
      Map<String, dynamic>.from(rawFields),
    );
  }
}
