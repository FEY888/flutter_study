import 'dart:math';

import 'package:actual/common/const/data.dart';
import 'package:actual/common/secure_storage/secure_storage.dart';
import 'package:actual/user/provider/user_me_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio();

  final storage = ref.watch(secureStorageProvider);

  dio.interceptors.add(
    CustomInterceptor(

      storage: storage,
      ref: ref,
    ),
  );

  return dio;
});


class CustomInterceptor extends Interceptor {
  final FlutterSecureStorage storage;
  final Ref ref;

  CustomInterceptor({
    required this.ref,
    required this.storage,
});

  // 1.요청을 보낼 때
  // 요청이 보내질 때마다
  // 만약에 요청의 Header에 accessToken: true 값이 있다면
  // 실제 토큰을 storage에서 가져와서 authorization: Bearer $token으로
  // 헤더를 변경한다.
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    //토큰을 자동으로 적용
    if(options.headers['accessToken'] == 'true'){
      // 헤더 삭제
      options.headers.remove('accessToken');

      final token = await storage.read(key: ACCESS_TOKEN_KEY);

      // 실제 토큰으로 대체
      options.headers.addAll({
        'authorization': 'Bearer $token'
      });
    }

    if(options.headers['refreshToken'] == 'true'){
      // 헤더 삭제
      options.headers.remove('refreshToken');

      final token = await storage.read(key: REFRESH_TOKEN_KEY);

      // 실제 토큰으로 대체
      options.headers.addAll({
        'authorization': 'Bearer $token'
      });
    }


   return super.onRequest(options, handler);
  }
  // 2.응답을 받을 때
  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
   print('[RES] [${response.requestOptions.method} ${response.requestOptions.uri}]');


   return super.onResponse(response, handler);
  }

  // 3.에러가 났을 때

@override
  void onError(DioError err, ErrorInterceptorHandler handler) async{
    // 401에러가 있을 때 (status code)
    // 토큰을 재발급 받는 시도를 하고 토큰이 재발급되면
    // 다시 새로운 토큰으로 요청을 한다.
    print('[ERR] [${err.requestOptions.method} ${err.requestOptions.uri}]');

    final refreshToken = await storage.read(key: REFRESH_TOKEN_KEY);


    //refreshToken 아예 없으면
    //당연히 에러를 던진다.
    if(refreshToken == null) {
      // 에러를 던질 때는 handler.reject를 사용한다.
      return handler.reject(err);

    }
    final isStatus401 = err.response?.statusCode == 401;
    final isPathRefresh = err.requestOptions.path == '/auth/token';

    if(isStatus401 && !isPathRefresh) {
      final dio = Dio();

      try{
        final resp = await dio.post(
          'http://$ip/auth/token',
          options: Options(
            headers:
            {
              'authorization': 'Bearer $refreshToken',
            },
          ),
        );

        final accessToken = resp.data['accessToken'];

        final options = err.requestOptions;
        options.headers.addAll({
          'authorization': 'Bearer $accessToken',
        });
        //토큰 변경하기
        await storage.write(key: ACCESS_TOKEN_KEY, value: accessToken);

        // 요청 재전송(새로 보낸 요청)
        final response = await dio.fetch(options);

        return handler.resolve(response);

    } on DioError catch(e){
        // return handler.reject(e);
        // Circular dependency error !!
        // A, B
        // A -> B의 친구
        // B -> A의 친구
        // 무한하게 A-> B -> A -> B 에러
        // userMeProvider는 dio가 필요하고
        // dio는 userMeProvider가 필요하고 이게 무한 반복되는 에러
        // 이럴땐 상위에 하나의 객체를 하나 더 만들면 된다.
        ref.read(userMeProvider.notifier).logout();
      }
    }
    return handler.reject(err);
  }
}