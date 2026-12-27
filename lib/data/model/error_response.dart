class ErrorResponse {
  List<Errors>? errors;

  ErrorResponse({this.errors});

  ErrorResponse.fromJson(Map<String, dynamic> json) {
    // if (json['errors'] != null) {
    //   errors = <Errors>[];
    //   json['errors'].forEach((v) {
    //     errors!.add(Errors.fromJson(v));
    //   });
    // }
    final dynamic raw = json['errors'];
    if (raw is List) {
      errors = <Errors>[];
      for (final dynamic v in raw) {
        if (v is Map<String, dynamic>) {
          errors!.add(Errors.fromJson(v));
        }
      }
    }
  }

}

class Errors {
  String? code;
  String? message;

  Errors({this.code, this.message});

  Errors.fromJson(Map<String, dynamic> json) {
    code = json['code']?.toString();
    // message = json['message'];
    message = json['message']?.toString();
  }

}

