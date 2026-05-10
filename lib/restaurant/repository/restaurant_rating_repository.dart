
import 'package:actual/common/dio/dio.dart';
import 'package:actual/common/model/cursor_pagination_model.dart';
import 'package:actual/common/model/pagination_params.dart';
import 'package:actual/common/repository/base_pagination_repository.dart';
import 'package:actual/rating/model/rating_model.dart';
import 'package:dio/dio.dart' hide Headers;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/http.dart';

import '../../common/const/data.dart';

part 'restaurant_rating_repository.g.dart';

//  URL에서 어떤 레스토랑에 대해서 요청을 할건지 지정을 해줘야하기때문에 family를 쓴다.
final restaurantRatingRepositoryProvider = Provider.family<RestaurantRatingRepository, String>((ref, id) {

  final dio = ref.watch(dioProvider);

  return RestaurantRatingRepository(dio, baseUrl: 'http://$ip/restaurant/$ip/rating');
});

// http://ip/restaurant/:rid/rating 기본 baseUrl
@RestApi()
abstract class RestaurantRatingRepository  implements IBasePaginationRepository<RatingModel>{
  factory RestaurantRatingRepository(Dio dio, {String baseUrl}) =
  _RestaurantRatingRepository;


  @GET('/')
  @Headers({
    'accessToken': 'true',
  })
  Future<CursorPagination<RatingModel>> paginate({
    @Queries() PaginationParams? paginationParams = const PaginationParams(),
  });
}