class StationsResponse {
  final GetAllStations? getAllStations;

  StationsResponse({this.getAllStations});

  factory StationsResponse.fromJson(Map<String, dynamic> json) {
    return StationsResponse(
      getAllStations: json['data']?['getAllStations'] != null
          ? GetAllStations.fromJson(json['data']['getAllStations'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "data": {
        "getAllStations": getAllStations?.toJson(),
      }
    };
  }
}

class GetAllStations {
  final ResponseInfo? response;
  final PageInfo? page;
  final List<Station>? data;

  GetAllStations({this.response, this.page, this.data});

  factory GetAllStations.fromJson(Map<String, dynamic> json) {
    return GetAllStations(
      response: json['response'] != null
          ? ResponseInfo.fromJson(json['response'])
          : null,
      page: json['page'] != null ? PageInfo.fromJson(json['page']) : null,
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => Station.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "response": response?.toJson(),
      "page": page?.toJson(),
      "data": data?.map((e) => e.toJson()).toList(),
    };
  }
}

class ResponseInfo {
  final String? id;
  final bool? status;
  final int? code;
  final String? message;

  ResponseInfo({this.id, this.status, this.code, this.message});

  factory ResponseInfo.fromJson(Map<String, dynamic> json) {
    return ResponseInfo(
      id: json['id'],
      status: json['status'],
      code: json['code'],
      message: json['message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "status": status,
      "code": code,
      "message": message,
    };
  }
}

class PageInfo {
  final int? number;
  final bool? hasNextPage;
  final bool? hasPreviousPage;
  final int? currentPageNumber;
  final int? nextPageNumber;
  final int? previousPageNumber;
  final int? numberOfPages;
  final int? totalElements;
  final List<int>? pagesNumberArray;

  PageInfo({
    this.number,
    this.hasNextPage,
    this.hasPreviousPage,
    this.currentPageNumber,
    this.nextPageNumber,
    this.previousPageNumber,
    this.numberOfPages,
    this.totalElements,
    this.pagesNumberArray,
  });

  factory PageInfo.fromJson(Map<String, dynamic> json) {
    return PageInfo(
      number: json['number'],
      hasNextPage: json['hasNextPage'],
      hasPreviousPage: json['hasPreviousPage'],
      currentPageNumber: json['currentPageNumber'],
      nextPageNumber: json['nextPageNumber'],
      previousPageNumber: json['previousPageNumber'],
      numberOfPages: json['numberOfPages'],
      totalElements: json['totalElements'],
      pagesNumberArray:
      (json['pagesNumberArray'] as List<dynamic>?)?.map((e) => e as int).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "number": number,
      "hasNextPage": hasNextPage,
      "hasPreviousPage": hasPreviousPage,
      "currentPageNumber": currentPageNumber,
      "nextPageNumber": nextPageNumber,
      "previousPageNumber": previousPageNumber,
      "numberOfPages": numberOfPages,
      "totalElements": totalElements,
      "pagesNumberArray": pagesNumberArray,
    };
  }
}

class Station {
  final String? id;
  final String? uniqueId;
  final String? name;
  final String? code;
  final double? latitude;
  final double? longitude;
  final String? openingHours;
  final String? closingHours;
  final String? amenities;
  final String? phoneNumber;
  final String? email;
  final String? createdDate;

  Station({
    this.id,
    this.uniqueId,
    this.name,
    this.code,
    this.latitude,
    this.longitude,
    this.openingHours,
    this.closingHours,
    this.amenities,
    this.phoneNumber,
    this.email,
    this.createdDate,
  });

  factory Station.fromJson(Map<String, dynamic> json) {
    return Station(
      id: json['id'],
      uniqueId: json['uniqueId'],
      name: json['name'],
      code: json['code'],
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      openingHours: json['openingHours'],
      closingHours: json['closingHours'],
      amenities: json['amenities'],
      phoneNumber: json['phoneNumber'],
      email: json['email'],
      createdDate: json['createdDate'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "uniqueId": uniqueId,
      "name": name,
      "code": code,
      "latitude": latitude,
      "longitude": longitude,
      "openingHours": openingHours,
      "closingHours": closingHours,
      "amenities": amenities,
      "phoneNumber": phoneNumber,
      "email": email,
      "createdDate": createdDate,
    };
  }
}
