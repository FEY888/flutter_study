

import 'package:json_annotation/json_annotation.dart';
part 'pagination_params.g.dart';

@JsonSerializable()
class PaginationParams {
  final String? after;
  final int? count;

  const PaginationParams({
     this.after,
     this.count,
});

  PaginationParams copyWith({
    String? after,
    int? count,
}) {
    return PaginationParams(
      after: after ?? this.after,
      count: count ?? this.count,
    );
  }




  factory PaginationParams.fromJson(Map<String, dynamic> json)
  => _$PaginationParamsFromJson(json);

  // PaginationParams 클래스안의 after count를 json 형태로 변환해서 보내는법
  Map<String, dynamic> toJson() => _$PaginationParamsToJson(this);

}

