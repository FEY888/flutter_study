import 'dart:math';

import 'package:actual/common/model/cursor_pagination_model.dart';
import 'package:actual/common/model/pagination_params.dart';
import 'package:actual/common/provider/pagination_provider.dart';
import 'package:actual/restaurant/model/restaurant_model.dart';
import 'package:actual/restaurant/repository/restaurant_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:collection/collection.dart';

//캐시
final restaurantDetailProvider = Provider.family<RestaurantModel?, String>((ref, id) {
  final state = ref.watch(restaurantProvider);

  if(state is! CursorPagination){
    return null;
  }
  // firstWhere은 첫번쨰 값이존재하지않으면 에러가 나기떄문에 collection import해서 firstWhereOrNull로 바꿔줘야한다.
  return state.data.firstWhereOrNull((element) => element.id == id);
}

);

final restaurantProvider = StateNotifierProvider<RestaurantStateNotifier, CursorPaginationBase>
  ((ref) {
    final repository = ref.watch(restaurantRepositoryProvider);

   final notifier = RestaurantStateNotifier(repository: repository);

   return notifier;
});


class RestaurantStateNotifier extends
PaginationProvider<RestaurantModel, RestaurantRepository> {
  // final RestaurantRepository repository;


 RestaurantStateNotifier({
    required super.repository,
});


 void getDetail({
    required String id,
}) async{
   // 만약에 아직 데이터가 하나도 없는 상태라면 즉(CursorPagination이 아니라면)
   // 데이터를 가져오는 시도를 한다.
   if(state is! CursorPagination) {
     await this.paginate();
   }

   // stater가 CursorPagination이 아닐 때 그냥 리턴
   if(state is! CursorPagination){
     return;
   }

   final pState = state as CursorPagination;

   final resp = await repository.getRestaurantDetail(id: id);
   //[RestaurantModel(1)], [RestaurantModel(2)], [RestaurantModel(3)]
   // 요청 id: 10
   // list.where((e) => e.id == 10)) 데이터 X
   // 데이터가 없을 때 그냥 캐시의 끝에다가 데이터를 추가해버린다
   //[RestaurantModel(1)], [RestaurantModel(2)], [RestaurantModel(3)
   // RestaurantModel(10)]
   if(pState.data.where((e) => e.id == id).isEmpty) {
     state = pState.copyWith(
       data: <RestaurantModel>[
         ...pState.data,
         resp,
       ],
     );
   }else{

     //[RestaurantModel(1)], [RestaurantModel(2)], [RestaurantModel(3)]
     // id : 2인 친구를 Detail모델로 가져와라
     // getDetail(ide: 2);
     //[RestaurantModel(1)], [RestaurantModel(2)], [RestaurantModel(3)]

     state = pState.copyWith(
         data: pState.data.map<RestaurantModel>((e) => e.id == id ? resp : e).toList()
     );
   }






 }

}