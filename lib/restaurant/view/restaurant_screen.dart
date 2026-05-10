import 'dart:math';

import 'package:actual/common/component/pagination_list_view.dart';
import 'package:actual/common/const/data.dart';
import 'package:actual/common/dio/dio.dart';
import 'package:actual/common/model/cursor_pagination_model.dart';
import 'package:actual/common/utils/pagination_utils.dart';
import 'package:actual/restaurant/component/restaurant_card.dart';
import 'package:actual/restaurant/model/restaurant_model.dart';
import 'package:actual/restaurant/provider/restaurant_provider.dart';
import 'package:actual/restaurant/repository/restaurant_repository.dart';
import 'package:actual/restaurant/view/restaurant_detail_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';



class RestaurantScreen extends StatelessWidget {


   //  // 현재 위치가 최대 길이보다 조금 덜 되는 위치까지 왔다면
   //  // 새로운 데이터를 추가 요청
   // if(controller.offset > controller.position.maxScrollExtent - 300) {
   //   ref.read(restaurantProvider.notifier).paginate(
   //     fetchMore: true,
   //   );
   // }


  // Future<List<RestaurantModel>> paginateRestaurant(WidgetRef ref) async {
  @override
  Widget build(BuildContext context) {

    return PaginationListView(
        provider: restaurantProvider,
        itemBuilder: <RestaurantModel>(_, context, model){
          return GestureDetector(
            onTap: () {
              context.goNamed(RestaurantDetailScreen.routeName,
              params: {
                'rid' : model.id,
              },
              );
            },
            child: RestaurantCard.fromModel(model: model),
          );
        },
    );


  }
}
