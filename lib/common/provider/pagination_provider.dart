import 'package:actual/common/model/cursor_pagination_model.dart';
import 'package:actual/common/model/model_with_id.dart';
import 'package:actual/common/repository/base_pagination_repository.dart';
import 'package:actual/restaurant/repository/restaurant_rating_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/pagination_params.dart';

class PaginationProvider<T extends IModelWithId,
U extends IBasePaginationRepository<T>>
    extends StateNotifier<CursorPaginationBase>{
  final U repository;

  PaginationProvider({
    required this.repository,
}):
      super(CursorPaginationLoading()) {
    paginate();
  }

  Future<void> paginate({
    int fetchCount = 20,
    // 추가로 데이터 더 가져오기
    // true일 경우 추가로 데이터 더 가져옴
    // false일 경우 새로고침형태(현재 상태를 덮어씌움)(데이터가 그대로 보이는 상태에서 새로고침 진행)
    bool fetchMore = false,
    // 강제로 다시 로딩하기
    // true 일 경우 CursorPaginationLoading()
    bool forceRefetch = false,
  }) async{
    try{
      /// 5가지 가능성
      /// state 상태
      /// 상태가
      /// 1) CursorPagination  - 정상적으로 데이터가 있는 상태
      /// 2) CursorPaginationLoading - 데이터가 로딩중인 상태(현재 캐시 없음)
      /// 3) CursorPaginationError - 에러가 있는 상태
      /// 4) CursorPaginationRefetching - 첫번 째 페이지부터 다시 데이터를 가져올 때
      /// 5) CursorPaginationFetchMore - 추가 데이터를 paginate 해오라는 요청을 받았을 때

      //복잡한 로직 작업 보통 순서
      //바로 반환 하는 상황
      // 1) hasMore가 false일 때(기존 상태에서 이미 다음 데이터가 없다는 값을 들고있다면)
      // 2) 로딩중 - fetchMore가 true 일때
      //    fetchMore가 아닐 때 - 새로고침 의도가 있을 수 있다 이럴떈 반환하지않는다.
      if(state is CursorPagination && !forceRefetch){
        final pState = state as CursorPagination;

        if(!pState.meta.hasMore){
          return;
        }
      }

      final isLoading = state is CursorPaginationLoading; //처음부터 로딩할때
      final isRefetching = state is CursorPaginationRefetching; //데이터가 있는데 유저가 새로고침할 떄
      final isFetchingMore = state is CursorPaginationFetchingMore;

      //2번 로딩 여러가지 경우일 떄 반환 상황
      if(fetchMore && (isLoading || isRefetching || isFetchingMore)) {
        return;
      }

      // paginationParams 생성
      PaginationParams paginationParams = PaginationParams(
        count: fetchCount,
      );

      // fetchMore 데이터가 있는데 데이터를 추가로 더 가져오는 상황
      if(fetchMore) {
        final pState = state as CursorPagination<T>;

        state = CursorPaginationFetchingMore(
          meta: pState.meta,
          data: pState.data,
        );

        paginationParams = paginationParams.copyWith(
          after: pState.data.last.id,
        );
      }
      // 데이터를 처음부터 가져오는 상황

      //만약 데이터가 있는 상황이라면 기존 데이터를 보존한채로 Fetch (API 요청)를 진행
      if(state is CursorPagination && !forceRefetch){
        final pState = state as CursorPagination<T>;

        state = CursorPaginationRefetching<T>(
          meta: pState.meta,
          data: pState.data,

        );

      }else {
        state = CursorPaginationLoading();
      }

      final resp = await repository.paginate( // 최근데이터 몇십개
        paginationParams: paginationParams,
      );

      if(state is CursorPaginationFetchingMore){
        final pState = state as CursorPaginationFetchingMore<T>;

        // 기존 데이터에 새로운 데이터 추가
        state = resp.copyWith(
          data: [
            ...pState.data,
            ...resp.data,
          ],
        );
      }
      else{
        state = resp;
      }
    }catch(e){
      state = CursorPaginationError(message: ('데이터를 가져오지 못했습니다'));
    }
  }


}